import 'package:cloud_firestore/cloud_firestore.dart';

/// A document in the Firestore `interviews` collection (created in Phase 8).
class InterviewRecord {
  const InterviewRecord({
    required this.interviewId,
    required this.topic,
    required this.difficulty,
    required this.overallScore,
    required this.durationMinutes,
    this.createdAt,
  });

  final String interviewId;
  final String topic;
  final String difficulty;
  final int overallScore;

  /// Stored in Firestore under the `duration` field, in minutes.
  final int durationMinutes;
  final DateTime? createdAt;

  factory InterviewRecord.fromMap(String id, Map<String, dynamic> map) {
    return InterviewRecord(
      interviewId: id,
      topic: (map['topic'] as String?) ?? 'Interview',
      difficulty: (map['difficulty'] as String?) ?? '',
      overallScore: (map['overallScore'] as num?)?.toInt() ?? 0,
      durationMinutes: (map['duration'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
