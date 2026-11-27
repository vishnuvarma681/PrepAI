import 'package:cloud_firestore/cloud_firestore.dart';

/// A document in the Firestore `analyses` collection (created in Phase 5).
class AnalysisRecord {
  const AnalysisRecord({
    required this.analysisId,
    required this.atsScore,
    required this.summary,
    required this.recommendations,
    this.createdAt,
  });

  final String analysisId;
  final int atsScore;
  final String summary;
  final List<String> recommendations;
  final DateTime? createdAt;

  factory AnalysisRecord.fromMap(String id, Map<String, dynamic> map) {
    return AnalysisRecord(
      analysisId: id,
      atsScore: (map['atsScore'] as num?)?.toInt() ?? 0,
      summary: (map['summary'] as String?) ?? '',
      recommendations: ((map['recommendations'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
