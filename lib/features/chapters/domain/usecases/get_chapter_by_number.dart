import '../entities/chapter.dart';
import '../repositories/chapter_repository.dart';

class GetChapterByNumber {
  final ChapterRepository repository;

  GetChapterByNumber(this.repository);

  Future<Chapter> call(int number) async {
    return await repository.getChapterByNumber(number);
  }
}
