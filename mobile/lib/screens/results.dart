import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../components/stitch_components.dart';
import '../design/stitch_tokens.dart';
import '../models/paper.dart';
import '../services/api_service.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key, this.topic});

  final String? topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(resultsProvider);
    return Scaffold(
      appBar: const ResearchAppBar(showBackButton: true),
      bottomNavigationBar: const ResearchBottomNavBar(
        activeTab: ResearchTab.library,
      ),
      body: SafeArea(
        child: results.when(
          data: (data) => _ResultsList(papers: data.papers, topic: topic),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(StitchTokens.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: StitchTokens.secondary),
                  const SizedBox(height: StitchTokens.md),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: StitchTokens.bodyMedium
                        .copyWith(color: StitchTokens.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          loading: () => const Center(
            child: CircularProgressIndicator(color: StitchTokens.primary),
          ),
        ),
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.papers, this.topic});

  final List<Paper> papers;
  final String? topic;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: StitchTokens.md,
        vertical: StitchTokens.lg,
      ),
      children: [
        Text(
          'Literature Review Completed',
          style:
              StitchTokens.bodyMedium.copyWith(color: StitchTokens.secondary),
        ),
        const SizedBox(height: StitchTokens.xs),
        Text(
          topic?.isNotEmpty == true ? topic! : 'Results',
          style: StitchTokens.headlineLarge,
        ),
        const SizedBox(height: StitchTokens.md),
        ButtonSecondary(
          label: 'Download draft',
          onPressed: papers.isEmpty
              ? null
              : () => Share.share(
                    _buildDraft(papers),
                    subject: 'Literature review draft',
                  ),
        ),
        const SizedBox(height: StitchTokens.xl),
        if (papers.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: StitchTokens.xl),
              child: Column(
                children: [
                  const Icon(Icons.article_outlined,
                      size: 48, color: StitchTokens.secondary),
                  const SizedBox(height: StitchTokens.md),
                  Text(
                    'No high-relevance papers found yet.',
                    style: StitchTokens.bodyMedium
                        .copyWith(color: StitchTokens.textSecondary),
                  ),
                ],
              ),
            ),
          )
        else
          for (final paper in papers) ...[
            PaperListItem(paper: paper),
            const SizedBox(height: StitchTokens.md),
          ],
      ],
    );
  }

  String _buildDraft(List<Paper> papers) {
    final buffer = StringBuffer('# Literature Review Draft\n\n');
    if (topic?.isNotEmpty == true) {
      buffer.writeln('**Topic:** $topic\n');
    }
    for (final paper in papers) {
      final summary = paper.summary;
      buffer.writeln('## ${paper.title}');
      buffer.writeln();
      buffer.writeln('- Year: ${paper.year ?? 'Unknown'}');
      buffer.writeln('- Venue: ${paper.venue ?? 'Unknown'}');
      buffer.writeln(
          '- Relevance: ${paper.relevance?.toStringAsFixed(1) ?? '-'}');
      buffer.writeln('- Novelty: ${paper.novelty?.toStringAsFixed(1) ?? '-'}');
      buffer.writeln();
      if (summary != null) {
        buffer.writeln(summary.summary);
        buffer.writeln();
        buffer.writeln('Problem: ${summary.problem}');
        buffer.writeln('Method: ${summary.method}');
        buffer.writeln('Result: ${summary.result}');
        buffer.writeln('Limitation: ${summary.limitation}');
      }
      buffer.writeln();
    }
    return buffer.toString();
  }
}
