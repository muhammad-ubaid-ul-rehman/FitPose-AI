import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../providers/workout_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/progress_ring.dart';

/// Live workout screen — camera preview + rep/accuracy rings + a
/// chat-style feedback bubble, echoing the coach mockup's inline
/// activity cards. Backed live by [workoutProvider] (PoseDetector ->
/// ExerciseValidator -> RepCounter pipeline from the logic phase).
class WorkoutScreen extends ConsumerStatefulWidget {
  final String exerciseId;
  const WorkoutScreen({super.key, required this.exerciseId});

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  late final ExerciseType _type;

  @override
  void initState() {
    super.initState();
    _type = ExerciseType.values.byName(widget.exerciseId);
    // Kick off camera + pose detection once the frame is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(workoutProvider(_type).notifier).start().catchError((e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera/pose init failed: $e')),
        );
      });
    });
  }

  Future<void> _endWorkout() async {
    final session = await ref.read(workoutProvider(_type).notifier).stop();
    if (!mounted) return;
    context.pushReplacement('/summary/${session.id}');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutProvider(_type));

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Camera preview placeholder — real preview widget (e.g.
            // CameraPreview(controller)) needs the controller exposed
            // from PoseDetectorMobile; kept as a placeholder here since
            // this screen only depends on the abstract PoseDetector.
            Positioned.fill(
              child: Container(
                color: const Color(0xFF111111),
                alignment: Alignment.center,
                child: Icon(
                  state.poseDetected
                      ? Icons.accessibility_new
                      : Icons.camera_alt_outlined,
                  color: Colors.white24,
                  size: 64,
                ),
              ),
            ),

            // Top bar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _endWorkout,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  Text(
                    _type.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Live stat cards (rep count + accuracy rings)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: 72,
              child: Row(
                children: [
                  Expanded(
                    child: _LiveStat(
                      label: 'Reps',
                      value: '${state.totalReps}',
                      percent: state.totalReps == 0
                          ? 0
                          : state.correctReps / state.totalReps,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _LiveStat(
                      label: 'Correct reps',
                      value: '${state.correctReps}',
                      percent: state.totalReps == 0
                          ? 0
                          : state.correctReps / state.totalReps,
                    ),
                  ),
                ],
              ),
            ),

            // Feedback bubble (chat-style, like the coach mockup)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: 160,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
                child: Text(
                  state.lastFeedback ??
                      "Get in position — I'll start counting once I see your full body.",
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),

            // Suggestion chips + floating action button
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.lg,
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.bolt, color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SuggestionChip(label: 'Pause', onTap: () {}),
                      const SizedBox(width: AppSpacing.sm),
                      SuggestionChip(label: 'End workout', onTap: _endWorkout),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveStat extends StatelessWidget {
  final String label;
  final String value;
  final double percent;

  const _LiveStat({
    required this.label,
    required this.value,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ProgressRing(percent: percent, radius: 18, lineWidth: 4),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}
