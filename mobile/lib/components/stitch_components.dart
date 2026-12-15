import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/stitch_tokens.dart';
import '../models/paper.dart';

// Shared App Bar

/// Consistent "Research Intelligence" app bar used across all screens.
class ResearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ResearchAppBar({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: StitchTokens.background,
        border: Border(
          bottom: BorderSide(color: StitchTokens.outlineVariant, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StitchTokens.md),
          child: Row(
            children: [
              // Left: back or hamburger
              SizedBox(
                width: 40,
                height: 40,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    showBackButton ? Icons.arrow_back : Icons.menu,
                    color: StitchTokens.primary,
                  ),
                  onPressed: showBackButton
                      ? () => Navigator.of(context).maybePop()
                      : null,
                  tooltip: showBackButton ? 'Back' : 'Menu',
                ),
              ),
              // Centre: brand title
              Expanded(
                child: Center(
                  child: Text(
                    'Research Intelligence',
                    style: StitchTokens.headlineMedium,
                  ),
                ),
              ),
              // Right: avatar
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: StitchTokens.surfaceContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: StitchTokens.outlineVariant),
                ),
                child: const Center(
                  child: Icon(
                    Icons.person_outline,
                    size: 18,
                    color: StitchTokens.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Bottom Navigation Bar

enum ResearchTab { search, library, trends, settings }

class ResearchBottomNavBar extends StatelessWidget {
  const ResearchBottomNavBar({
    super.key,
    this.activeTab = ResearchTab.search,
  });

  final ResearchTab activeTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: StitchTokens.surface,
        border: Border(
          top: BorderSide(color: StitchTokens.outlineVariant, width: 1),
        ),
      ),
      height: 72 + MediaQuery.of(context).padding.bottom,
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavTab(
            icon: Icons.search,
            label: 'Search',
            isActive: activeTab == ResearchTab.search,
          ),
          _NavTab(
            icon: Icons.auto_stories,
            label: 'Library',
            isActive: activeTab == ResearchTab.library,
          ),
          _NavTab(
            icon: Icons.trending_up,
            label: 'Trends',
            isActive: activeTab == ResearchTab.trends,
          ),
          _NavTab(
            icon: Icons.settings_outlined,
            label: 'Settings',
            isActive: activeTab == ResearchTab.settings,
          ),
        ],
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.label,
    required this.isActive,
  });

  final IconData icon;
  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding:
          const EdgeInsets.symmetric(horizontal: StitchTokens.md, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? StitchTokens.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(StitchTokens.xl),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isActive
                ? StitchTokens.onSecondaryContainer
                : StitchTokens.textSecondary,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: StitchTokens.caption.copyWith(
              fontSize: 11,
              color: isActive
                  ? StitchTokens.onSecondaryContainer
                  : StitchTokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class ButtonPrimary extends StatefulWidget {
  const ButtonPrimary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  @override
  State<ButtonPrimary> createState() => _ButtonPrimaryState();
}

class _ButtonPrimaryState extends State<ButtonPrimary> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          AnimatedRotation(
            turns: _hovered ? 0.05 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Icon(widget.icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: StitchTokens.sm),
        ],
        Text(widget.label, style: StitchTokens.buttonLabel),
      ],
    );

    final button = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: widget.onPressed == null ? 1.0 : (_hovered ? 1.02 : 1.0),
        duration: const Duration(milliseconds: 150),
        child: FilledButton(
          onPressed: widget.onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: _hovered && widget.onPressed != null
                ? StitchTokens.primaryContainer
                : StitchTokens.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor:
                StitchTokens.primary.withValues(alpha: 0.5),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
            shape: const StadiumBorder(),
            textStyle: StitchTokens.buttonLabel,
            elevation: _hovered ? 3 : 0,
            shadowColor: StitchTokens.primary.withValues(alpha: 0.4),
            padding: const EdgeInsets.symmetric(
              horizontal: StitchTokens.xl,
              vertical: 12,
            ),
          ),
          child: content,
        ),
      ),
    );

    if (widget.fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

// ButtonSecondary

class ButtonSecondary extends StatelessWidget {
  const ButtonSecondary({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.download_rounded, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: StitchTokens.primary,
        side: const BorderSide(color: StitchTokens.primary, width: 1.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StitchTokens.roundedMd),
        ),
        textStyle:
            StitchTokens.buttonLabel.copyWith(color: StitchTokens.primary),
        padding: const EdgeInsets.symmetric(
          horizontal: StitchTokens.md,
          vertical: StitchTokens.sm,
        ),
      ),
    );
  }
}

class TopicInputCard extends StatefulWidget {
  const TopicInputCard({super.key, required this.controller, this.onSubmit});

  final TextEditingController controller;
  final VoidCallback? onSubmit;

