import 'package:equatable/equatable.dart';

enum ReadingMode { light, sepia, dark }

class AppSettings extends Equatable {
  final String fontFamily;
  final double fontScale;
  final List<int> bookmarks;
  final int? lastReadChapter;
  final ReadingMode readingMode;
  final bool notificationsEnabled;

  const AppSettings({
    required this.fontFamily,
    required this.fontScale,
    required this.bookmarks,
    required this.readingMode,
    this.lastReadChapter,
    this.notificationsEnabled = true,
  });

  AppSettings copyWith({
    String? fontFamily,
    double? fontScale,
    List<int>? bookmarks,
    int? lastReadChapter,
    ReadingMode? readingMode,
    bool? notificationsEnabled,
  }) {
    return AppSettings(
      fontFamily: fontFamily ?? this.fontFamily,
      fontScale: fontScale ?? this.fontScale,
      bookmarks: bookmarks ?? this.bookmarks,
      lastReadChapter: lastReadChapter ?? this.lastReadChapter,
      readingMode: readingMode ?? this.readingMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  List<Object?> get props => [
        fontFamily,
        fontScale,
        bookmarks,
        lastReadChapter,
        readingMode,
        notificationsEnabled,
      ];
}
