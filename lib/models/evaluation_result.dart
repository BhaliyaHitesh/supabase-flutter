/// Model representing the evaluation result of a subjective answer
class EvaluationResult {
  /// Overall score out of 100
  final double score;

  /// Percentage representation (same as score)
  final double percentage;

  /// Detailed feedback text
  final String feedback;

  /// Breakdown of scores by criteria
  final EvaluationCriteria criteria;

  /// Overall remarks or summary
  final String overallRemarks;

  EvaluationResult({
    required this.score,
    required this.percentage,
    required this.feedback,
    required this.criteria,
    required this.overallRemarks,
  });

  /// Create from JSON response from AI
  factory EvaluationResult.fromJson(Map<String, dynamic> json) {
    return EvaluationResult(
      score: (json['score'] ?? 0).toDouble(),
      percentage: (json['percentage'] ?? 0).toDouble(),
      feedback: json['feedback'] ?? '',
      criteria: EvaluationCriteria.fromJson(json['criteria'] ?? {}),
      overallRemarks: json['overallRemarks'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'percentage': percentage,
      'feedback': feedback,
      'criteria': criteria.toJson(),
      'overallRemarks': overallRemarks,
    };
  }
}

/// Detailed breakdown of evaluation criteria
class EvaluationCriteria {
  /// Score for relevance to the topic (out of 20)
  final double relevance;

  /// Score for clarity of ideas (out of 20)
  final double clarity;

  /// Score for structure (introduction, body, conclusion) (out of 20)
  final double structure;

  /// Score for grammar and spelling (out of 20)
  final double grammar;

  /// Score for vocabulary and expression (out of 20)
  final double vocabulary;

  EvaluationCriteria({
    required this.relevance,
    required this.clarity,
    required this.structure,
    required this.grammar,
    required this.vocabulary,
  });

  factory EvaluationCriteria.fromJson(Map<String, dynamic> json) {
    return EvaluationCriteria(
      relevance: (json['relevance'] ?? 0).toDouble(),
      clarity: (json['clarity'] ?? 0).toDouble(),
      structure: (json['structure'] ?? 0).toDouble(),
      grammar: (json['grammar'] ?? 0).toDouble(),
      vocabulary: (json['vocabulary'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'relevance': relevance,
      'clarity': clarity,
      'structure': structure,
      'grammar': grammar,
      'vocabulary': vocabulary,
    };
  }

  /// Get total score from all criteria
  double get totalScore =>
      relevance + clarity + structure + grammar + vocabulary;
}
