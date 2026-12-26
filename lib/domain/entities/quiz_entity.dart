import 'package:flutter/material.dart';

/// Single multiple-choice question with explanation for instant feedback.
class QuizQuestionEntity {
  const QuizQuestionEntity({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Complete MCQ quiz topic displayed in the Quizzes hub.
class QuizEntity {
  const QuizEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryLabel,
    required this.icon,
    required this.accentColor,
    required this.estimatedMinutes,
    required this.questions,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryLabel;
  final IconData icon;
  final Color accentColor;
  final int estimatedMinutes;
  final List<QuizQuestionEntity> questions;

  int get totalQuestions => questions.length;
}

/// Persisted score summary for a single quiz topic.
class QuizRecord {
  const QuizRecord({
    required this.bestScore,
    required this.latestScore,
    required this.totalQuestions,
    required this.attempts,
  });

  final int bestScore;
  final int latestScore;
  final int totalQuestions;
  final int attempts;

  double get bestPercent =>
      totalQuestions == 0 ? 0 : (bestScore / totalQuestions) * 100;

  Map<String, dynamic> toJson() => {
        'bestScore': bestScore,
        'latestScore': latestScore,
        'totalQuestions': totalQuestions,
        'attempts': attempts,
      };

  factory QuizRecord.fromJson(Map<String, dynamic> json) {
    return QuizRecord(
      bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
      latestScore: (json['latestScore'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
    );
  }
}
