import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/features/weather/data/datasources/weather_local_datasource.dart';
import 'package:weather_app/features/weather/data/models/search_history_model.dart';

SearchHistoryModel item(String city, {double temp = 10}) => SearchHistoryModel(
      cityName: city,
      country: 'GB',
      temperature: temp,
      iconCode: '01d',
      searchedAt: DateTime.utc(2026, 1, 1),
    );

void main() {
  late SharedPreferences prefs;
  late WeatherLocalDataSourceImpl ds;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    ds = WeatherLocalDataSourceImpl(prefs);
  });

  test('starts empty', () async {
    expect(await ds.getHistory(1), isEmpty);
  });

  test('newest search first, same city is de-duplicated (case-insensitive)',
      () async {
    await ds.saveHistoryItem(1, item('London'));
    await ds.saveHistoryItem(1, item('Paris'));
    final list = await ds.saveHistoryItem(1, item('london', temp: 15));

    expect(list.map((e) => e.cityName), ['london', 'Paris']);
    expect(list.first.temperature, 15);
  });

  test('history is kept per user', () async {
    await ds.saveHistoryItem(1, item('London'));
    await ds.saveHistoryItem(2, item('Tokyo'));

    expect((await ds.getHistory(1)).map((e) => e.cityName), ['London']);
    expect((await ds.getHistory(2)).map((e) => e.cityName), ['Tokyo']);
  });

  test('removes a single entry', () async {
    await ds.saveHistoryItem(1, item('London'));
    await ds.saveHistoryItem(1, item('Paris'));

    final list = await ds.removeHistoryItem(1, 'london');

    expect(list.map((e) => e.cityName), ['Paris']);
  });

  test('clears all entries of one user only', () async {
    await ds.saveHistoryItem(1, item('London'));
    await ds.saveHistoryItem(2, item('Tokyo'));

    await ds.clearHistory(1);

    expect(await ds.getHistory(1), isEmpty);
    expect(await ds.getHistory(2), hasLength(1));
  });

  test('history survives an app restart', () async {
    await ds.saveHistoryItem(7, item('Berlin'));
    await ds.saveHistoryItem(7, item('Rome'));
    final stored = prefs.getStringList('weather_search_history_7')!;

    // Simulate a cold start: fresh SharedPreferences loaded from disk.
    SharedPreferences.setMockInitialValues({
      'weather_search_history_7': stored,
    });
    SharedPreferences.resetStatic();
    final reopened = WeatherLocalDataSourceImpl(
      await SharedPreferences.getInstance(),
    );

    expect((await reopened.getHistory(7)).map((e) => e.cityName), [
      'Rome',
      'Berlin',
    ]);
  });

  test('a corrupt entry is skipped instead of losing the whole history',
      () async {
    final valid = (await ds.saveHistoryItem(1, item('Oslo'))).length;
    expect(valid, 1);
    final stored = prefs.getStringList('weather_search_history_1')!;
    await prefs.setStringList('weather_search_history_1', ['not json', ...stored]);

    final list = await ds.getHistory(1);

    expect(list.map((e) => e.cityName), ['Oslo']);
  });

  test('keeps at most 20 entries', () async {
    for (var i = 0; i < 25; i++) {
      await ds.saveHistoryItem(1, item('City$i'));
    }
    final list = await ds.getHistory(1);

    expect(list, hasLength(20));
    expect(list.first.cityName, 'City24');
  });
}
