import 'package:academic_research_agent/main.dart';
import 'package:academic_research_agent/models/paper.dart';
import 'package:academic_research_agent/screens/results.dart';
import 'package:academic_research_agent/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the research topic entry screen', (tester) async {
    await tester
        .pumpWidget(const ProviderScope(child: AcademicResearchAgentApp()));

    expect(find.text('Research Intelligence'), findsOneWidget);
    expect(find.text('Run Literature Review'), findsOneWidget);
    expect(
      find.text(
          'Enter research topic (e.g., Ethical implications of LLMs in healthcare)'),
      findsOneWidget,
    );
  });

  testWidgets('shows validation when submitting an empty topic',
      (tester) async {
    await tester
        .pumpWidget(const ProviderScope(child: AcademicResearchAgentApp()));
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    button.onPressed?.call();
    await tester.pump();

    expect(find.text('Enter a research topic first.'), findsOneWidget);
  });

  testWidgets('renders results and draft action from mocked API data',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(_FakeApiService()),
        ],
        child: const MaterialApp(
          home: ResultsScreen(topic: 'agentic AI for cybersecurity'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('agentic AI for cybersecurity'), findsOneWidget);
    expect(find.text('Local MVP Paper'), findsOneWidget);
    expect(find.text('Download draft'), findsOneWidget);
    expect(find.textContaining('A concise local MVP summary'), findsOneWidget);
  });
}

class _FakeApiService extends ApiService {
  _FakeApiService() : super(baseUrl: 'http://localhost:8000');

  @override
  Future<ResultsResult> listResults({int page = 0, int size = 20}) async {
    return const ResultsResult(
      papers: [
        Paper(
          id: 'paper-1',
          title: 'Local MVP Paper',
          year: 2026,
          venue: 'arXiv',
          relevance: 8.4,
          novelty: 7.2,
          venueScore: 1.0,
          summary: SummaryResult(
            summary: 'A concise local MVP summary.',
            problem: 'Problem',
            method: 'Method',
            result: 'Result',
            limitation: 'Limitation',
          ),
        ),
      ],
    );
  }
}
