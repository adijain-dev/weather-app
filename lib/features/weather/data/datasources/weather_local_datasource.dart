import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../models/search_history_model.dart';

abstract class WeatherLocalDataSource {
  Future<List<SearchHistoryModel>> getHistory(int userId);

  Future<List<SearchHistoryModel>> saveHistoryItem(
    int userId,
    SearchHistoryModel item,
  );

  Future<List<SearchHistoryModel>> removeHistoryItem(
    int userId,
    String cityName,
  );

  Future<void> clearHistory(int userId);
}

/// Search history persisted per user in SharedPreferences
/// (key = `weather_search_history_<userId>`), newest first.
class WeatherLocalDataSourceImpl implements WeatherLocalDataSource {
  static const _maxHistoryItems = 20;
  final SharedPreferences _prefs;

  WeatherLocalDataSourceImpl(this._prefs);

  String _keyForUser(int userId) => 'weather_search_history_$userId';

  @override
  Future<List<SearchHistoryModel>> getHistory(int userId) async {
    final rawList = _prefs.getStringList(_keyForUser(userId)) ?? const [];
    final items = <SearchHistoryModel>[];
    for (final raw in rawList) {
      try {
        items.add(
          SearchHistoryModel.fromJson(jsonDecode(raw) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip a corrupt entry instead of losing the whole history.
      }
    }
    return items;
  }

  Future<void> _write(int userId, List<SearchHistoryModel> items) async {
    final ok = await _prefs.setStringList(
      _keyForUser(userId),
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
    if (!ok) throw const CacheException('Could not write search history');
  }

  @override
  Future<List<SearchHistoryModel>> saveHistoryItem(
    int userId,
    SearchHistoryModel item,
  ) async {
    try {
      final current = await getHistory(userId);
      final updated = [
        item,
        ...current.where(
          (e) => e.cityName.toLowerCase() != item.cityName.toLowerCase(),
        ),
      ].take(_maxHistoryItems).toList();
      await _write(userId, updated);
      return updated;
    } on AppException {
      rethrow;
    } catch (e) {
      throw CacheException('Failed to save search history: $e');
    }
  }

  @override
  Future<List<SearchHistoryModel>> removeHistoryItem(
    int userId,
    String cityName,
  ) async {
    try {
      final current = await getHistory(userId);
      final updated = current
          .where((e) => e.cityName.toLowerCase() != cityName.toLowerCase())
          .toList();
      await _write(userId, updated);
      return updated;
    } on AppException {
      rethrow;
    } catch (e) {
      throw CacheException('Failed to remove history item: $e');
    }
  }

  @override
  Future<void> clearHistory(int userId) async {
    try {
      await _prefs.remove(_keyForUser(userId));
    } catch (e) {
      throw CacheException('Failed to clear search history: $e');
    }
  }
}
