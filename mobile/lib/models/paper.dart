import 'summary.dart';

class Paper {
  const Paper({
    required this.id,
    required this.title,
    this.abstract,
    this.year,
    this.venue,
    this.doi,
    this.pdfUrl,
    this.source,
    this.topic,
    this.relevance,
    this.novelty,
    this.venueScore,
    this.summary,
  });

  final String id;
  final String title;
  final String? abstract;
  final int? year;
  final String? venue;
  final String? doi;
  final String? pdfUrl;
  final String? source;
  final String? topic;
  final double? relevance;
  final double? novelty;
  final double? venueScore;
  final Summary? summary;

  factory Paper.fromJson(Map<String, dynamic> json) {
    return Paper(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled paper',
      abstract: json['abstract'] as String?,
      year: json['year'] as int?,
      venue: json['venue'] as String?,
      doi: json['doi'] as String?,
      pdfUrl: json['pdf_url'] as String?,
      source: json['source'] as String?,
      topic: json['topic'] as String?,
      relevance: _asDouble(json['relevance']),
      novelty: _asDouble(json['novelty']),
      venueScore: _asDouble(json['venue_score']),
      summary: Summary(
        summary: json['summary'] as String? ?? '',
        problem: json['problem'] as String? ?? '',
        method: json['method'] as String? ?? '',
        result: json['result'] as String? ?? '',
        limitation: json['limitation'] as String? ?? '',
      ),
    );
  }

  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
