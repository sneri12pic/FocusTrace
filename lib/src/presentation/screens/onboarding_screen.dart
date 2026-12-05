import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../app_theme.dart';
import '../haptics.dart';
import '../../domain/models/app_usage_summary.dart';
import '../../domain/models/platform_capabilities.dart';
import '../../domain/models/usage_item.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../view_models/onboarding_view_model.dart';
import '../widgets/app_category_widgets.dart';
import '../widgets/app_icon_avatar.dart';
import '../widgets/preferred_limits_editor.dart';
import '../widgets/routine_app_picker.dart';
import 'home_shell.dart';

class OnboardingGate extends ConsumerWidget {
  const OnboardingGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingViewModelProvider);
    // Hold the gate until installed apps arrive so the app list has real
    // icons and names right away.
    if (state.isLoading ||
        (!state.isCompleted && ref.watch(installedAppsProvider).isLoading)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // Onboarding follows the app theme, which the welcome page can change.
    return state.isCompleted ? const HomeShell() : const OnboardingScreen();
  }
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _Permission { usage, overlay, notifications }

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with WidgetsBindingObserver {
  static const _pageCount = 6;
  static const _permissionsPage = 3;
  static const _goalPage = 5;

  final PageController _pageController = PageController();
  int _page = 0;
  String _query = '';
  UsageCategory? _category;

  /// Permissions the CTA already opened, so a declined optional one does not
  /// trap the user on the permissions page.
  final Set<_Permission> _asked = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      return;
    }
    // Recheck permissions when the user comes back from system settings.
    // refreshSilently also reloads summaries, so the app list fills in right
    // after usage access is granted.
    ref.read(dashboardViewModelProvider.notifier).refreshSilently();
    ref.read(restrictionsViewModelProvider.notifier).refreshOverlayPermission();
  }

  void _goTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingViewModelProvider);

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goTo(_page - 1);
        }
      },
      child: Scaffold(
        body: SafeArea(
          // Pages scroll when they must, but never show a scrollbar.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(scrollbars: false),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: TextButton(
                        onPressed: onboardingState.isSaving
                            ? null
                            : () => ref
                                  .read(onboardingViewModelProvider.notifier)
                                  .skip(),
                        child: Text(context.l10n.onboardingSkip),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (page) => setState(() => _page = page),
                    children: [
                      const _WelcomePage(),
                      const _TimePage(),
                      const _ControlPage(),
                      _PermissionsPage(onOpen: _openPermission),
                      _buildPickAppsPage(),
                      const _GoalPage(),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _DotsIndicator(page: _page, count: _pageCount),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  child: _buildCta(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Permissions this platform asks for that are not granted yet.
  List<_Permission> _missingPermissions() {
    final dashboard = ref.watch(dashboardViewModelProvider);
    final restrictions = ref.watch(restrictionsViewModelProvider);
    final capabilities = PlatformCapabilities.forPlatform(dashboard.platform);
    return [
      if (capabilities.usageAccessPermission && !dashboard.hasUsageAccess)
        _Permission.usage,
      if (capabilities.overlayPermission && !restrictions.hasOverlayPermission)
        _Permission.overlay,
      if (capabilities.notificationsPermission &&
          !restrictions.hasNotificationsPermission)
        _Permission.notifications,
    ];
  }

  Future<void> _openPermission(_Permission permission) async {
    setState(() => _asked.add(permission));
    switch (permission) {
      case _Permission.usage:
        await ref
            .read(dashboardViewModelProvider.notifier)
            .openPermissionSettings();
      case _Permission.overlay:
        await ref
            .read(restrictionsViewModelProvider.notifier)
            .openOverlaySettings();
      case _Permission.notifications:
        await ref
            .read(restrictionsViewModelProvider.notifier)
            .requestNotificationsPermission();
    }
  }

  Widget _buildCta() {
    final l = context.l10n;
    final onboardingState = ref.watch(onboardingViewModelProvider);
    final VoidCallback? next = onboardingState.isSaving
        ? null
        : () => _goTo(_page + 1);
    switch (_page) {
      case 0:
        return _CtaButton(label: l.onboardingGetStarted, onPressed: next);
      case _permissionsPage:
        final pending = _missingPermissions()
            .where((permission) => !_asked.contains(permission))
            .firstOrNull;
        if (pending != null) {
          return _CtaButton(
            key: const ValueKey('onboarding-permissions-cta'),
            label: l.onboardingSetUpPermissions,
            onPressed: () => _openPermission(pending),
          );
        }
        return _CtaButton(
          key: const ValueKey('onboarding-permissions-cta'),
          label: l.onboardingContinue,
          onPressed: next,
        );
      case _goalPage:
        return _CtaButton(
          key: const ValueKey('onboarding-finish'),
          label: l.onboardingLetsGo,
          onPressed: onboardingState.isSaving ? null : _complete,
        );
      default:
        return _CtaButton(label: l.onboardingContinue, onPressed: next);
    }
  }

  Widget _buildPickAppsPage() {
    final l = context.l10n;
    final theme = Theme.of(context);
    final onboardingState = ref.watch(onboardingViewModelProvider);
    final onboardingViewModel = ref.read(onboardingViewModelProvider.notifier);
    final dashboardState = ref.watch(dashboardViewModelProvider);
    final overrides =
        ref.watch(appCategoriesViewModelProvider).asData?.value ??
        const <String, UsageCategory>{};
    final apps = _candidates();
    final categoryOf = {
      for (final app in apps) app.appKey: resolveUsageCategory(app, overrides),
    };
    final query = _query.trim().toLowerCase();
    final matches = [
      for (final app in apps)
        if ((_category == null || categoryOf[app.appKey] == _category) &&
            (query.isEmpty || app.appName.toLowerCase().contains(query)))
          app,
    ];
    // Without a search, the five most used plus anything already picked.
    final shown = query.isNotEmpty
        ? matches
        : [
            for (final (i, app) in matches.indexed)
              if (i < 5 || onboardingState.selectedAppKeys.contains(app.appKey))
                app,
          ];
    final present = {for (final app in apps) categoryOf[app.appKey]!};

    return RefreshIndicator(
      onRefresh: ref.read(dashboardViewModelProvider.notifier).refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        children: [
          _PageHeader(
            title: l.onboardingPickAppsTitle,
            body: l.onboardingPickAppsBody,
          ),
          const SizedBox(height: 16),
          _SearchField(onChanged: (value) => setState(() => _query = value)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l.appCategoryAll),
                  selected: _category == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final category in UsageCategory.values)
                  if (present.contains(category))
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        avatar: CategoryIcon(category),
                        label: Text(l.usageCategoryLabel(category)),
                        selected: _category == category,
                        showCheckmark: false,
                        onSelected: (_) => setState(
                          () => _category = _category == category
                              ? null
                              : category,
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (dashboardState.isLoading && apps.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (apps.isEmpty)
            _InfoCard(
              title: l.onboardingNoAppsToChooseTitle,
              body: l.onboardingNoAppsToChooseBody,
            )
          else if (shown.isEmpty)
            _InfoCard(
              title: l.onboardingNoMatchingAppsTitle,
              body: l.onboardingNoMatchingAppsBody,
            )
          else
            _Section(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          l.onboardingMostUsedToday,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        l.onboardingSetPreferredTime,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                for (final app in shown)
                  _PickAppRow(
                    app: app,
                    isSelected: onboardingState.selectedAppKeys.contains(
                      app.appKey,
                    ),
                    minutes: onboardingState.minutesFor(app.appKey),
                    onToggle: onboardingState.isSaving
                        ? null
                        : () {
                            Haptics.tick();
                            onboardingViewModel.toggleApp(app.appKey);
                          },
                    onEditMinutes: () async {
                      final minutes = await showPreferredMinutesSheet(
                        context,
                        title: app.appName,
                        minutes: onboardingState.minutesFor(app.appKey),
                      );
                      if (minutes != null) {
                        onboardingViewModel.setAppMinutes(app.appKey, minutes);
                      }
                    },
                  ),
              ],
            ),
          if (apps.isNotEmpty)
            Center(
              child: TextButton.icon(
                key: const ValueKey('onboarding-see-all-apps'),
                onPressed: () => _showAllApps(apps),
                icon: const Icon(Icons.apps),
                label: Text(l.onboardingSeeAllApps),
              ),
            ),
          Center(
            child: TextButton(
              key: const ValueKey('onboarding-choose-later'),
              onPressed: onboardingState.isSaving
                  ? null
                  : () {
                      onboardingViewModel.setSelectedApps(const {});
                      _goTo(_goalPage);
                    },
              child: Text(
                l.onboardingChooseLater,
                style: const TextStyle(decoration: TextDecoration.underline),
              ),
            ),
          ),
          if (onboardingState.errorMessage != null)
            Text(
              l.commonUnexpectedError,
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      ),
    );
  }

  /// The full list, with search and whole-category selection.
  Future<void> _showAllApps(List<AppUsageSummary> apps) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (context) => SizedBox(
          height: MediaQuery.sizeOf(context).height * .8,
          child: Consumer(
            builder: (context, ref, _) => RoutineAppPicker(
              apps: apps,
              selected: ref.watch(onboardingViewModelProvider).selectedAppKeys,
              onChanged: ref
                  .read(onboardingViewModelProvider.notifier)
                  .setSelectedApps,
            ),
          ),
        ),
      );

  /// Today's usage plus every other installed app, once each, most used
  /// first. FocusTrace itself is left out.
  List<AppUsageSummary> _candidates() {
    final usage = ref.watch(dashboardViewModelProvider).summaries;
    final installed =
        ref.watch(installedAppsProvider).valueOrNull ??
        const <AppUsageSummary>[];
    return orderRoutineCandidates([...usage, ...installed])..sort((a, b) {
      final byUsage = b.totalDurationSeconds.compareTo(a.totalDurationSeconds);
      return byUsage != 0
          ? byUsage
          : a.appName.toLowerCase().compareTo(b.appName.toLowerCase());
    });
  }

  Future<void> _complete() async {
    await ref
        .read(onboardingViewModelProvider.notifier)
        .complete(_candidates());
    if (ref.read(onboardingViewModelProvider).isCompleted) {
      await ref.read(restrictionsViewModelProvider.notifier).load();
    }
  }
}

/// Large left-aligned title with a muted line under it.
class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        if (body case final body?) ...[
          const SizedBox(height: 10),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// A rounded section panel that app rows and cards stand out from.
class _Section extends StatelessWidget {
  const _Section({
    required this.children,
    this.padding = const EdgeInsets.all(16),
  });

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppPalette.of(context).sheet,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// A tinted pill with an optional leading icon.
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.16),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The real Quiet Path mark (docs/brand/quiet-path), drawn from its SVG.
class _QuietPathLogo extends StatelessWidget {
  const _QuietPathLogo();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(40), painter: _QuietPathPainter());
}

class _QuietPathPainter extends CustomPainter {
  const _QuietPathPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 108);
    final tile = Path()
      ..moveTo(54, 0)
      ..cubicTo(94, 0, 108, 14, 108, 54)
      ..cubicTo(108, 94, 94, 108, 54, 108)
      ..cubicTo(14, 108, 0, 94, 0, 54)
      ..cubicTo(0, 14, 14, 0, 54, 0)
      ..close();
    canvas.drawPath(tile, Paint()..color = const Color(0xFF0E1520));
    canvas
      ..translate(54, 54)
      ..scale(0.128)
      ..translate(-635, -312);
    const radius = Radius.circular(45);
    final path = Path()
      ..moveTo(487, 462)
      ..lineTo(487, 428)
      ..arcToPoint(const Offset(532, 383), radius: radius)
      ..lineTo(610, 383)
      ..arcToPoint(const Offset(655, 338), radius: radius, clockwise: false)
      ..lineTo(655, 307)
      ..arcToPoint(const Offset(700, 262), radius: radius)
      ..lineTo(772, 262);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF5BC0EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 64
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      const Offset(775, 172),
      40,
      Paint()..color = const Color(0xFFA8DDF5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WelcomePage extends ConsumerWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final current = ref.watch(appThemeProvider);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _QuietPathLogo(),
                    const SizedBox(width: 12),
                    Text(
                      l.appTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _PageHeader(
                  title: l.onboardingWelcomeTitle,
                  body: l.onboardingWelcomeBody,
                ),
                const SizedBox(height: 14),
                _PrivacyPill(
                  icon: Icons.lock_outline,
                  text: l.onboardingPrivacyPill,
                ),
                const SizedBox(height: 20),
                Text(
                  l.onboardingThemePicker,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final choice in _themeOrder)
                      _ThemeOption(
                        choice: choice,
                        label: _themeName(context, choice),
                        isSelected: choice == current,
                        onTap: () {
                          Haptics.tick();
                          ref.read(appThemeProvider.notifier).select(choice);
                        },
                      ),
                  ],
                ),
                const Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: _PhoneIllustration(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _themeOrder = [
    AppThemeChoice.peachRose,
    AppThemeChoice.midnight,
    AppThemeChoice.sage,
    AppThemeChoice.paper,
  ];

  static String _themeName(BuildContext context, AppThemeChoice choice) =>
      switch (choice) {
        AppThemeChoice.midnight => context.l10n.themeMidnight,
        AppThemeChoice.paper => context.l10n.themePaper,
        AppThemeChoice.peachRose => context.l10n.themePeachRose,
        AppThemeChoice.sage => context.l10n.themeSage,
      };
}

/// A swatch that previews a theme: its background with its accent inside.
class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.choice,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final AppThemeChoice choice;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = buildAppTheme(choice).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        key: ValueKey('onboarding-theme-${choice.name}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2.5,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : Colors.transparent,
                  ),
                ),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: preview.surface,
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: preview.primary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyPill extends StatelessWidget {
  const _PrivacyPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: ShapeDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple vector art: a phone showing a bar chart between two leaves.
class _PhoneIllustration extends StatelessWidget {
  const _PhoneIllustration();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget leaf(double angle) => Transform.rotate(
      angle: angle,
      child: Container(
        width: 34,
        height: 70,
        decoration: BoxDecoration(
          color: scheme.secondary.withValues(alpha: 0.45),
          borderRadius: const BorderRadius.all(Radius.elliptical(34, 70)),
        ),
      ),
    );
    Widget bar(double height) => Container(
      width: 12,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 2.5),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(5),
      ),
    );
    return SizedBox(
      width: 300,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(left: 64, top: 30, child: leaf(-0.7)),
          Positioned(right: 64, top: 30, child: leaf(0.7)),
          Container(
            width: 104,
            height: 170,
            padding: const EdgeInsets.fromLTRB(14, 26, 14, 18),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: scheme.primary, width: 3),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [bar(26), bar(44), bar(34), bar(60)],
                  ),
                ),
                const SizedBox(height: 10),
                for (final width in const [60.0, 44.0])
                  Container(
                    width: width,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
          const Positioned(left: 26, bottom: 0, child: _Clock()),
          const Positioned(
            right: 22,
            bottom: 0,
            child: _Mascot(width: 92, height: 74),
          ),
        ],
      ),
    );
  }
}

