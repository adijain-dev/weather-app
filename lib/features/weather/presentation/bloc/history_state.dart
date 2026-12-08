part of 'history_bloc.dart';

enum HistoryStatus { initial, loading, loaded, failure }

class HistoryState extends Equatable {
  final HistoryStatus status;
  final List<SearchHistoryItem> items;
  final String? errorMessage;

  const HistoryState({
    this.status = HistoryStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  HistoryState copyWith({
    HistoryStatus? status,
    List<SearchHistoryItem>? items,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HistoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}
