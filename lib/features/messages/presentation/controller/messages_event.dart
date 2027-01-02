import 'package:equatable/equatable.dart';

abstract class MessagesEvent extends Equatable {
  const MessagesEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the newest lines. [quiet]: every page scrolled to again, which shows
/// neither a wait nor a failure.
class LoadMessagesEvent extends MessagesEvent {
  final bool quiet;

  const LoadMessagesEvent({this.quiet = false});

  @override
  List<Object?> get props => [quiet];
}

/// Reads the next page as the list is scrolled.
class LoadMoreMessagesEvent extends MessagesEvent {
  const LoadMoreMessagesEvent();
}
