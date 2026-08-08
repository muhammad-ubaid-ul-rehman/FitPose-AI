/// Result of grading a single rep — mirrors the corrected logic from
/// PROJECT_BRIEF.md: graded during the target phase, 25%-of-target
/// tolerance, rather than only on the final frame.
class RepResultModel {
  final int repIndex;
  final bool isCorrect;
  final double formAccuracy; // 0..1
  final String? feedback; // e.g. "Go lower", "Keep back straight"
  final DateTime timestamp;

  const RepResultModel({
    required this.repIndex,
    required this.isCorrect,
    required this.formAccuracy,
    required this.timestamp,
    this.feedback,
  });

  Map<String, dynamic> toJson() => {
        'rep_index': repIndex,
        'is_correct': isCorrect,
        'form_accuracy': formAccuracy,
        'timestamp': timestamp.toIso8601String(),
        'feedback': feedback,
      };

  factory RepResultModel.fromJson(Map<String, dynamic> json) => RepResultModel(
        repIndex: json['rep_index'] as int,
        isCorrect: json['is_correct'] as bool,
        formAccuracy: (json['form_accuracy'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
        feedback: json['feedback'] as String?,
      );
}
