import 'package:equatable/equatable.dart';

abstract class ChaptersEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadChaptersEvent extends ChaptersEvent {}

class SearchChaptersEvent extends ChaptersEvent {
  final String query;

  SearchChaptersEvent(this.query);

  @override
  List<Object?> get props => [query];
}
