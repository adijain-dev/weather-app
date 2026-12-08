import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/weather/domain/entities/search_history_item.dart';
import 'package:weather_app/features/weather/domain/usecases/weather_usecases.dart';
import 'package:weather_app/features/weather/presentation/bloc/history_bloc.dart';

class MockGet extends Mock implements GetSearchHistoryUseCase {}

class MockSave extends Mock implements SaveSearchHistoryUseCase {}

class MockRemove extends Mock implements RemoveSearchHistoryItemUseCase {}

class MockClear extends Mock implements ClearSearchHistoryUseCase {}

SearchHistoryItem item(String city) => SearchHistoryItem(
      cityName: city,
      country: 'GB',
      temperature: 10,
      iconCode: '01d',
      searchedAt: DateTime.utc(2026, 1, 1),
    );

void main() {
  late MockGet getH;
  late MockSave save;
  late MockRemove remove;
  late MockClear clear;

  setUpAll(() {
    registerFallbackValue(SaveHistoryParams(userId: 0, item: item('x')));
    registerFallbackValue(const RemoveHistoryParams(userId: 0, cityName: 'x'));
  });

  setUp(() {
    getH = MockGet();
    save = MockSave();
    remove = MockRemove();
    clear = MockClear();
  });

  HistoryBloc build() => HistoryBloc(
        userId: 5,
        getHistory: getH,
        saveItem: save,
        removeItem: remove,
        clearAll: clear,
      );

  blocTest<HistoryBloc, HistoryState>(
    'load reads the history of the bloc\'s user',
    build: () {
      when(() => getH(5)).thenAnswer(
        (_) async => Right<Failure, List<SearchHistoryItem>>([item('Paris')]),
      );
      return build();
    },
    act: (b) => b.add(const HistoryLoaded()),
    expect: () => [
      const HistoryState(status: HistoryStatus.loading),
      HistoryState(status: HistoryStatus.loaded, items: [item('Paris')]),
    ],
  );

  blocTest<HistoryBloc, HistoryState>(
    'adding a search stores it for that user',
    build: () {
      when(() => save(any())).thenAnswer(
        (_) async => Right<Failure, List<SearchHistoryItem>>(
          [item('Rome'), item('Paris')],
        ),
      );
      return build();
    },
    act: (b) => b.add(HistoryItemAdded(item('Rome'))),
    expect: () => [
      HistoryState(
        status: HistoryStatus.loaded,
        items: [item('Rome'), item('Paris')],
      ),
    ],
    verify: (_) {
      final captured =
          verify(() => save(captureAny())).captured.single as SaveHistoryParams;
      expect(captured.userId, 5);
      expect(captured.item.cityName, 'Rome');
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'removing one entry updates the list',
    build: () {
      when(() => remove(any())).thenAnswer(
        (_) async =>
            Right<Failure, List<SearchHistoryItem>>([item('Paris')]),
      );
      return build();
    },
    seed: () => HistoryState(
      status: HistoryStatus.loaded,
      items: [item('Rome'), item('Paris')],
    ),
    act: (b) => b.add(const HistoryItemRemoved('Rome')),
    expect: () => [
      HistoryState(status: HistoryStatus.loaded, items: [item('Paris')]),
    ],
  );

  blocTest<HistoryBloc, HistoryState>(
    'clear all empties the list',
    build: () {
      when(() => clear(5))
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));
      return build();
    },
    seed: () => HistoryState(
      status: HistoryStatus.loaded,
      items: [item('Rome')],
    ),
    act: (b) => b.add(const HistoryCleared()),
    expect: () => [const HistoryState(status: HistoryStatus.loaded)],
  );

  blocTest<HistoryBloc, HistoryState>(
    'storage error -> failure state with message',
    build: () {
      when(() => getH(5)).thenAnswer(
        (_) async => const Left<Failure, List<SearchHistoryItem>>(
          CacheFailure('disk error'),
        ),
      );
      return build();
    },
    act: (b) => b.add(const HistoryLoaded()),
    expect: () => [
      const HistoryState(status: HistoryStatus.loading),
      const HistoryState(
        status: HistoryStatus.failure,
        errorMessage: 'disk error',
      ),
    ],
  );
}
