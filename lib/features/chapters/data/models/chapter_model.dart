import '../../domain/entities/chapter.dart';

class ChapterModel extends Chapter {
  const ChapterModel({
    required super.number,
    required super.title,
    required super.content,
    required super.excerpt,
    required super.category,
    super.imagePath,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    return ChapterModel(
      number: json['number'],
      title: json['title'],
      content: json['content'],
      excerpt: json['excerpt'],
      category: json['category'],
      imagePath: json['imagePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'title': title,
      'content': content,
      'excerpt': excerpt,
      'category': category,
      'imagePath': imagePath,
    };
  }
}
