import 'package:equatable/equatable.dart';
import '../../domain/entities/app_settings.dart';

abstract class SettingsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {}

class UpdateFontFamilyEvent extends SettingsEvent {
  final String fontFamily;
  UpdateFontFamilyEvent(this.fontFamily);
  @override
  List<Object?> get props => [fontFamily];
}

class UpdateFontScaleEvent extends SettingsEvent {
  final double fontScale;
  UpdateFontScaleEvent(this.fontScale);
  @override
  List<Object?> get props => [fontScale];
}

class ToggleBookmarkEvent extends SettingsEvent {
  final int chapterNumber;
  ToggleBookmarkEvent(this.chapterNumber);
  @override
  List<Object?> get props => [chapterNumber];
}

class UpdateLastReadChapterEvent extends SettingsEvent {
  final int chapterNumber;
  UpdateLastReadChapterEvent(this.chapterNumber);
  @override
  List<Object?> get props => [chapterNumber];
}

class UpdateReadingModeEvent extends SettingsEvent {
  final ReadingMode readingMode;
  UpdateReadingModeEvent(this.readingMode);
  @override
  List<Object?> get props => [readingMode];
}

class ToggleNotificationsEvent extends SettingsEvent {
  final bool enabled;
  ToggleNotificationsEvent(this.enabled);
  @override
  List<Object?> get props => [enabled];
}
