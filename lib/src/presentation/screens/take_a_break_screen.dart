import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../data/datasources/take_a_break_channel.dart';
import '../app_theme.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../widgets/quiet_path_logo.dart';
import '../widgets/soft_segmented.dart';

/// The app BreakActivity runs: just the break screen, in the chosen theme
/// and language.
class TakeABreakApp extends ConsumerWidget {
  const TakeABreakApp({super.key, this.channel = const TakeABreakChannel()});

  final TakeABreakChannel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLanguageViewModelProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.breakTitle,
      locale: language.language.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveLocale,
      theme: buildAppTheme(ref.watch(appThemeProvider)),
      home: language.isLoading
          ? const SizedBox.shrink()
          : TakeABreakScreen(
              channel: channel,
              theme: ref.watch(appThemeProvider),
            ),
    );
  }
}

/// The scenery for each theme. An intentional exception to the card layouts:
/// the illustration sets the mood, and the sky colour continues it upwards.
class BreakScene {
  const BreakScene(this.asset, this.sky);

  final String asset;

  /// The scenery's top edge, sampled from the image.
  final Color sky;

  static BreakScene of(AppThemeChoice theme) => switch (theme) {
    AppThemeChoice.midnight => const BreakScene('midnight', Color(0xFF0B2044)),
    AppThemeChoice.peachRose => const BreakScene(
      'peach-rose',
      Color(0xFF361C2A),
    ),
    AppThemeChoice.paper => const BreakScene('paper', Color(0xFFC7E2EB)),
    AppThemeChoice.sage => const BreakScene('sage', Color(0xFFEFE7CF)),
  };

  String get scenery => 'assets/break/scenery-$asset.webp';
  String get hippo => 'assets/break/hippo-$asset.png';

  /// Foliage that frames the open sky and the space below the controls.
  String sprig(String corner) => 'assets/break/sprig-$asset-$corner.png';
}

enum _Phase { loading, suggestion, running, done }

class TakeABreakScreen extends StatefulWidget {
  const TakeABreakScreen({
    super.key,
    required this.channel,
    required this.theme,
    this.clock = DateTime.now,
  });

  final TakeABreakChannel channel;
  final AppThemeChoice theme;
  final DateTime Function() clock;

  @override
  State<TakeABreakScreen> createState() => _TakeABreakScreenState();
}

