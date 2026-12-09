import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/focus_trace_local_data_source.dart';
import '../app_theme.dart';
import '../haptics.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../screens/restriction_editor_sheet.dart';

/// Durations offered when the revealed lock is held.
const quickBlockMinuteOptions = [15, 30, 60, 120];

/// How long a tap on the revealed lock blocks for. Starts at 30 minutes;
/// picking a duration from the hold menu makes it the new default.
class QuickBlockMinutesNotifier extends StateNotifier<int> {
  QuickBlockMinutesNotifier(this._source) : super(30) {
    _load();
  }

  static const settingKey = 'quick_block_minutes';

  final FocusTraceLocalDataSource _source;

  Future<void> _load() async {
    try {
      final saved = int.tryParse(await _source.readSetting(settingKey) ?? '');
      if (mounted && quickBlockMinuteOptions.contains(saved)) state = saved!;
    } catch (_) {
      // Keep 30 minutes when storage is unavailable.
    }
  }

  Future<void> set(int minutes) async {
    state = minutes;
    try {
      await _source.writeSetting(settingKey, '$minutes');
    } catch (_) {}
  }
}

final quickBlockMinutesProvider =
    StateNotifierProvider<QuickBlockMinutesNotifier, int>(
      (ref) => QuickBlockMinutesNotifier(ref.watch(localDataSourceProvider)),
    );

/// Fill behind the revealed lock: a primary wash, stronger on dark cards so
/// it reads as clearly as on the mockup.
Color quickBlockTint(ThemeData theme) => theme.colorScheme.primary.withValues(
  alpha: theme.brightness == Brightness.dark ? 0.3 : 0.14,
);

String quickBlockDurationLabel(BuildContext context, int minutes) =>
    minutes % 60 == 0
    ? context.l10n.quickBlockHours(minutes ~/ 60)
    : context.l10n.quickBlockMinutes(minutes);

/// Swipe the card left to reveal a lock; swipe right (or tap the card) to put
/// it back. Tapping the lock blocks for the default duration, holding it
/// offers [quickBlockMinuteOptions]. A swipe alone never blocks.
class QuickBlockSwipe extends ConsumerStatefulWidget {
  const QuickBlockSwipe({
    required this.appKey,
    required this.appName,
    required this.child,
    super.key,
  });

  /// Width of the revealed action area.
  static const revealWidth = 68.0;

  final String appKey;
  final String appName;

  /// The card, with no outer margin, so the action area matches its shape.
  final Widget child;

  @override
  ConsumerState<QuickBlockSwipe> createState() => _QuickBlockSwipeState();
}

