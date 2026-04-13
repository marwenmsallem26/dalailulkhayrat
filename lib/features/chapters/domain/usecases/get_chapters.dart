import '../entities/chapter.dart';
import '../repositories/chapter_repository.dart';

class GetChapters {
  final ChapterRepository repository;

  GetChapters(this.repository);

  Future<List<Chapter>> call() async {
    return await repository.getChapters();
  }
}
