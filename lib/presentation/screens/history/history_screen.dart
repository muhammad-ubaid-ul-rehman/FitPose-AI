import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../data/repositories/session_repository.dart';
import '../../providers/core_providers.dart';
import '../../widgets/pill_nav_bar.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/segmented_tabs.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/tip_banner_card.dart';

/// Window sizes (in days) per History tab: Daily -> today, Weekly -> 7,
/// Monthly -> 30. Mirrors the Python app's daily/weekly/monthly filtering.
const List<int> _historyWindowDays = [0, 7, 30];

final _statsForWindowProvider =
    FutureProvider.family<SessionStatistics?, int>((ref, windowDays) {
  final now = DateTime.now();
  final from = windowDays == 0
      ? DateTime(now.year, now.month, now.day) // start of today
      : now.subtract(Duration(days: windowDays));
  return ref.watch(sessionRepositoryProvider).getStatistics(from: from);
});

/// Progress/History screen — segmented Daily/Weekly/Monthly tabs, a tip
/// banner, and stat cards backed by SessionRepository.getStatistics()
/// (port of session_manager.py's get_statistics()). Each tab filters
/// sessions by its time window (today / last 7 days / last 30 days).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _tab = 1; // Weekly selected by default, matching the mockup

  void _onTabChanged(int i) {
    setState(() => _tab = i);
    ref.invalidate(_statsForWindowProvider(_historyWindowDays[i]));
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync =
        ref.watch(_statsForWindowProvider(_historyWindowDays[_tab]));

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              SegmentedTabs(
                labels: const ['Daily', 'Weekly', 'Monthly'],
                selectedIndex: _tab,
                onChanged: _onTabChanged,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: statsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Could not load history: $e')),
                  data: (stats) => ListView(
                    children: [
                      TipBannerCard(
                        message:
                            'Stretching after workouts improves your sleep quality.',
                        primaryLabel: 'Set Routine',
                        secondaryLabel: 'Dismiss',
                        onPrimary: () {},
                        onSecondary: () {},
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Dual-ring correct vs missed reps card
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                        ),
                        child: Row(
                          children: [
                            ProgressRing(
                              percent: stats == null || stats.totalReps == 0
                                  ? 0
                                  : stats.totalCorrect / stats.totalReps,
                              radius: 32,
                              lineWidth: 8,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _LegendRow(
                                    color: AppColors.primary,
                                    label: 'Correct reps',
                                    value:
                                        '${stats?.totalCorrect ?? 0}/${stats?.totalReps ?? 0}',
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  _LegendRow(
                                    color: AppColors.ringTrack,
                                    label: 'Missed reps',
                                    value:
                                        '${(stats?.totalReps ?? 0) - (stats?.totalCorrect ?? 0)}/${stats?.totalReps ?? 0}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.md),

                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              label: 'Workouts',
                              value: '${stats?.totalSessions ?? 0}',
                              icon: Icons.fitness_center,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: StatCard(
                              label: 'Avg. accuracy',
                              value:
                                  '${(stats?.avgAccuracy ?? 0).toStringAsFixed(0)}%',
                              icon: Icons.track_changes_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              PillNavBar(
                currentIndex: 3,
                items: const [
                  PillNavItem(icon: Icons.home_rounded, label: 'Home'),
                  PillNavItem(icon: Icons.list_alt, label: 'Exercises'),
                  PillNavItem(icon: Icons.bolt, label: 'Workout'),
                  PillNavItem(icon: Icons.person_outline, label: 'Progress'),
                ],
                onTap: (i) {
                  if (i == 0) context.push('/');
                  if (i == 1) context.push('/exercises');
                  if (i == 2) context.push('/exercises');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendRow(
      {required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}
