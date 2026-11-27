import 'analysis_record.dart';
import 'interview_record.dart';

enum ActivityType { analysis, interview }

/// One row in the dashboard's "Recent activity" list.
class ActivityItem {
  const ActivityItem({
    required this.type,
    required this.title,
    required this.subtitle,
    this.date,
  });

  final ActivityType type;
  final String title;
  final String subtitle;
  final DateTime? date;

  factory ActivityItem.fromAnalysis(AnalysisRecord record) {
    return ActivityItem(
      type: ActivityType.analysis,
      title: 'ATS score: ${record.atsScore}/100',
      subtitle: record.summary.isEmpty ? 'Resume analysis' : record.summary,
      date: record.createdAt,
    );
  }

  factory ActivityItem.fromInterview(InterviewRecord record) {
    final level = record.difficulty.isEmpty ? '' : ' (${record.difficulty})';
    return ActivityItem(
      type: ActivityType.interview,
      title: '${record.topic} interview$level',
      subtitle: 'Overall score: ${record.overallScore}/100',
      date: record.createdAt,
    );
  }
}