  @override
  State<TopicInputCard> createState() => _TopicInputCardState();
}

class _TopicInputCardState extends State<TopicInputCard> {
  final _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: StitchTokens.surface,
        borderRadius: BorderRadius.circular(StitchTokens.roundedMd),
        border: Border.all(
          color:
              _isFocused ? StitchTokens.primary : StitchTokens.outlineVariant,
          width: _isFocused ? 1.5 : 1.0,
        ),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: StitchTokens.primary.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      padding: const EdgeInsets.all(StitchTokens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RESEARCH TOPIC',
            style: StitchTokens.caption.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: StitchTokens.secondary,
            ),
          ),
          const SizedBox(height: StitchTokens.sm),
          KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.enter &&
                  (HardwareKeyboard.instance.isControlPressed ||
                      HardwareKeyboard.instance.isMetaPressed)) {
                widget.onSubmit?.call();
              }
            },
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              minLines: 4,
              maxLines: 6,
              style: StitchTokens.bodyLarge,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText:
                    'Enter research topic (e.g., Ethical implications of LLMs in healthcare)',
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: _isFocused ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(
              ignoring: !_isFocused,
              child: Column(
                children: [
                  const SizedBox(height: StitchTokens.md),
                  Divider(
                    color: StitchTokens.surfaceVariant,
                    thickness: 1,
                    height: 1,
                  ),
                  const SizedBox(height: StitchTokens.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ctrl + Enter to submit',
                        style: StitchTokens.caption
                            .copyWith(color: StitchTokens.outline),
                      ),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: StitchTokens.secondary,
                          ),
                          tooltip: 'Clear',
                          onPressed: () {
                            widget.controller.clear();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingCard extends StatelessWidget {
  const LoadingCard({super.key, required this.progress, this.message});

  final int progress;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: progress / 100,
                  backgroundColor: StitchTokens.surfaceContainerHigh,
                  color: StitchTokens.primary,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$progress%',
                    style: StitchTokens.headlineLarge
                        .copyWith(fontSize: 26, letterSpacing: -0.5),
                  ),
                  Text(
                    'Estimating',
                    style: StitchTokens.caption.copyWith(
                      color: StitchTokens.secondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: StitchTokens.md),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: StitchTokens.bodyMedium
                .copyWith(color: StitchTokens.textSecondary),
          ),
        ],
      ],
    );
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.stage,
    required this.isActive,
    required this.isDone,
  });

  final String stage;
  final bool isActive;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final String statusLabel;
    final Color statusColor;
    final Color borderColor;
    final Color bgColor;

    if (isDone) {
      statusLabel = 'COMPLETED';
      statusColor = StitchTokens.secondary;
      borderColor = StitchTokens.outlineVariant;
      bgColor = StitchTokens.surfaceContainerLow;
    } else if (isActive) {
      statusLabel = 'ANALYZING';
      statusColor = StitchTokens.primary;
      borderColor = StitchTokens.primary;
      bgColor = StitchTokens.surface;
    } else {
      statusLabel = 'PENDING';
      statusColor = StitchTokens.outline;
      borderColor = StitchTokens.outlineVariant;
      bgColor = Colors.transparent;
    }

    return Opacity(
      opacity: isDone || isActive ? 1.0 : 0.5,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(StitchTokens.roundedMd),
          border: Border.all(color: borderColor, width: 1.0),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: StitchTokens.primary.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(StitchTokens.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _StatusDot(isActive: isActive, isDone: isDone),
                      const SizedBox(width: StitchTokens.sm),
                      if (isActive)
                        const Icon(Icons.sync,
                            size: 14, color: StitchTokens.primary),
                      if (isActive) const SizedBox(width: StitchTokens.xs),
                      Text(
                        statusLabel,
                        style: StitchTokens.caption.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: StitchTokens.sm),
                  Text(
                    stage,
                    style: StitchTokens.headlineMedium.copyWith(
                      color: isDone
                          ? StitchTokens.textSecondary
                          : StitchTokens.textPrimary,
                      decoration: isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: StitchTokens.outlineVariant,
                    ),
                  ),
                ],
              ),
            ),
            // Active card: animated progress bar underline
            if (isActive)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _ActiveProgressBar(),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusDot extends StatefulWidget {
  const _StatusDot({required this.isActive, required this.isDone});
  final bool isActive;
  final bool isDone;

  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _scale = Tween<double>(begin: 0.7, end: 1.3).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _opacity = Tween<double>(begin: 0.3, end: 0.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    if (widget.isActive) _ctrl.repeat(reverse: false);
  }

  @override
  void didUpdateWidget(_StatusDot old) {
    super.didUpdateWidget(old);
    if (widget.isActive && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.isActive && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isDone) {
      return Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: StitchTokens.surfaceVariant,
          shape: BoxShape.circle,
          border: Border.all(color: StitchTokens.outline),
        ),
        child: const Center(
          child: Icon(Icons.check, size: 10, color: StitchTokens.primary),
        ),
      );
    }
    if (widget.isActive) {
      return SizedBox(
        width: 16,
        height: 16,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: _opacity.value,
                child: Transform.scale(
                  scale: _scale.value,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: StitchTokens.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: StitchTokens.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: StitchTokens.outlineVariant, width: 2),
        color: StitchTokens.background,
      ),
    );
  }
}

