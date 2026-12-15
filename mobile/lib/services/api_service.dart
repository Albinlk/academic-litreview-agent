import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/paper.dart';
import '../models/summary.dart';

const _defaultBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(baseUrl: _defaultBaseUrl);
});

final resultsProvider = FutureProvider.autoDispose<ResultsResult>((ref) {
  return ref.watch(apiServiceProvider).listResults();
});

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<SearchResult> searchAcademic(String topic,
      {int maxResults = 50}) async {
    final json = await _post('/search_academic', {
      'topic': topic,
      'max_results': maxResults,
    });
    return SearchResult.fromJson(json);
  }

  Future<ScoreResult> scorePaper(String paperId, String topic) async {
    final json = await _post('/score_paper', {
      'paper_id': paperId,
      'topic': topic,
    });
    return ScoreResult.fromJson(json['scores'] as Map<String, dynamic>);
  }

  Future<SummaryResult> summarizePaper(
    String paperId,
    String topic,
    String text, {
    bool useAbstractOnly = true,
  }) async {
    final json = await _post('/summarize_paper', {
      'paper_id': paperId,
      'topic': topic,
      'text': text,
      'use_abstract_only': useAbstractOnly,
    });
    return SummaryResult.fromJson(json);
  }

  Future<ResultsResult> listResults({int page = 0, int size = 20}) async {
    final json = await _get('/results?page=$page&size=$size');
    return ResultsResult.fromJson(json);
  }

  Future<RunStatus> startRun(String topic, {int maxResults = 50}) async {
    final json = await _post('/runs', {
      'topic': topic,
      'max_results': maxResults,
    });
    return RunStatus.fromJson(json);
  }

  Future<RunStatus> getRunStatus(String runId) async {
    final json = await _get('/runs/$runId');
    return RunStatus.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl$path'));
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Could not reach the research backend.');
    }
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Could not reach the research backend.');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = decoded['detail'];
      throw ApiException(detail is String
          ? detail
          : 'The research backend returned an error.');
    }
    return decoded;
  }
}

class SearchResult {
  const SearchResult({required this.paperIds, required this.papers});

  final List<String> paperIds;
  final List<Paper> papers;

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      paperIds: (json['paper_ids'] as List<dynamic>? ?? []).cast<String>(),
      papers: (json['papers'] as List<dynamic>? ?? [])
          .map((item) => Paper.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ScoreResult {
  const ScoreResult({
    required this.relevance,
    required this.novelty,
    required this.venueScore,
  });

  final double relevance;
  final double novelty;
  final double venueScore;

  factory ScoreResult.fromJson(Map<String, dynamic> json) {
    return ScoreResult(
      relevance: (json['relevance'] as num).toDouble(),
      novelty: (json['novelty'] as num).toDouble(),
      venueScore: (json['venue_score'] as num).toDouble(),
    );
  }
}

class SummaryResult extends Summary {
  const SummaryResult({
    required super.summary,
    required super.problem,
    required super.method,
    required super.result,
    required super.limitation,
  });

  factory SummaryResult.fromJson(Map<String, dynamic> json) {
    return SummaryResult(
      summary: json['summary'] as String? ?? '',
      problem: json['problem'] as String? ?? '',
      method: json['method'] as String? ?? '',
      result: json['result'] as String? ?? '',
      limitation: json['limitation'] as String? ?? '',
    );
  }
}

class ResultsResult {
  const ResultsResult({required this.papers});

  final List<Paper> papers;

  factory ResultsResult.fromJson(Map<String, dynamic> json) {
    return ResultsResult(
      papers: (json['papers'] as List<dynamic>? ?? [])
          .map((item) => Paper.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class RunStatus {
  const RunStatus({
    required this.id,
    required this.topic,
    required this.status,
    required this.stage,
    required this.progress,
    required this.paperIds,
    this.message,
    this.error,
  });

  final String id;
  final String topic;
  final String status;
  final String stage;
  final int progress;
  final String? message;
  final String? error;
  final List<String> paperIds;

  bool get isDone => status == 'done';
  bool get hasFailed => status == 'error';

  factory RunStatus.fromJson(Map<String, dynamic> json) {
    return RunStatus(
      id: json['id'] as String,
      topic: json['topic'] as String,
      status: json['status'] as String,
      stage: json['stage'] as String,
      progress: json['progress'] as int,
      message: json['message'] as String?,
      error: json['error'] as String?,
      paperIds: (json['paper_ids'] as List<dynamic>? ?? []).cast<String>(),
    );
  }
}
