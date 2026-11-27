/// Response of the backend `/ats-score` endpoint.
class AtsResult {
  const AtsResult({
    required this.atsScore,
    required this.summary,
    required this.matchedKeywords,
    required this.missingKeywords,
    required this.strengths,
    required this.weaknesses,
    required this.recommendations,
  });

  final int atsScore;
  final String summary;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> recommendations;

  factory AtsResult.fromJson(Map<String, dynamic> json) {
    List<String> list(String key) =>
        ((json[key] as List?) ?? const []).map((e) => e.toString()).toList();

    return AtsResult(
      atsScore: (json['atsScore'] as num?)?.toInt() ?? 0,
      summary: (json['summary'] as String?) ?? '',
      matchedKeywords: list('matchedKeywords'),
      missingKeywords: list('missingKeywords'),
      strengths: list('strengths'),
      weaknesses: list('weaknesses'),
      recommendations: list('recommendations'),
    );
  }

  Map<String, dynamic> toMap() => {
        'atsScore': atsScore,
        'summary': summary,
        'matchedKeywords': matchedKeywords,
        'missingKeywords': missingKeywords,
        'strengths': strengths,
        'weaknesses': weaknesses,
        'recommendations': recommendations,
      };
}
