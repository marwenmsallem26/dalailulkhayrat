import '../entities/chapter.dart';
import '../repositories/chapter_repository.dart';

class GetHizbOfTheDay {
  final ChapterRepository repository;

  GetHizbOfTheDay(this.repository);

  Future<List<Chapter>> call() async {
    return await repository.getHizbOfTheDay();
  }
}
