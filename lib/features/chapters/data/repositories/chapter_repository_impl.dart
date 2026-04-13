import '../../domain/entities/chapter.dart';
import '../../domain/repositories/chapter_repository.dart';
import '../datasources/chapter_local_datasource.dart';

class ChapterRepositoryImpl implements ChapterRepository {
  final ChapterLocalDataSource localDataSource;

  ChapterRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Chapter>> getChapters() async {
    return await localDataSource.getChapters();
  }

  @override
  Future<Chapter> getChapterByNumber(int number) async {
    return await localDataSource.getChapterByNumber(number);
  }

  @override
  Future<List<Chapter>> getChaptersByCategory(String category) async {
    final chapters = await localDataSource.getChapters();
    return chapters.where((chapter) => chapter.category == category).toList();
  }

  @override
  Future<List<Chapter>> getHizbOfTheDay() async {
    return await localDataSource.getHizbOfTheDay();
  }
}
