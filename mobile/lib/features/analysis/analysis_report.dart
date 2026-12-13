enum AnalysisSource { example, proxy }

final class AnalysisReport {
  const AnalysisReport._({
    required this.source,
    required this.score,
    required this.fluency,
    required this.pace,
    required this.pauses,
    this.confidence,
  });

  const AnalysisReport.example()
    : this._(
        source: AnalysisSource.example,
        score: 72,
        fluency: 74,
        pace: 76,
        pauses: 66,
      );

  final AnalysisSource source;
  final int score;
  final int fluency;
  final int pace;
  final int pauses;
  final double? confidence;

  bool get isExample => source == AnalysisSource.example;
  bool get hasLowConfidence => confidence != null && confidence! < .65;

  factory AnalysisReport.fromProxy(Map<String, Object?> json) {
    final confidence = json['confidence'];
    final ratings = json['ratings'];
    if (confidence is! num ||
        !confidence.isFinite ||
        confidence < 0 ||
        confidence > 1 ||
        ratings is! Map<String, Object?>) {
      throw const FormatException('Invalid analysis response');
    }
    return AnalysisReport._(
      source: AnalysisSource.proxy,
      score: _rating(json['score']),
      fluency: _rating(ratings['fluency']),
      pace: _rating(ratings['pace']),
      pauses: _rating(ratings['pauses']),
      confidence: confidence.toDouble(),
    );
  }

  factory AnalysisReport.fromJson(Map<String, Object?> json) {
    return switch (json['source']) {
      'example' => const AnalysisReport.example(),
      'proxy' => AnalysisReport.fromProxy(json),
      _ => throw const FormatException('Invalid result source'),
    };
  }

  Map<String, Object?> toJson() => {
    'source': source.name,
    'score': score,
    'confidence': confidence,
    'ratings': {'fluency': fluency, 'pace': pace, 'pauses': pauses},
  };
}

int _rating(Object? value) {
  if (value is! int || value < 0 || value > 100) {
    throw const FormatException('Invalid analysis rating');
  }
  return value;
}
