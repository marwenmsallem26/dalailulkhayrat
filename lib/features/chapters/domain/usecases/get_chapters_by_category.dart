import '../entities/chapter.dart';
import '../repositories/chapter_repository.dart';

class GetChaptersByCategory {
  final ChapterRepository repository;

  GetChaptersByCategory(this.repository);

  Future<List<Chapter>> call(String category) async {
    return await repository.getChaptersByCategory(category);
  }
}