/// A preview of the dashboard. The numbers are an example, and say so:
/// usage access is only asked for two pages later.
class _TimePage extends StatelessWidget {
  const _TimePage();

  static const _week = [1.8, 1.9, 2.1, 3.4, 1.6, 1.6, 2.4];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final locale = Localizations.localeOf(context).toString();
    // 2024-01-01 was a Monday.
    final days = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
    ];
    final rows = [
      (UsageCategory.communication, const Duration(hours: 1, minutes: 12)),
      (UsageCategory.entertainment, const Duration(minutes: 56)),
      (null, const Duration(hours: 1, minutes: 16)),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      children: [
        _PageHeader(title: l.onboardingTimeTitle, body: l.onboardingTimeBody),
        const SizedBox(height: 4),
        Stack(
          children: [
            const Positioned(
              right: 28,
              top: 0,
              child: _Mascot(width: 64, height: 50, sparks: true),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 34),
              child: _Section(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.onboardingToday,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _Pill(
                        label: l.onboardingExample,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  Text(
                    l.compactDuration(const Duration(hours: 3, minutes: 24)),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(l.onboardingScreenTime, style: muted),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 120,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var hours = 4; hours >= 0; hours--)
                              Text(l.durationHoursShort(hours), style: muted),
                            const SizedBox(height: 14),
                          ],
                        ),
                        const SizedBox(width: 8),
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: Column(
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      heightFactor: _week[i] / 4,
                                      widthFactor: 0.55,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary
                                              .withValues(
                                                alpha: i == 3 ? 1 : 0.55,
                                              ),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(5),
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(days[i], maxLines: 1, style: muted),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final (category, duration) in rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          category == null
                              ? Icon(
                                  Icons.grid_view_rounded,
                                  size: 22,
                                  color: theme.colorScheme.onSurfaceVariant,
                                )
                              : CategoryIcon(category, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              category == null
                                  ? l.usageCategoryOther
                                  : l.usageCategoryLabel(category),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            l.compactDuration(duration),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Preferred times (add by category or app) and how nudges work.
class _ControlPage extends StatelessWidget {
  const _ControlPage();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      children: [
        _PageHeader(
          title: l.onboardingControlTitle,
          body: l.onboardingControlBody,
        ),
        const SizedBox(height: 20),
        _Section(
          children: [
            _SectionTitle(
              icon: Icons.hourglass_empty_rounded,
              title: l.onboardingPreferredTime,
            ),
            const SizedBox(height: 12),
            const PreferredLimitsEditor(),
          ],
        ),
        const SizedBox(height: 14),
        _Section(
          children: [
            _SectionTitle(
              icon: Icons.notifications_none_rounded,
              title: l.onboardingNudgesTitle,
            ),
            const SizedBox(height: 8),
            Text(
              l.onboardingNudgesBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Pill(
                  icon: Icons.notifications_none_rounded,
                  label: l.onboardingNudgeLeft(
                    l.compactDuration(const Duration(minutes: 5)),
                  ),
                  color: isLight
                      ? const Color(0xFF8A5A00)
                      : const Color(0xFFFFC870),
                ),
                _Pill(
                  icon: Icons.error_outline_rounded,
                  label: l.onboardingNudgeOver(
                    l.compactDuration(const Duration(minutes: 3)),
                  ),
                  color: isLight
                      ? const Color(0xFFB3261E)
                      : const Color(0xFFFF8A80),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _PermissionsPage extends ConsumerWidget {
  const _PermissionsPage({required this.onOpen});

  final ValueChanged<_Permission> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final dashboardState = ref.watch(dashboardViewModelProvider);
    final restrictionsState = ref.watch(restrictionsViewModelProvider);
    final capabilities = PlatformCapabilities.forPlatform(
      dashboardState.platform,
    );
    final asksPermissions =
        capabilities.usageAccessPermission ||
        capabilities.overlayPermission ||
        capabilities.notificationsPermission;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      children: [
        _PageHeader(title: l.onboardingPermissionsTitle),
        const SizedBox(height: 16),
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.shield_rounded,
                size: 96,
                color: theme.colorScheme.primary,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Icon(
                  Icons.lock_rounded,
                  size: 34,
                  color: theme.colorScheme.surface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!asksPermissions)
          _InfoCard(
            title: l.onboardingNoPermissionsTitle,
            body: l.onboardingNoPermissionsBody,
          )
        else ...[
          if (capabilities.usageAccessPermission) ...[
            _PermissionTile(
              key: const ValueKey('onboarding-permission-usage'),
              icon: Icons.bar_chart_rounded,
              title: l.onboardingUsageAccessTitle,
              subtitle: l.onboardingUsageAccessBody,
              tag: l.onboardingRequired,
              isGranted: dashboardState.hasUsageAccess,
              onTap: () => onOpen(_Permission.usage),
            ),
            if (dashboardState.hasUsageAccess) const _HistoryImportNote(),
            const SizedBox(height: 10),
          ],
          if (capabilities.overlayPermission) ...[
            _PermissionTile(
              key: const ValueKey('onboarding-permission-overlay'),
              icon: Icons.filter_none_rounded,
              title: l.onboardingOverlayAccessTitle,
              subtitle: l.onboardingOverlayBody,
              tag: l.onboardingForBlocking,
              isGranted: restrictionsState.hasOverlayPermission,
              onTap: () => onOpen(_Permission.overlay),
            ),
            const SizedBox(height: 10),
          ],
          if (capabilities.notificationsPermission)
            _PermissionTile(
              key: const ValueKey('onboarding-permission-notifications'),
              icon: Icons.notifications_rounded,
              title: l.onboardingNotificationsTitle,
              subtitle: l.onboardingNotificationsBody,
              tag: l.onboardingForNudges,
              isGranted: restrictionsState.hasNotificationsPermission,
              onTap: () => onOpen(_Permission.notifications),
            ),
        ],
        const SizedBox(height: 16),
        _PrivacyPill(icon: Icons.info_outline, text: l.onboardingStaysOnPhone),
      ],
    );
  }
}

/// Once usage access is granted, imports what Android kept from before and
/// says how far back it goes, so new users know their charts aren't empty.
class _HistoryImportNote extends ConsumerWidget {
  const _HistoryImportNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final result = ref.watch(osUsageHistoryImportProvider);
    final earliest = result.asData?.value;
    final text = result.isLoading
        ? context.l10n.onboardingHistoryChecking
        : earliest == null
        ? context.l10n.onboardingHistoryNone
        : context.l10n.onboardingHistoryFound(
            DateFormat.yMMMd(
              Localizations.localeOf(context).toString(),
            ).format(earliest),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Icon(Icons.history, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              key: const ValueKey('onboarding-history-note'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.isGranted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;
  final bool isGranted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppPalette.of(context).sheet,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isGranted ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: [
              Icon(icon, size: 26, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _Pill(label: tag, color: theme.colorScheme.primary),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              isGranted
                  ? const CircleAvatar(
                      radius: 13,
                      backgroundColor: Color(0xFF2ECC71),
                      child: Icon(Icons.check, size: 17, color: Colors.white),
                    )
                  : Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickAppRow extends StatelessWidget {
  const _PickAppRow({
    required this.app,
    required this.isSelected,
    required this.minutes,
    required this.onToggle,
    required this.onEditMinutes,
  });

  final AppUsageSummary app;
  final bool isSelected;
  final int minutes;
  final VoidCallback? onToggle;
  final VoidCallback onEditMinutes;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            AppIconAvatar(
              appName: app.appName,
              iconBytes: app.iconBytes,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (app.totalDurationSeconds > 0)
                    Text(
                      l.compactDuration(app.totalDuration),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (isSelected)
              ActionChip(
                key: ValueKey('onboarding-app-minutes-${app.appKey}'),
                label: Text(l.compactDuration(Duration(minutes: minutes))),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.14,
                ),
                side: BorderSide.none,
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
                onPressed: onEditMinutes,
              ),
            Checkbox(
              value: isSelected,
              onChanged: onToggle == null ? null : (_) => onToggle!(),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalPage extends ConsumerWidget {
  const _GoalPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(onboardingViewModelProvider);
    final viewModel = ref.read(onboardingViewModelProvider.notifier);
    final goals = [
      (
        OnboardingGoal.lessScrolling,
        Icons.smartphone_rounded,
        l.onboardingGoalLessScrolling,
      ),
      (
        OnboardingGoal.moreFocus,
        Icons.track_changes_rounded,
        l.onboardingGoalMoreFocus,
      ),
      (
        OnboardingGoal.betterBalance,
        Icons.balance_rounded,
        l.onboardingGoalBalance,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      children: [
        _PageHeader(title: l.onboardingGoalTitle, body: l.onboardingGoalBody),
        const SizedBox(height: 20),
        _Section(
          padding: const EdgeInsets.symmetric(vertical: 6),
          children: [
            for (final (goal, icon, label) in goals)
              RadioListTile<OnboardingGoal>(
                key: ValueKey('onboarding-goal-${goal.name}'),
                value: goal,
                groupValue: state.goal,
                onChanged: (goal) {
                  if (goal == null) return;
                  Haptics.tick();
                  viewModel.setGoal(goal);
                },
                controlAffinity: ListTileControlAffinity.trailing,
                secondary: Icon(icon, color: theme.colorScheme.primary),
                title: Text(
                  label,
                  style: TextStyle(
                    fontWeight: goal == state.goal
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _Section(
          children: [
            _SectionTitle(
              icon: Icons.auto_awesome_rounded,
              title: l.onboardingSuggestedTitle,
            ),
            const SizedBox(height: 6),
            Text(
              l.onboardingSuggestedBody(
                l.compactDuration(Duration(minutes: state.goal.minutes)),
                l.usageCategoryLabel(OnboardingGoal.categories[0]),
                l.usageCategoryLabel(OnboardingGoal.categories[1]),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Section(
          padding: const EdgeInsets.symmetric(vertical: 4),
          children: [
            SwitchListTile(
              key: const ValueKey('onboarding-pause-toggle'),
              value: state.pauseWhenOver,
              onChanged: state.isSaving
                  ? null
                  : (value) {
                      Haptics.tick();
                      viewModel.setPauseWhenOver(value);
                    },
              title: Text(
                l.onboardingPauseTitle,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l.onboardingPauseBody),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const _SunriseArt(),
      ],
    );
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.page, required this.count});

  final int page;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == page ? 10 : 7,
            height: i == page ? 10 : 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == page
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.22),
            ),
          ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    return TextField(
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: context.l10n.onboardingSearchApps,
        isDense: true,
        filled: true,
        fillColor: AppPalette.of(context).sheet,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.6),
        ),
      ),
      onChanged: onChanged,
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return _Section(
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(body),
      ],
    );
  }
}

/// The optional mascot: a soft dome with eyes, in the theme accent.
class _Mascot extends StatelessWidget {
  const _Mascot({
    required this.width,
    required this.height,
    this.sleepy = false,
    this.sparks = false,
  });

  final double width;
  final double height;
  final bool sleepy;
  final bool sparks;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, height),
    painter: _MascotPainter(
      body: Theme.of(context).colorScheme.primary,
      sleepy: sleepy,
      sparks: sparks,
    ),
  );
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter({
    required this.body,
    required this.sleepy,
    required this.sparks,
  });

  final Color body;
  final bool sleepy;
  final bool sparks;

  @override
  void paint(Canvas canvas, Size size) {
    // Leave room on the right for the spark lines.
    final w = sparks ? size.width * 0.8 : size.width;
    final h = size.height;
    final dome = Path()
      ..moveTo(w * 0.06, h)
      ..cubicTo(-w * 0.02, h * 0.3, w * 0.24, 0, w * 0.5, 0)
      ..cubicTo(w * 0.76, 0, w * 1.02, h * 0.3, w * 0.94, h)
      ..close();
    canvas.drawPath(dome, Paint()..color = body);
    canvas.drawCircle(
      Offset(w * 0.3, h * 0.28),
      w * 0.07,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    const ink = Color(0xFF1B1B1F);
    for (final x in [w * 0.38, w * 0.62]) {
      final eye = Offset(x, h * 0.5);
      if (sleepy) {
        canvas.drawArc(
          Rect.fromCircle(center: eye, radius: w * 0.07),
          0.2,
          2.7,
          false,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.03
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawCircle(eye, w * 0.1, Paint()..color = Colors.white);
        canvas.drawCircle(
          eye + Offset(w * 0.025, w * 0.01),
          w * 0.055,
          Paint()..color = ink,
        );
      }
    }
    if (sparks) {
      final paint = Paint()
        ..color = body
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      final origin = Offset(w * 0.98, h * 0.3);
      for (final (dx, dy) in const [(0.0, -1.0), (0.7, -0.7), (1.0, 0.0)]) {
        final dir = Offset(dx, dy) * size.width * 0.06;
        canvas.drawLine(origin + dir, origin + dir * 2.4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_MascotPainter old) =>
      old.body != body || old.sleepy != sleepy || old.sparks != sparks;
}

/// A simple clock face for the welcome art.
class _Clock extends StatelessWidget {
  const _Clock();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget hand(double length, double angle) => Transform.rotate(
      angle: angle,
      child: Container(
        width: 4,
        height: length * 2,
        alignment: Alignment.topCenter,
        child: Container(
          width: 4,
          height: length,
          decoration: BoxDecoration(
            color: scheme.onSurface,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scheme.surfaceContainerLow,
        border: Border.all(color: scheme.primary, width: 5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [hand(18, 0), hand(24, 2.2)],
      ),
    );
  }
}

/// Hills, a rising sun and the sleeping mascot under the goal page.
class _SunriseArt extends StatelessWidget {
  const _SunriseArt();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const sun = Color(0xFFF6B94C);
    return SizedBox(
      height: 120,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            right: 56,
            bottom: 14,
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final angle in const [-0.5, 0.0, 0.5])
                      Transform.rotate(
                        angle: angle,
                        child: Container(
                          width: 4,
                          height: 14,
                          margin: const EdgeInsets.symmetric(horizontal: 9),
                          decoration: BoxDecoration(
                            color: sun,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: sun,
                  ),
                ),
              ],
            ),
          ),
          // A wide oval, mostly below the bottom edge, reads as a hill.
          Positioned(
            left: -40,
            right: -40,
            bottom: -60,
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.secondary.withValues(alpha: 0.3),
                borderRadius: const BorderRadius.all(
                  Radius.elliptical(260, 60),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 70,
            bottom: 18,
            child: _Mascot(width: 96, height: 72, sleepy: true),
          ),
        ],
      ),
    );
  }
}
