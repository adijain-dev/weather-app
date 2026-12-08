import 'package:equatable/equatable.dart';

class SearchHistoryItem extends Equatable {
  final String cityName;
  final String country;
  final double temperature;
  final String iconCode;
  final DateTime searchedAt;

  const SearchHistoryItem({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.iconCode,
    required this.searchedAt,
  });

  @override
  List<Object?> get props => [
        cityName,
        country,
        temperature,
        iconCode,
        searchedAt,
      ];
}