class _QuickBlockSwipeState extends ConsumerState<QuickBlockSwipe>
    with SingleTickerProviderStateMixin {
  // ponytail: one global slot keeps a single card open across the list.
  static final _revealed = ValueNotifier<String?>(null);

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  final _lockKey = GlobalKey();

  bool get _isOpen => _controller.value > 0;

  @override
  void initState() {
    super.initState();
    _revealed.addListener(_onRevealedChanged);
  }

  @override
  void dispose() {
    _revealed.removeListener(_onRevealedChanged);
    if (_revealed.value == widget.appKey) _revealed.value = null;
    _controller.dispose();
    super.dispose();
  }

  void _onRevealedChanged() {
    if (_revealed.value != widget.appKey && _isOpen) _settle(false);
  }

  void _settle(bool open) {
    _controller.animateTo(open ? 1 : 0, curve: Curves.easeOutCubic);
    if (open && _revealed.value != widget.appKey) {
      Haptics.tick();
      _revealed.value = widget.appKey;
    } else if (!open && _revealed.value == widget.appKey) {
      _revealed.value = null;
    }
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final width = QuickBlockSwipe.revealWidth;
    final delta = details.primaryDelta ?? 0;
    final dir = Directionality.of(context) == TextDirection.rtl ? 1 : -1;
    _controller.value += dir * delta / width;
  }

  void _onDragEnd(DragEndDetails details) {
    final dir = Directionality.of(context) == TextDirection.rtl ? 1 : -1;
    final velocity = dir * (details.primaryVelocity ?? 0);
    _settle(velocity.abs() > 300 ? velocity > 0 : _controller.value > 0.5);
  }

  Future<void> _block(int minutes) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final label = quickBlockDurationLabel(context, minutes);
    final now = DateTime.now();
    final end = await ref
        .read(restrictionsViewModelProvider.notifier)
        .quickBlock(
          appKey: widget.appKey,
          appName: widget.appName,
          duration: Duration(minutes: minutes),
          now: now,
        );
    if (!mounted) return;
    _settle(false);
    if (end == null) {
      Haptics.refuse();
      await showRestrictionResult(context, ref);
      return;
    }
    Haptics.confirm();
    final kept = end.isAfter(now.add(Duration(minutes: minutes)));
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          kept
              ? l10n.quickBlockAlreadyBlocked(
                  widget.appName,
                  MaterialLocalizations.of(
                    context,
                  ).formatTimeOfDay(TimeOfDay.fromDateTime(end)),
                )
              : l10n.quickBlockDone(widget.appName, label),
        ),
      ),
    );
    if (!kept && mounted) {
      await promptRestrictionPermissionsIfNeeded(context, ref);
    }
  }

  Future<void> _chooseDuration() async {
    final box = _lockKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    Haptics.tick();
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    final minutes = await showDialog<int>(
      context: context,
      barrierColor: Colors.transparent,
      // The anchor is in screen coordinates.
      useSafeArea: false,
      builder: (_) => _DurationPopup(
        anchor: anchor,
        appName: widget.appName,
        current: ref.read(quickBlockMinutesProvider),
      ),
    );
    if (minutes == null || !mounted) return;
    await ref.read(quickBlockMinutesProvider.notifier).set(minutes);
    await _block(minutes);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final minutes = ref.watch(quickBlockMinutesProvider);
    final actionLabel = l10n.quickBlockLockLabel(
      widget.appName,
      quickBlockDurationLabel(context, minutes),
    );
    final shape =
        theme.cardTheme.shape ??
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: actionLabel): () =>
            _block(ref.read(quickBlockMinutesProvider)),
      },
      child: GestureDetector(
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        // The card slides under its own outline, so its far edge rounds off
        // instead of leaving the section.
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: shape,
                    color: quickBlockTint(theme),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AnimatedBuilder(
                      animation: _controller,
                      // Hidden from taps and the screen reader until revealed.
                      builder: (context, child) => IgnorePointer(
                        ignoring: !_isOpen,
                        child: ExcludeSemantics(
                          excluding: _controller.value < 1,
                          child: Opacity(
                            opacity: _controller.value,
                            child: child,
                          ),
                        ),
                      ),
                      child: SizedBox(
                        width: QuickBlockSwipe.revealWidth,
                        child: Semantics(
                          button: true,
                          label: actionLabel,
                          onLongPressHint: l10n.quickBlockHoldHint,
                          child: InkResponse(
                            key: _lockKey,
                            onTap: () => _block(minutes),
                            onLongPress: _chooseDuration,
                            radius: 28,
                            child: Center(
                              child: Icon(
                                Icons.lock_outline,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Transform.translate(
                  offset: Offset(
                    (isRtl ? 1 : -1) *
                        _controller.value *
                        QuickBlockSwipe.revealWidth,
                    0,
                  ),
                  child: child,
                ),
                // While open, a tap on the card closes it instead of acting.
                child: ValueListenableBuilder<String?>(
                  valueListenable: _revealed,
                  builder: (context, revealed, child) {
                    final open = revealed == widget.appKey;
                    return GestureDetector(
                      onTap: open ? () => _settle(false) : null,
                      child: AbsorbPointer(absorbing: open, child: child),
                    );
                  },
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact "Block X for" bubble on the theme's sheet surface, sitting above
/// the lock with its tail pointing at it (below it when there is no room).
class _DurationPopup extends StatelessWidget {
  const _DurationPopup({
    required this.anchor,
    required this.appName,
    required this.current,
  });

  static const _tail = 9.0;

  final Rect anchor;
  final String appName;
  final int current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.outlineVariant;
    final padding = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // ponytail: an estimate only decides above or below; the layout
        // delegate places the bubble by its real size.
        final rows = 40.0 * quickBlockMinuteOptions.length;
        final height =
            MediaQuery.textScalerOf(context).scale(40) + rows + 1 + _tail + 8;
        final above = anchor.top - height > padding.top + 8;
        final right = (constraints.maxWidth - anchor.right).clamp(8.0, 1e9);
        final tailX = anchor.center.dx;
        return CustomSingleChildLayout(
          delegate: _BubbleLayout(anchor: anchor, right: right, above: above),
          child: Align(
            alignment: Alignment.topLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: 168,
                maxWidth: constraints.maxWidth - 32,
              ),
              child: IntrinsicWidth(
                child: CustomPaint(
                  painter: _BubblePainter(
                    fill: AppPalette.of(context).sheet,
                    border: muted,
                    tailUp: !above,
                    tailX: tailX - (constraints.maxWidth - right),
                    tail: _tail,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: above ? 4 : _tail + 4,
                      bottom: above ? _tail + 4 : 4,
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                            child: Text(
                              context.l10n.quickBlockMenuTitle(appName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          for (final option in quickBlockMinuteOptions) ...[
                            Divider(
                              height: 1,
                              indent: 12,
                              endIndent: 12,
                              color: muted,
                            ),
                            InkWell(
                              onTap: () => Navigator.of(context).pop(option),
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                alignment: AlignmentDirectional.centerStart,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        quickBlockDurationLabel(
                                          context,
                                          option,
                                        ),
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                    // The current default, which a tap uses.
                                    if (option == current)
                                      Icon(
                                        Icons.check,
                                        size: 16,
                                        color: theme.colorScheme.primary,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Puts the bubble's tail tip just inside the lock tile, right edges lined up.
class _BubbleLayout extends SingleChildLayoutDelegate {
  const _BubbleLayout({
    required this.anchor,
    required this.right,
    required this.above,
  });

  final Rect anchor;
  final double right;
  final bool above;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    size.width - right - childSize.width,
    above ? anchor.top - childSize.height + 10 : anchor.bottom - 10,
  );

  @override
  bool shouldRelayout(_BubbleLayout old) =>
      old.anchor != anchor || old.right != right || old.above != above;
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({
    required this.fill,
    required this.border,
    required this.tailUp,
    required this.tailX,
    required this.tail,
  });

  final Color fill;
  final Color border;
  final bool tailUp;

  /// Tail tip, measured from the bubble's right edge (negative is left).
  final double tailX;
  final double tail;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Rect.fromLTRB(
      0,
      tailUp ? tail : 0,
      size.width,
      tailUp ? size.height : size.height - tail,
    );
    final x = (size.width + tailX).clamp(20.0, size.width - 20);
    final tip = tailUp ? Offset(x, 0) : Offset(x, size.height);
    final baseY = tailUp ? body.top : body.bottom;
    final path = Path.combine(
      PathOperation.union,
      Path()
        ..addRRect(RRect.fromRectAndRadius(body, const Radius.circular(14))),
      Path()
        ..moveTo(x - tail, baseY + (tailUp ? 1 : -1))
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(x + tail, baseY + (tailUp ? 1 : -1))
        ..close(),
    );
    canvas.drawShadow(path, Colors.black, 6, false);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.fill != fill ||
      old.border != border ||
      old.tailUp != tailUp ||
      old.tailX != tailX;
}
