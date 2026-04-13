import 'package:equatable/equatable.dart';

class Chapter extends Equatable {
  final int number;
  final String title;
  final String content;
  final String excerpt;
  final String category;
  final String? imagePath;

  const Chapter({
    required this.number,
    required this.title,
    required this.content,
    required this.excerpt,
    required this.category,
    this.imagePath,
  });

  @override
  List<Object?> get props => [number, title, content, excerpt, category, imagePath];
}
