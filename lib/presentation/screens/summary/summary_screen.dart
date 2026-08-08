import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../data/models/session_model.dart';
import '../../providers/core_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/stat_card.dart';

/// Looks up one saved session by id via SessionRepository.
final _sessionByIdProvider =
    FutureProvider.family<SessionModel?, String>((ref, id) async {
  final sessions = await ref.watch(sessionRepositoryProvider).getSessions();
  for (final s in sessions) {
    if (s.id == id) return s;
  }
  return null;
});

/// Post-workout summary — big accuracy ring + stat cards.
/// Maps to gui/session_summary.py / mobile/app/screens/summary_screen.py.
class SummaryScreen extends ConsumerWidget {
  final String sessionId;
  const SummaryScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_sessionByIdProvider(sessionId));

    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load session: $e')),
          data: (session) {
            if (session == null) {
              return const Center(child: Text('Session not found'));
            }
            final accuracy = session.accuracy;
            final durationSec = session.endedAt == null
                ? 0
                : session.endedAt!.difference(session.startedAt).inSeconds;

            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Text('Workout complete',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.lg),
                  ProgressRing(
                    percent: accuracy,
                    radius: 70,
                    lineWidth: 12,
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${(accuracy * 100).round()}%',
                            style: const TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w700)),
                        const Text('accuracy', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                            label: 'Total reps',
                            value: '${session.totalReps}',
                            icon: Icons.repeat),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatCard(
                            label: 'Correct reps',
                            value: '${session.correctReps}',
                            icon: Icons.check_circle_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  StatCard(
                    label: 'Duration',
                    value: '${durationSec ~/ 60} min ${durationSec % 60} sec',
                    icon: Icons.timer_outlined,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'Back to home',
                      onPressed: () => context.go('/'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
