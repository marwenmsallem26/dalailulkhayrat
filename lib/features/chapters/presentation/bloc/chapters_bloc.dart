import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/arabic_utils.dart';
import '../../domain/usecases/get_chapters.dart';
import '../../domain/usecases/get_hizb_of_the_day.dart';
import 'chapters_event.dart';
import 'chapters_state.dart';

class ChaptersBloc extends Bloc<ChaptersEvent, ChaptersState> {
  final GetChapters getChapters;
  final GetHizbOfTheDay getHizbOfTheDay;

  ChaptersBloc({
    required this.getChapters,
    required this.getHizbOfTheDay,
  }) : super(ChaptersInitial()) {
    on<LoadChaptersEvent>((event, emit) async {
      emit(ChaptersLoading());
      try {
        final chapters = await getChapters();
        final hizb = await getHizbOfTheDay();
        emit(ChaptersLoaded(chapters: chapters, hizbOfTheDay: hizb));
      } catch (e) {
        emit(ChaptersError(e.toString()));
      }
    });

    on<SearchChaptersEvent>((event, emit) {
      if (state is ChaptersLoaded) {
        final currentState = state as ChaptersLoaded;
        final query = ArabicUtils.normalize(event.query.trim());
        
        if (query.isEmpty) {
          emit(ChaptersLoaded(
            chapters: currentState.chapters,
            hizbOfTheDay: currentState.hizbOfTheDay,
            searchResults: const [],
            searchQuery: '',
          ));
          return;
        }

        final searchResults = currentState.chapters.where((chapter) {
          final normalizedTitle = ArabicUtils.normalize(chapter.title);
          final normalizedContent = ArabicUtils.normalize(chapter.content);
          final normalizedExcerpt = ArabicUtils.normalize(chapter.excerpt);
          
          return normalizedTitle.contains(query) || 
                 normalizedContent.contains(query) ||
                 normalizedExcerpt.contains(query);
        }).toList();

        emit(ChaptersLoaded(
          chapters: currentState.chapters,
          hizbOfTheDay: currentState.hizbOfTheDay,
          searchResults: searchResults,
          searchQuery: query,
        ));
      }
    });
  }
}
