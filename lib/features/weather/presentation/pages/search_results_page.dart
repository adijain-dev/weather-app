import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/error_view.dart';
import '../../domain/entities/search_history_item.dart';
import '../bloc/history_bloc.dart';
import '../bloc/weather_bloc.dart';
import '../widgets/weather_details_card.dart';

/// Weather for one searched city. Needs a [WeatherBloc] (already requested
/// for [city]) and a [HistoryBloc] above it (see AppRouter).
class SearchResultsPage extends StatelessWidget {
  final String city;

  const SearchResultsPage({super.key, required this.city});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<WeatherBloc>();
    bloc.add(WeatherRequested(city, forceRefresh: true));
    await bloc.stream
        .firstWhere((s) => s.status != WeatherStatus.loading)
        .timeout(const Duration(seconds: 15), onTimeout: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(city)),
      body: SafeArea(
        child: BlocConsumer<WeatherBloc, WeatherState>(
          // Record the search in the user's history once it succeeded.
          listenWhen: (previous, current) =>
              previous.status != WeatherStatus.loaded &&
              current.status == WeatherStatus.loaded,
          listener: (context, state) {
            final w = state.weather;
            if (w == null) return;
            context.read<HistoryBloc>().add(
                  HistoryItemAdded(
                    SearchHistoryItem(
                      cityName: w.cityName,
                      country: w.country,
                      temperature: w.temperature,
                      iconCode: w.iconCode,
                      searchedAt: DateTime.now(),
                    ),
                  ),
                );
          },
          builder: (context, state) {
            final weather = state.weather;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: RefreshIndicator(
                  onRefresh: () => _refresh(context),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (state.status == WeatherStatus.loading &&
                          weather == null)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 64),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (state.status == WeatherStatus.loading &&
                          weather != null)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: LinearProgressIndicator(),
                        ),
                      if (state.status == WeatherStatus.failure)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ErrorView(
                            message: state.errorMessage ??
                                'Could not load the weather.',
                            icon: Icons.cloud_off,
                            onRetry: () => context.read<WeatherBloc>().add(
                                  WeatherRequested(city, forceRefresh: true),
                                ),
                          ),
                        ),
                      if (weather != null) WeatherDetailsCard(weather: weather),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
