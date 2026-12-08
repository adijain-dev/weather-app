import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/search_history_item.dart';
import '../../domain/usecases/weather_usecases.dart';

part 'history_event.dart';
part 'history_state.dart';

/// Search history of ONE signed-in user (persisted on the device).
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final int userId;
  final GetSearchHistoryUseCase _getHistory;
  final SaveSearchHistoryUseCase _saveItem;
  final RemoveSearchHistoryItemUseCase _removeItem;
  final ClearSearchHistoryUseCase _clearAll;

  HistoryBloc({
    required this.userId,
    required GetSearchHistoryUseCase getHistory,
    required SaveSearchHistoryUseCase saveItem,
    required RemoveSearchHistoryItemUseCase removeItem,
    required ClearSearchHistoryUseCase clearAll,
  })  : _getHistory = getHistory,
        _saveItem = saveItem,
        _removeItem = removeItem,
        _clearAll = clearAll,
        super(const HistoryState()) {
    on<HistoryLoaded>(_onLoaded);
    on<HistoryItemAdded>(_onAdded);
    on<HistoryItemRemoved>(_onRemoved);
    on<HistoryCleared>(_onCleared);
  }

  Future<void> _onLoaded(
    HistoryLoaded event,
    Emitter<HistoryState> emit,
  ) async {
    emit(state.copyWith(status: HistoryStatus.loading, clearError: true));
    final result = await _getHistory(userId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(status: HistoryStatus.loaded, items: items),
      ),
    );
  }

  Future<void> _onAdded(
    HistoryItemAdded event,
    Emitter<HistoryState> emit,
  ) async {
    final result = await _saveItem(
      SaveHistoryParams(userId: userId, item: event.item),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(
          status: HistoryStatus.loaded,
          items: items,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onRemoved(
    HistoryItemRemoved event,
    Emitter<HistoryState> emit,
  ) async {
    final result = await _removeItem(
      RemoveHistoryParams(userId: userId, cityName: event.cityName),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(
          status: HistoryStatus.loaded,
          items: items,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onCleared(
    HistoryCleared event,
    Emitter<HistoryState> emit,
  ) async {
    final result = await _clearAll(userId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: HistoryStatus.loaded,
          items: const [],
          clearError: true,
        ),
      ),
    );
  }
}
