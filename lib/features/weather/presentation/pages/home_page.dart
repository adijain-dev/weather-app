import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/search_history_item.dart';
import '../bloc/history_bloc.dart';
import '../bloc/weather_bloc.dart';
import '../widgets/city_search_bar.dart';
import '../widgets/weather_details_card.dart';

/// Home: shows the current weather of the user's most recent search,
/// a search box, and the latest searches. Needs a [WeatherBloc] and a
/// [HistoryBloc] above it (see AppRouter).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _recentLimit = 5;

  final _searchController = TextEditingController();
  bool _autoLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _autoLoad(context.read<HistoryBloc>().state);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// On first open, show live weather for the user's last searched city.
  void _autoLoad(HistoryState history) {
    if (_autoLoaded || history.status != HistoryStatus.loaded) return;
    _autoLoaded = true;
    if (history.items.isNotEmpty) {
      context
          .read<WeatherBloc>()
          .add(WeatherRequested(history.items.first.cityName));
    }
  }

  /// After returning from a search, make Home reflect the newest search.
  void _syncWithLatestSearch() {
    final items = context.read<HistoryBloc>().state.items;
    if (items.isEmpty) return;
    final latest = items.first.cityName;
    final bloc = context.read<WeatherBloc>();
    final current = bloc.state.weather?.cityName;
    if (current == null || current.toLowerCase() != latest.toLowerCase()) {
      bloc.add(WeatherRequested(latest));
    }
  }

  Future<void> _openResults(String city) async {
    await context.push<void>(AppRoutes.resultsFor(city));
    if (!mounted) return;
    _syncWithLatestSearch();
  }

  Future<void> _refresh() async {
    final bloc = context.read<WeatherBloc>();
    final query = bloc.state.query;
    if (query.isEmpty) return;
    bloc.add(WeatherRequested(query, forceRefresh: true));
    await bloc.stream
        .firstWhere((s) => s.status != WeatherStatus.loading)
        .timeout(const Duration(seconds: 15), onTimeout: () => bloc.state);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final theme = Theme.of(context);

    return BlocListener<HistoryBloc, HistoryState>(
      listenWhen: (previous, current) =>
          !_autoLoaded && current.status == HistoryStatus.loaded,
      listener: (context, state) => _autoLoad(state),
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Weather'),
              if (user != null)
                Text(
                  'Hello, ${user.firstName.isEmpty ? user.username : user.firstName}',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'Search history',
              onPressed: () => context.push(AppRoutes.history),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Log out',
              onPressed: _confirmLogout,
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    CitySearchBar(
                      controller: _searchController,
                      onSearch: _openResults,
                    ),
                    const SizedBox(height: 16),
                    BlocBuilder<WeatherBloc, WeatherState>(
                      builder: (context, state) => _CurrentWeather(
                        state: state,
                        onRetry: () => context.read<WeatherBloc>().add(
                              WeatherRequested(
                                state.query,
                                forceRefresh: true,
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    BlocBuilder<HistoryBloc, HistoryState>(
                      builder: (context, state) => _RecentSearches(
                        state: state,
                        limit: _recentLimit,
                        onTap: _openResults,
                        onRemove: (city) => context
                            .read<HistoryBloc>()
                            .add(HistoryItemRemoved(city)),
                        onSeeAll: () => context.push(AppRoutes.history),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrentWeather extends StatelessWidget {
  final WeatherState state;
  final VoidCallback onRetry;

  const _CurrentWeather({required this.state, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final weather = state.weather;

    if (state.status == WeatherStatus.loading && weather == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (weather == null) {
      if (state.status == WeatherStatus.failure) {
        return ErrorView(
          message: state.errorMessage ?? 'Could not load the weather.',
          onRetry: state.query.isEmpty ? null : onRetry,
        );
      }
      return const _EmptyPrompt();
    }

    return Column(
      children: [
        if (state.status == WeatherStatus.loading)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: LinearProgressIndicator(),
          ),
        if (state.status == WeatherStatus.failure)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ErrorView(
              message: state.errorMessage ?? 'Could not refresh the weather.',
              onRetry: onRetry,
            ),
          ),
        WeatherDetailsCard(weather: weather),
      ],
    );
  }
}

class _EmptyPrompt extends StatelessWidget {
  const _EmptyPrompt();

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.cloud_queue, size: 56),
            SizedBox(height: 12),
            Text(
              'Search for a city to see its current weather.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSearches extends StatelessWidget {
  final HistoryState state;
  final int limit;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onRemove;
  final VoidCallback onSeeAll;

  const _RecentSearches({
    required this.state,
    required this.limit,
    required this.onTap,
    required this.onRemove,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = state.items;
    final shown = items.take(limit).toList();

    Widget body;
    if (state.status == HistoryStatus.loading && items.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (state.status == HistoryStatus.failure && items.isEmpty) {
      body = Text(
        state.errorMessage ?? 'Could not load your search history.',
        style: TextStyle(color: theme.colorScheme.error),
      );
    } else if (items.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No recent searches yet.'),
      );
    } else {
      body = Column(
        children: [for (final item in shown) _HistoryTile(item, onTap, onRemove)],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent searches',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (items.length > limit)
              TextButton(onPressed: onSeeAll, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 8),
        body,
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final SearchHistoryItem item;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onRemove;

  const _HistoryTile(this.item, this.onTap, this.onRemove);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.history),
        title: Text(
          item.country.isEmpty ? item.cityName : '${item.cityName}, ${item.country}',
        ),
        subtitle: Text('${item.temperature.toStringAsFixed(1)}°C when searched'),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Remove',
          onPressed: () => onRemove(item.cityName),
        ),
        onTap: () => onTap(item.cityName),
      ),
    );
  }
}
