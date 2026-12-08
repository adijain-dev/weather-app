import '../../domain/entities/search_history_item.dart';

class SearchHistoryModel extends SearchHistoryItem {
  const SearchHistoryModel({
    required super.cityName,
    required super.country,
    required super.temperature,
    required super.iconCode,
    required super.searchedAt,
  });

  factory SearchHistoryModel.fromEntity(SearchHistoryItem item) {
    return SearchHistoryModel(
      cityName: item.cityName,
      country: item.country,
      temperature: item.temperature,
      iconCode: item.iconCode,
      searchedAt: item.searchedAt,
    );
  }

  factory SearchHistoryModel.fromJson(Map<String, dynamic> json) {
    return SearchHistoryModel(
      cityName: json['cityName'] as String? ?? '',
      country: json['country'] as String? ?? '',
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      iconCode: json['iconCode'] as String? ?? '01d',
      searchedAt: DateTime.tryParse(json['searchedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cityName': cityName,
      'country': country,
      'temperature': temperature,
      'iconCode': iconCode,
      'searchedAt': searchedAt.toIso8601String(),
    };
  }
}
