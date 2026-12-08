import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/weather.dart';

/// Full weather panel used by the Home and Search Results screens.
class WeatherDetailsCard extends StatelessWidget {
  final Weather weather;

  const WeatherDetailsCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final w = weather;

    final metrics = <_Metric>[
      _Metric(Icons.water_drop_outlined, 'Humidity', '${w.humidity}%'),
      _Metric(Icons.air, 'Wind', '${w.windSpeed.toStringAsFixed(1)} m/s'),
      _Metric(Icons.compress, 'Pressure', '${w.pressure} hPa'),
      _Metric(Icons.cloud_outlined, 'Cloudiness', '${w.cloudiness}%'),
      _Metric(
        Icons.visibility_outlined,
        'Visibility',
        '${(w.visibility / 1000).toStringAsFixed(1)} km',
      ),
      _Metric(
        Icons.thermostat,
        'Min / Max',
        '${w.tempMin.round()}° / ${w.tempMax.round()}°',
      ),
      if (w.sunrise != null)
        _Metric(
          Icons.wb_twilight,
          'Sunrise',
          formatCityClock(w.sunrise!, w.timezoneOffset),
        ),
      if (w.sunset != null)
        _Metric(
          Icons.nightlight_outlined,
          'Sunset',
          formatCityClock(w.sunset!, w.timezoneOffset),
        ),
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        w.country.isEmpty
                            ? w.cityName
                            : '${w.cityName}, ${w.country}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        w.description.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                Image.network(
                  w.iconUrl,
                  width: 72,
                  height: 72,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.wb_cloudy_outlined, size: 48),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${w.temperature.toStringAsFixed(1)}°C',
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Feels like ${w.feelsLike.toStringAsFixed(1)}°C · ${w.condition}',
              style: theme.textTheme.bodyMedium,
            ),
            const Divider(height: 32),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 12.0;
                final columns = constraints.maxWidth >= 420 ? 3 : 2;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final m in metrics)
                      SizedBox(width: width, child: _MetricTile(metric: m)),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Updated ${formatShortDateTime(w.fetchedAt)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric {
  final IconData icon;
  final String label;
  final String value;
  const _Metric(this.icon, this.label, this.value);
}

class _MetricTile extends StatelessWidget {
  final _Metric metric;

  const _MetricTile({required this.metric});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(metric.icon, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(metric.label, style: theme.textTheme.bodySmall),
                Text(
                  metric.value,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
