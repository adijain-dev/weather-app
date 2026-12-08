part of 'history_bloc.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class HistoryLoaded extends HistoryEvent {
  const HistoryLoaded();
}

/// Dispatched after a successful search to record it for the current user.
class HistoryItemAdded extends HistoryEvent {
  final SearchHistoryItem item;

  const HistoryItemAdded(this.item);

  @override
  List<Object?> get props => [item];
}

class HistoryItemRemoved extends HistoryEvent {
  final String cityName;

  const HistoryItemRemoved(this.cityName);

  @override
  List<Object?> get props => [cityName];
}

class HistoryCleared extends HistoryEvent {
  const HistoryCleared();
}
