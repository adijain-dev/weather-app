import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/entities/search_history_item.dart';
import '../bloc/history_bloc.dart';

/// Persistent search history of the signed-in user.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all history?'),
        content: const Text('All your previous searches will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<HistoryBloc>().add(const HistoryCleared());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search history'),
        actions: [
          BlocBuilder<HistoryBloc, HistoryState>(
            builder: (context, state) {
              if (state.items.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: 'Clear all',
                onPressed: () => _confirmClear(context),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) {
                if (state.status == HistoryStatus.loading &&
                    state.items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == HistoryStatus.failure &&
                    state.items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: ErrorView(
                      message: state.errorMessage ??
                          'Could not load your search history.',
                      onRetry: () => context
                          .read<HistoryBloc>()
                          .add(const HistoryLoaded()),
                    ),
                  );
                }
                if (state.items.isEmpty) {
                  return const _EmptyHistory();
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) =>
                      _HistoryCard(item: state.items[index]),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 56),
            SizedBox(height: 12),
            Text(
              'No searches yet.\nCities you search for will appear here.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final SearchHistoryItem item;

  const _HistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final iconUrl = 'https://openweathermap.org/img/wn/${item.iconCode}@2x.png';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Image.network(
          iconUrl,
          width: 44,
          height: 44,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.history, size: 32),
        ),
        title: Text(
          item.country.isEmpty ? item.cityName : '${item.cityName}, ${item.country}',
        ),
        subtitle: Text(
          '${item.temperature.toStringAsFixed(1)}°C · '
          '${formatShortDateTime(item.searchedAt)}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Remove',
          onPressed: () => context
              .read<HistoryBloc>()
              .add(HistoryItemRemoved(item.cityName)),
        ),
        onTap: () => context.push(AppRoutes.resultsFor(item.cityName)),
      ),
    );
  }
}
