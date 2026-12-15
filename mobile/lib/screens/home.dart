import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../components/stitch_components.dart';
import '../design/stitch_tokens.dart';
import '../services/api_service.dart';
import 'status.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _topicController = TextEditingController();
  bool _isSubmitting = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut));
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _topicController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ResearchAppBar(),
      bottomNavigationBar: const ResearchBottomNavBar(
        activeTab: ResearchTab.search,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(StitchTokens.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'New Literature Review',
                        textAlign: TextAlign.center,
                        style: StitchTokens.headlineLarge,
                      ),
                      const SizedBox(height: StitchTokens.xl),
                      TopicInputCard(
                        controller: _topicController,
                        onSubmit: _isSubmitting ? null : _startRun,
                      ),
                      const SizedBox(height: StitchTokens.xl),
                      ButtonPrimary(
                        label: _isSubmitting
                            ? 'Starting...'
                            : 'Run Literature Review',
                        icon: _isSubmitting ? null : Icons.travel_explore,
                        onPressed: _isSubmitting ? null : _startRun,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startRun() async {
    final topic = _topicController.text.trim();
    if (topic.length < 2) {
      _showMessage('Enter a research topic first.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final run = await ref.read(apiServiceProvider).startRun(topic);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => StatusScreen(runId: run.id, topic: topic),
        ),
      );
    } on ApiException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