class _TakeABreakScreenState extends State<TakeABreakScreen> {
  BreakState? _state;
  int _minutes = 5;
  Timer? _ticker;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back from the lock screen, or a recreated process: re-read the stored
    // break; the countdown always comes from its end time, never a counter.
    _lifecycle = AppLifecycleListener(onResume: _load);
    _load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final state = await widget.channel.state();
      if (!mounted) return;
      setState(() {
        if (_state == null || state.start == null) {
          _minutes = BreakSettings.breakOptions.contains(state.breakMinutes)
              ? state.breakMinutes
              : 5;
        }
        _state = state;
      });
      _syncTicker();
    } catch (_) {
      if (mounted) setState(() => _state = _fallbackState());
    }
  }

  BreakState _fallbackState() => BreakState(
    now: widget.clock(),
    suggestedContinuous: Duration.zero,
    breakMinutes: _minutes,
  );

  _Phase get _phase {
    final state = _state;
    if (state == null) return _Phase.loading;
    final end = state.end;
    if (state.start == null || end == null) return _Phase.suggestion;
    return widget.clock().isBefore(end) ? _Phase.running : _Phase.done;
  }

  Duration get _left {
    final end = _state?.end;
    if (end == null) return Duration(minutes: _minutes);
    final left = end.difference(widget.clock());
    return left.isNegative ? Duration.zero : left;
  }

  void _syncTicker() {
    _ticker?.cancel();
    if (_phase != _Phase.running) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final wasRunning = _phase == _Phase.running;
      setState(() {});
      // Ran out while open: fetch the measured away time for the summary.
      if (wasRunning && _phase == _Phase.done) {
        _ticker?.cancel();
        _load();
      }
    });
  }

  Future<void> _start() async {
    final now = widget.clock();
    setState(() {
      _state = BreakState(
        now: now,
        suggestedContinuous: _state?.suggestedContinuous ?? Duration.zero,
        breakMinutes: _minutes,
        start: now,
        end: now.add(Duration(minutes: _minutes)),
      );
    });
    _syncTicker();
    try {
      await widget.channel.start(
        _minutes,
        color: Theme.of(context).colorScheme.primary,
      );
    } catch (_) {}
  }

  Future<void> _finish() => widget.channel.finish().catchError((_) {});

  Future<void> _later() => widget.channel.later().catchError((_) {});

  @override
  Widget build(BuildContext context) {
    final scene = BreakScene.of(widget.theme);
    final theme = Theme.of(context);
    final phase = _phase;
    return PopScope(
      canPop: false,
      // Back does nothing until the break is over: skipping and ending
      // early are deliberate, held buttons on this screen.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && phase == _Phase.done) _finish();
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // The sky above the scenery, settling towards the page colour
              // below it so the controls sit on a calm, familiar surface.
              colors: [
                scene.sky,
                scene.sky,
                Color.lerp(scene.sky, theme.colorScheme.surface, 0.55)!,
              ],
              stops: const [0, 0.45, 0.85],
            ),
          ),
          child: Stack(
            children: [
              _Sprig(scene.sprig('top-left'), Alignment.topLeft),
              _Sprig(scene.sprig('bottom-right'), Alignment.bottomRight),
              SafeArea(
                child: phase == _Phase.loading
                    ? const SizedBox.expand()
                    : _content(context, scene, phase),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BreakScene scene, _Phase phase) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final state = _state!;
    final (title, body) = switch (phase) {
      _Phase.running => (l.breakRunningTitle, l.breakRunningBody),
      _Phase.done => (l.breakDoneTitle, _doneBody(l, state)),
      _ => (
        l.breakTitle,
        state.suggestedContinuous >= const Duration(minutes: 1)
            ? l.breakContinuousUse(_duration(l, state.suggestedContinuous))
            : null,
      ),
    };
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        ExcludeSemantics(
                          child: QuietPathLogo(
                            size: MediaQuery.textScalerOf(context).scale(32),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                        ),
                        if (body != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.82,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    _Scene(scene: scene),
                    _Orbit(
                      scene: scene,
                      phase: phase,
                      left: _left,
                      total: Duration(
                        minutes: phase == _Phase.suggestion
                            ? _minutes
                            : state.end!.difference(state.start!).inMinutes,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._controls(context, phase, muted),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _controls(BuildContext context, _Phase phase, Color muted) {
    final l = context.l10n;
    final theme = Theme.of(context);
    switch (phase) {
      case _Phase.suggestion:
        return [
          Semantics(
            label: l.breakLengthLabel,
            container: true,
            child: SoftSegmented(
              keyPrefix: 'break-length',
              selected: BreakSettings.breakOptions.indexOf(_minutes),
              labels: [
                for (final m in BreakSettings.breakOptions) l.breakMinutes(m),
              ],
              onSelected: (i) =>
                  setState(() => _minutes = BreakSettings.breakOptions[i]),
            ),
          ),
          const SizedBox(height: 16),
          _GlassButton(
            key: const ValueKey('break-start'),
            label: l.breakStart,
            primary: true,
            onTap: _start,
          ),
          const SizedBox(height: 8),
          if (_state!.canLater)
            _GlassButton(
              key: const ValueKey('break-later'),
              label: l.breakLater,
              hint: l.breakHoldHint,
              onHeld: _later,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l.breakLaterUsed,
                key: const ValueKey('break-later-used'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            l.breakSkipNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ];
      case _Phase.running:
        return [
          _GlassButton(
            key: const ValueKey('break-end'),
            label: l.breakEndEarly,
            hint: l.breakHoldHint,
            onHeld: _finish,
          ),
          const SizedBox(height: 12),
          Text(
            l.breakSkipNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ];
      case _Phase.done:
        return [
          _GlassButton(
            key: const ValueKey('break-done'),
            label: l.breakDone,
            primary: true,
            onTap: _finish,
          ),
        ];
      case _Phase.loading:
        return const [];
    }
  }

  /// Only claims time away that the screen really was off; otherwise it says
  /// the timer finished, and nothing more.
  String _doneBody(AppLocalizations l, BreakState state) {
    final length = state.end!.difference(state.start!).inMinutes;
    final awayMinutes = math.min((state.away.inSeconds / 60).round(), length);
    if (awayMinutes >= 1) return l.breakDoneAway(awayMinutes);
    return l.breakDoneTimer(length);
  }

  String _duration(AppLocalizations l, Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    return hours == 0
        ? l.breakMinutes(minutes)
        : l.breakHoursMinutes(hours, minutes);
  }
}

/// A frosted-glass pill: a translucent fill, a hairline border and a soft
/// highlight along its top. No backdrop blur: the page behind is a plain
/// gradient, so a blur would cost a layer and show nothing.
///
/// With [onHeld] it is a hold button: skipping and ending early take a
/// 2.1-second press, the fill shows the hold, and letting go early drains it
/// slowly, so pressing again picks up where the fill has drained to. Raw
/// pointer events, so sliding a finger while holding never resets it. Screen readers get that as a long press (double-tap and hold).
class _GlassButton extends StatefulWidget {
  const _GlassButton({
    super.key,
    required this.label,
    this.hint,
    this.onTap,
    this.onHeld,
    this.primary = false,
  }) : assert((onTap == null) != (onHeld == null));

  static const holdDuration = Duration(milliseconds: 2100);

  /// A full fill drains in this long once the finger lifts.
  static const drainDuration = Duration(milliseconds: 3000);

  final String label;
  final String? hint;
  final VoidCallback? onTap;
  final VoidCallback? onHeld;

  /// The page's main action: tinted with the theme colour.
  final bool primary;

  @override
  State<_GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<_GlassButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold;

  @override
  void initState() {
    super.initState();
    _hold =
        AnimationController(
          vsync: this,
          duration: _GlassButton.holdDuration,
          reverseDuration: _GlassButton.drainDuration,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            HapticFeedback.mediumImpact();
            widget.onHeld?.call();
            _hold.value = 0;
          }
        });
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _release() {
    if (_hold.status != AnimationStatus.completed) {
      _hold.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final held = widget.onHeld != null;
    const radius = BorderRadius.all(Radius.circular(28));
    final fill = widget.primary
        ? scheme.primary.withValues(alpha: dark ? 0.26 : 0.16)
        : Colors.white.withValues(alpha: dark ? 0.06 : 0.42);
    final border = widget.primary
        ? scheme.primary.withValues(alpha: dark ? 0.55 : 0.45)
        : (dark ? Colors.white : scheme.primary).withValues(
            alpha: dark ? 0.16 : 0.22,
          );
    return Semantics(
      button: true,
      label: widget.label,
      hint: widget.hint,
      onTap: widget.onTap,
      onLongPress: widget.onHeld,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Listener(
            onPointerDown: held ? (_) => _hold.forward() : null,
            onPointerUp: held ? (_) => _release() : null,
            onPointerCancel: held ? (_) => _release() : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 54,
                minWidth: double.infinity,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: radius,
                  border: Border.all(color: border),
                  boxShadow: dark
                      ? null
                      : [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // The soft highlight along the top edge.
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.center,
                              colors: [
                                Colors.white.withValues(
                                  alpha: dark ? 0.10 : 0.5,
                                ),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (held)
                        Positioned.fill(
                          child: AnimatedBuilder(
                            animation: _hold,
                            builder: (context, _) => FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: _hold.value,
                              child: ColoredBox(
                                color: scheme.primary.withValues(
                                  alpha: dark ? 0.30 : 0.20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: dark
                                ? Color.lerp(
                                    scheme.onSurface,
                                    scheme.primary,
                                    0.6,
                                  )
                                : scheme.primary,
                          ),
                        ),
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
}

/// A corner sprig, pinned to the screen edge behind the content.
class _Sprig extends StatelessWidget {
  const _Sprig(this.asset, this.alignment);

  final String asset;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final width = math.min(MediaQuery.sizeOf(context).width * 0.36, 200.0);
    // The top sprig starts under the status bar so the clock stays legible.
    final top = alignment.y < 0 ? MediaQuery.paddingOf(context).top : 0.0;
    return Positioned.fill(
      top: top,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Align(
            alignment: alignment,
            child: Image.asset(asset, width: width, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

/// The scenery with the hippo asleep on the rug. The hippo is never cropped;
/// only the scenery's outer edges may be, on narrow screens.
class _Scene extends StatelessWidget {
  const _Scene({required this.scene});

  final BreakScene scene;

  static const _aspect = 836 / 470;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Bleeds past the page padding to the screen edges.
            final width = constraints.maxWidth + 48;
            final height = width / _aspect;
            return SizedBox(
              width: constraints.maxWidth,
              height: height,
              child: OverflowBox(
                maxWidth: width,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00000000),
                      Color(0xFF000000),
                      Color(0xFF000000),
                      Color(0x00000000),
                    ],
                    stops: [0, 0.12, 0.8, 1],
                  ).createShader(rect),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(scene.scenery, fit: BoxFit.cover),
                      // Sprite: 627 square, pillow resting near its lower
                      // edge; centred on the rug in the lower middle.
                      Align(
                        alignment: const Alignment(0, 1.25),
                        child: FractionallySizedBox(
                          widthFactor: 0.5,
                          child: Image.asset(scene.hippo, fit: BoxFit.contain),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The countdown ring: the arc is the time left, full before the break.
/// Botanical orbit: a large MM:SS over a thin, wide elliptical path, with a
/// softly glowing bead that travels it as the break passes and a sprig at
/// either end. Drawn in code; only the bead's path repaints each second.
class _Orbit extends StatelessWidget {
  const _Orbit({
    required this.scene,
    required this.phase,
    required this.left,
    required this.total,
  });

  final BreakScene scene;
  final _Phase phase;
  final Duration left;
  final Duration total;

  static String _clock(Duration d) {
    final s = d.inSeconds;
    return '${(s ~/ 60).toString().padLeft(2, '0')}:'
        '${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final (caption, shown, elapsed) = switch (phase) {
      _Phase.running => (
        l.breakTimeRemaining,
        left,
        total.inSeconds == 0
            ? 1.0
            : (1 - left.inSeconds / total.inSeconds).clamp(0.0, 1.0),
      ),
      _Phase.done => (l.breakComplete, total, 1.0),
      _ => (l.breakLengthLabel, total, 0.0),
    };
    final ink = dark
        ? Color.lerp(scheme.onSurface, scheme.primary, 0.3)!
        : Color.lerp(scheme.primary, scheme.onSurface, 0.25)!;
    final muted = scheme.onSurfaceVariant;
    final digits = math.min(MediaQuery.textScalerOf(context).scale(62), 84.0);
    final height = digits * 2.3;
    return Semantics(
      label: phase == _Phase.running
          ? l.breakTimeLeft(l.breakMinutes((left.inSeconds / 60).ceil()))
          : '$caption, ${l.breakMinutes(total.inMinutes)}',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              // Eases the bead between the 1 s ticks instead of jumping.
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: elapsed),
                duration: const Duration(milliseconds: 900),
                builder: (context, value, _) => CustomPaint(
                  painter: _OrbitPainter(
                    elapsed: value,
                    color: scheme.primary,
                    glow: dark ? 0.55 : 0.22,
                    track: scheme.primary.withValues(alpha: dark ? 0.28 : 0.22),
                  ),
                ),
              ),
            ),
            // A sprig at each end of the orbit, growing outwards.
            Positioned(
              left: -10,
              top: height * 0.10,
              child: Transform.flip(
                flipX: true,
                child: Image.asset(scene.sprig('bottom-right'), width: 58),
              ),
            ),
            Positioned(
              right: -10,
              top: height * 0.10,
              child: Image.asset(scene.sprig('bottom-right'), width: 58),
            ),
            Align(
              alignment: const Alignment(0, -0.55),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    caption,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: muted,
                      letterSpacing: 0.3,
                    ),
                  ),
                  FittedBox(
                    child: Text(
                      _clock(shown),
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: digits,
                        height: 1.1,
                        fontWeight: FontWeight.w500,
                        color: ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (phase != _Phase.suggestion)
              Positioned(
                right: 8,
                bottom: 0,
                child: Text(
                  l.breakOfMinutes(total.inMinutes),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.elapsed,
    required this.color,
    required this.glow,
    required this.track,
  });

  final double elapsed;
  final Color color;
  final double glow;
  final Color track;

  // The lower half of a wide ellipse, its ends lifted a little above centre.
  static const _lift = 0.14;
  static const _start = math.pi + _lift;
  static const _sweep = -(math.pi + 2 * _lift);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.42),
      width: size.width - 24,
      height: size.height * 0.95,
    );
    canvas.drawArc(
      rect,
      _start,
      _sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = track,
    );
    if (elapsed > 0) {
      canvas.drawArc(
        rect,
        _start,
        _sweep * elapsed,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }
    final angle = _start + _sweep * elapsed;
    final bead = Offset(
      rect.center.dx + rect.width / 2 * math.cos(angle),
      rect.center.dy + rect.height / 2 * math.sin(angle),
    );
    canvas.drawCircle(
      bead,
      11,
      Paint()
        ..color = color.withValues(alpha: glow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(bead, 5, Paint()..color = color);
    canvas.drawCircle(
      bead.translate(-1.2, -1.2),
      1.8,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.elapsed != elapsed ||
      old.color != color ||
      old.glow != glow ||
      old.track != track;
}
