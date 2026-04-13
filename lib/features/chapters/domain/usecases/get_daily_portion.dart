import '../entities/chapter.dart';
import '../repositories/chapter_repository.dart';

class GetDailyPortion {
  final ChapterRepository repository;

  GetDailyPortion(this.repository);

  Future<List<Chapter>> call() async {
    return await repository.getHizbOfTheDay();
  }
}
