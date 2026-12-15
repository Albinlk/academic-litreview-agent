import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../components/stitch_components.dart';
import '../design/stitch_tokens.dart';
import '../services/api_service.dart';
import 'results.dart';

class StatusScreen extends ConsumerStatefulWidget {
  const StatusScreen({
    super.key,
    required this.runId,
    required this.topic,
  });

  final String runId;
  final String topic;

  @override
  ConsumerState<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends ConsumerState<StatusScreen> {
  Timer? _timer;
  RunStatus? _status;

  static const _stages = [
    ('Crawling web and databases...', 'searching'),
    ('Filtering and scoring papers...', 'scoring'),
    ('Generating summaries...', 'summarizing'),
    ('Writing draft literature-review section...', 'draft_ready'),
  ];

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    return Scaffold(
      appBar: const ResearchAppBar(showBackButton: true),
      bottomNavigationBar: const ResearchBottomNavBar(
        activeTab: ResearchTab.search,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: StitchTokens.md,
            vertical: StitchTokens.lg,
          ),
          children: [
            Text(
              'Literature Review in Progress',
              textAlign: TextAlign.center,
              style: StitchTokens.headlineLarge.copyWith(fontSize: 24),
            ),
            const SizedBox(height: StitchTokens.xl),
            Center(
              child: LoadingCard(
                progress: status?.progress ?? 0,
                message: status?.message ?? 'Starting literature review...',
              ),
            ),
            const SizedBox(height: StitchTokens.xl),
            _TimelineList(stages: _stages, status: status),
            const SizedBox(height: StitchTokens.xl),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Abort Process'),
                style: TextButton.styleFrom(
                  foregroundColor: StitchTokens.secondary,
                  textStyle: StitchTokens.buttonLabel.copyWith(
                    color: StitchTokens.secondary,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: StitchTokens.md,
                    vertical: StitchTokens.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(StitchTokens.roundedMd),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _poll() async {
    try {
      final status =
          await ref.read(apiServiceProvider).getRunStatus(widget.runId);
      if (!mounted) return;
      setState(() => _status = status);
      if (status.isDone) {
        _timer?.cancel();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ResultsScreen(topic: widget.topic),
          ),
        );
      } else if (status.hasFailed) {
        _timer?.cancel();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(status.error ?? 'The review run failed.')),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}

class _TimelineList extends StatelessWidget {
  const _TimelineList({required this.stages, required this.status});

  final List<(String, String)> stages;
  final RunStatus? status;

  bool _isDone(String stage, String? current) {
    const order = ['searching', 'scoring', 'summarizing', 'draft_ready'];
    if (current == null) return false;
    return order.indexOf(current) > order.indexOf(stage);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < stages.length; i++) ...[
          StatusCard(
            stage: stages[i].$1,
            isActive: status?.stage == stages[i].$2,
            isDone: _isDone(stages[i].$2, status?.stage),
          ),
          if (i < stages.length - 1) const SizedBox(height: StitchTokens.sm),
        ],
      ],
    );
  }
}
