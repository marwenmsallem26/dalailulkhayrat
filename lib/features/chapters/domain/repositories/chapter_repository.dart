import '../entities/chapter.dart';

abstract class ChapterRepository {
  Future<List<Chapter>> getChapters();
  Future<Chapter> getChapterByNumber(int number);
  Future<List<Chapter>> getChaptersByCategory(String category);
  Future<List<Chapter>> getHizbOfTheDay();
}
