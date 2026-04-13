import 'package:dalailulkhayrat/core/data/chapters/chapters_data.dart';
import '../models/chapter_model.dart';

abstract class ChapterLocalDataSource {
  Future<List<ChapterModel>> getChapters();
  Future<ChapterModel> getChapterByNumber(int number);
  Future<List<ChapterModel>> getHizbOfTheDay();
}

class ChapterLocalDataSourceImpl implements ChapterLocalDataSource {
  // Helper to map ChaptersManager objects to ChapterModel
  ChapterModel _mapToModel(dynamic chapter) {
    return ChapterModel(
      number: chapter.number,
      title: chapter.title,
      content: chapter.content,
      excerpt: chapter.excerpt,
      category: chapter.category,
      imagePath: chapter.imagePath,
    );
  }

  @override
  Future<List<ChapterModel>> getChapters() async {
    return ChaptersManager.chapters.map(_mapToModel).toList();
  }

  @override
  Future<ChapterModel> getChapterByNumber(int number) async {
    final chapter = ChaptersManager.chapters.firstWhere(
      (c) => c.number == number,
      orElse: () => throw Exception('Chapter $number not found'),
    );
    return _mapToModel(chapter);
  }

  @override
  Future<List<ChapterModel>> getHizbOfTheDay() async {
    final now = DateTime.now();
    final dayOfWeek = now.weekday; // 1 = Monday, ..., 7 = Sunday
    
    final List<int> dailyNumbers = [];
    if (dayOfWeek >= 1 && dayOfWeek <= 6) {
      dailyNumbers.add(dayOfWeek + 10);
    } else if (dayOfWeek == 7) {
      dailyNumbers.addAll([17, 18, 19]);
    }

    return ChaptersManager.chapters
        .where((c) => dailyNumbers.contains(c.number))
        .map(_mapToModel)
        .toList();
  }
}
