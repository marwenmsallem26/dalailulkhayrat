import 'package:equatable/equatable.dart';
import '../../domain/entities/chapter.dart';

abstract class ChaptersState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChaptersInitial extends ChaptersState {}
class ChaptersLoading extends ChaptersState {}
class ChaptersLoaded extends ChaptersState {
  final List<Chapter> chapters;
  final List<Chapter> hizbOfTheDay;
  final List<Chapter> searchResults;
  final String searchQuery;

  ChaptersLoaded({
    required this.chapters,
    required this.hizbOfTheDay,
    this.searchResults = const [],
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [chapters, hizbOfTheDay, searchResults, searchQuery];
}
class ChaptersError extends ChaptersState {
  final String message;

  ChaptersError(this.message);

  @override
  List<Object?> get props => [message];
}