class _ActiveProgressBar extends StatefulWidget {
  @override
  State<_ActiveProgressBar> createState() => _ActiveProgressBarState();
}

class _ActiveProgressBarState extends State<_ActiveProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 4, color: StitchTokens.surfaceVariant),
          Container(
            height: 4,
            color: StitchTokens.surfaceVariant,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.3 + _anim.value * 0.5,
              child: Container(color: StitchTokens.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class PaperListItem extends StatefulWidget {
  const PaperListItem({super.key, required this.paper});

  final Paper paper;

  @override
  State<PaperListItem> createState() => _PaperListItemState();
}

class _PaperListItemState extends State<PaperListItem> {
  bool _expanded = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final paper = widget.paper;
    final summary = paper.summary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: StitchTokens.surface,
          borderRadius: BorderRadius.circular(StitchTokens.roundedMd),
          border: Border.all(
            color: _hovered || _expanded
                ? StitchTokens.primary
                : StitchTokens.outlineVariant,
            width: 1.0,
          ),
        ),
        padding: const EdgeInsets.all(StitchTokens.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: title + expand button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paper.title,
                        style: StitchTokens.headlineMedium,
                      ),
                      const SizedBox(height: StitchTokens.xs),
                      Text(
                        _formatMeta(paper),
                        style: StitchTokens.bodyMedium.copyWith(
                          color: StitchTokens.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: StitchTokens.sm),
                SizedBox(
                  width: 40,
                  height: 40,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    iconSize: 24,
                    color: StitchTokens.secondary,
                    tooltip: _expanded ? 'Collapse' : 'View full summary',
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: AnimatedRotation(
                      turns: _expanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.expand_more),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: StitchTokens.sm),
            // Inline score pairs
            _ScoreRow(relevance: paper.relevance, novelty: paper.novelty),
            const SizedBox(height: StitchTokens.sm),
            // Summary with top divider
            const Divider(height: 1, color: StitchTokens.outlineVariant),
            const SizedBox(height: StitchTokens.sm),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: Text(
                summary?.summary.isNotEmpty == true
                    ? summary!.summary
                    : 'No summary yet.',
                maxLines: _expanded ? null : 3,
                overflow:
                    _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: StitchTokens.bodyMedium
                    .copyWith(color: StitchTokens.textSecondary),
              ),
            ),
            // Expanded detail fields
            if (_expanded && summary != null) ...[
              const SizedBox(height: StitchTokens.md),
              const Divider(height: 1, color: StitchTokens.outlineVariant),
              const SizedBox(height: StitchTokens.md),
              _SummaryField(label: 'Problem', value: summary.problem),
              _SummaryField(label: 'Method', value: summary.method),
              _SummaryField(label: 'Result', value: summary.result),
              _SummaryField(label: 'Limitation', value: summary.limitation),
            ],
          ],
        ),
      ),
    );
  }

  String _formatMeta(Paper paper) {
    final parts = <String>[];
    if (paper.year != null) parts.add(paper.year.toString());
    if (paper.venue?.isNotEmpty == true) parts.add(paper.venue!);
    return parts.isEmpty ? 'Unknown' : parts.join(' - ');
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({this.relevance, this.novelty});

  final double? relevance;
  final double? novelty;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ScorePair(label: 'Relevance', value: relevance),
        const SizedBox(width: StitchTokens.lg),
        _ScorePair(label: 'Novelty', value: novelty),
      ],
    );
  }
}

class _ScorePair extends StatelessWidget {
  const _ScorePair({required this.label, this.value});

  final String label;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final displayValue = value != null ? '${(value! * 10).round()}%' : '-';
    return Row(
      children: [
        Text(
          '$label: ',
          style: StitchTokens.caption.copyWith(color: StitchTokens.secondary),
        ),
        Text(
          displayValue,
          style: StitchTokens.buttonLabel.copyWith(
            color: StitchTokens.primary,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _SummaryField extends StatelessWidget {
  const _SummaryField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: StitchTokens.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: StitchTokens.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: StitchTokens.textPrimary,
            ),
          ),
          const SizedBox(height: StitchTokens.xs),
          Text(
            value,
            style: StitchTokens.bodyMedium
                .copyWith(color: StitchTokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
