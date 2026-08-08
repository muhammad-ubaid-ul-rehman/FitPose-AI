import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../data/models/session_model.dart';
import '../../providers/core_providers.dart';
import '../../widgets/pill_nav_bar.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/stat_card.dart';

/// All sessions — Home computes its weekly/today aggregates from these.
final _sessionsProvider = FutureProvider<List<SessionModel>>((ref) {
  return ref.watch(sessionRepositoryProvider).getSessions();
});

/// Home dashboard — mirrors the "Let's start strong!" mockup, backed by
/// real reps/today stats aggregated from saved Hive sessions.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(_sessionsProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: statsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Could not load stats: $e')),
            data: (sessions) => _HomeContent(sessions: sessions),
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  static const int _weeklyGoal = 400;

  final List<SessionModel> sessions;

  const _HomeContent({required this.sessions});

  int get _weeklyReps {
    final weekStart = DateTime.now().subtract(const Duration(days: 7));
    return sessions
        .where((s) => !s.startedAt.isBefore(weekStart))
        .fold<int>(0, (sum, s) => sum + s.totalReps);
  }

  int get _todayReps {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return sessions
        .where((s) => !s.startedAt.isBefore(todayStart))
        .fold<int>(0, (sum, s) => sum + s.totalReps);
  }

  int get _todayMinutes {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return sessions
        .where((s) => !s.startedAt.isBefore(todayStart))
        .fold<int>(0, (sum, s) {
      if (s.endedAt == null) return sum;
      return sum + s.endedAt!.difference(s.startedAt).inMinutes;
    });
  }

  @override
  Widget build(BuildContext context) {
    final weeklyReps = _weeklyReps;
    final todayReps = _todayReps;
    final todayMinutes = _todayMinutes;
    final percent = weeklyReps / _weeklyGoal;

    return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Let's start strong!",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Weekly goal card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "You're ${(percent * 100).round()}% to your weekly goal",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: percent,
                              minHeight: 8,
                              backgroundColor: AppColors.ringTrack,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$weeklyReps/$_weeklyGoal reps',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.bolt, color: Colors.white),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Quick action shortcuts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _QuickAction(
                    icon: Icons.fitness_center,
                    label: 'Workout',
                    onTap: () => context.push('/exercises'),
                  ),
                  _QuickAction(
                    icon: Icons.list_alt,
                    label: 'Exercises',
                    onTap: () => context.push('/exercises'),
                  ),
                  _QuickAction(
                    icon: Icons.history,
                    label: 'History',
                    onTap: () => context.push('/history'),
                  ),
                  _QuickAction(
                    icon: Icons.emoji_events_outlined,
                    label: 'Progress',
                    onTap: () => context.push('/history'),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),
              Text('Today', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),

              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Reps today',
                      value: '$todayReps',
                      trailing: ProgressRing(percent: percent, radius: 22),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: StatCard(
                      label: 'Workout time',
                      value: '$todayMinutes min',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              PillNavBar(
                currentIndex: 0,
                items: const [
                  PillNavItem(icon: Icons.home_rounded, label: 'Home'),
                  PillNavItem(icon: Icons.list_alt, label: 'Exercises'),
                  PillNavItem(icon: Icons.bolt, label: 'Workout'),
                  PillNavItem(icon: Icons.person_outline, label: 'Profile'),
                ],
                onTap: (i) {
                  if (i == 1) context.push('/exercises');
                  if (i == 3) context.push('/history');
                },
              ),
            ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.surface,
            child: Icon(icon, color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
