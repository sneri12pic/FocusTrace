import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/daily_check_in_repository.dart';
import '../../domain/models/weekly_reflection.dart';
import '../app_theme.dart';
import '../haptics.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import 'weekly_reflection_screen.dart';

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

final dailyCheckInRepositoryProvider = Provider<DailyCheckInRepository>(
  (ref) => DailyCheckInRepository(ref.watch(localDataSourceProvider)),
);

/// Today's tracked total, or null when the dashboard is not on a measured
/// today.
final checkInScreenTimeProvider = Provider.autoDispose<int?>((ref) {
  final state = ref.watch(dashboardViewModelProvider);
  return state.isToday && !state.showsUsageUnavailable
      ? state.totalDurationSeconds
      : null;
});

final todayCheckInProvider = FutureProvider.autoDispose<DailyCheckIn?>(
  (ref) => ref.watch(dailyCheckInRepositoryProvider).load(_today()),
);

/// Opens the check-in; refreshes the home banner when it closes.
Future<void> openDailyCheckIn(BuildContext context, WidgetRef ref) async {
  await Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const DailyCheckInScreen()));
  ref.invalidate(todayCheckInProvider);
}

/// "How did today feel?" above Usage Bubbles, with the theme's hippo peeking
/// over the card below it.
class DailyCheckInBanner extends ConsumerWidget {
  const DailyCheckInBanner({super.key});

  static String hippo(AppThemeChoice theme) =>
      'assets/checkin/peek-${switch (theme) {
        AppThemeChoice.midnight => 'midnight',
        AppThemeChoice.peachRose => 'peach-rose',
        AppThemeChoice.paper => 'paper',
        AppThemeChoice.sage => 'sage',
      }}.webp';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final saved = ref.watch(todayCheckInProvider).asData?.value;
    return InkWell(
      key: const ValueKey('daily-check-in-banner'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => openDailyCheckIn(context, ref),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Image.asset(
              hippo(ref.watch(appThemeProvider)),
              height: 64,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.checkInBannerTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    saved == null
                        ? l10n.checkInBannerSubtitle
                        : l10n.checkInBannerSaved(
                            reflectionMoodLabel(context, saved.mood),
                          ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 8, 22),
            child: Icon(Icons.chevron_right, color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }
}

class DailyCheckInScreen extends ConsumerStatefulWidget {
  const DailyCheckInScreen({super.key});

  @override
  ConsumerState<DailyCheckInScreen> createState() => _DailyCheckInScreenState();
}

class _DailyCheckInScreenState extends ConsumerState<DailyCheckInScreen> {
  final _note = TextEditingController();
  final _day = _today();
  ReflectionMood? _mood;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    ref.read(dailyCheckInRepositoryProvider).load(_day).then((saved) {
      if (!mounted || saved == null || _mood != null) return;
      setState(() => _mood = saved.mood);
      _note.text = saved.note;
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final mood = _mood;
    if (mood == null || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(dailyCheckInRepositoryProvider)
          .save(_day, DailyCheckIn(mood: mood, note: _note.text));
      if (!mounted) return;
      Haptics.confirm();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.reflectionSaved)));
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.commonUnexpectedError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final light = theme.brightness == Brightness.light;
    final screenTime = ref.watch(checkInScreenTimeProvider);
    final hairline = light ? Border.all(color: colors.outlineVariant) : null;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    final mood = _mood ?? ReflectionMood.balanced;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.checkInTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.checkInSubtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat.MMMMEEEEd(
                Localizations.localeOf(context).toString(),
              ).format(_day),
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            // ponytail: one pink-hippo scene set for every theme, like the
            // weekly reflection; themed scenes need new artwork.
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 1.85,
                child: AnimatedSwitcher(
                  duration: duration,
                  child: Image.asset(
                    'assets/reflection/${mood.name}.webp',
                    key: ValueKey(mood),
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            if (screenTime != null) ...[
              const SizedBox(height: 12),
              Container(
                key: const ValueKey('check-in-screen-time'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: hairline,
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule_outlined, color: colors.onSurface),
                    const SizedBox(width: 12),
                    // Wraps the number under the label at large text.
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(
                            l10n.checkInScreenTime,
                            style: theme.textTheme.bodyLarge,
                          ),
                          Text(
                            l10n.compactDuration(Duration(seconds: screenTime)),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              l10n.checkInQuestion,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ReflectionMoodPicker(
              mood: _mood,
              enabled: !_saving,
              onChanged: (mood) => setState(() => _mood = mood),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.checkInNoteLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('check-in-note'),
              controller: _note,
              enabled: !_saving,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(500)],
              decoration: InputDecoration(
                hintText: l10n.checkInNoteHint,
                filled: true,
                fillColor: colors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colors.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colors.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('check-in-save'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: _mood != null && !_saving ? _save : null,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.reflectionSave),
            ),
            const SizedBox(height: 4),
            TextButton(
              key: const ValueKey('check-in-not-now'),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: colors.onSurfaceVariant,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.checkInNotNow),
            ),
          ],
        ),
      ),
    );
  }
}

/// The optional 9 PM reminder. Android owns the schedule; this mirrors it.
class CheckInReminderNotifier extends StateNotifier<bool> {
  CheckInReminderNotifier(this._ref) : super(false) {
    _load();
  }

  static const _channel = MethodChannel('focustrace/usage');
  final Ref _ref;

  Future<void> _load() async {
    try {
      final enabled = await _channel.invokeMethod<bool>('getCheckInReminder');
      if (mounted) state = enabled ?? false;
    } catch (_) {}
  }

  Future<void> setEnabled(bool enabled) async {
    if (enabled) {
      final granted = await _ref
          .read(platformDataSourceProvider)
          .requestNotificationsPermission()
          .catchError((_) => false);
      if (!granted) return;
    }
    Haptics.tick();
    state = enabled;
    try {
      await _channel.invokeMethod<void>('setCheckInReminder', enabled);
    } catch (_) {}
  }

  /// True once when the app was opened from the reminder notification.
  static Future<bool> consumeLaunch() async {
    try {
      return await _channel.invokeMethod<bool>('consumeCheckInLaunch') ?? false;
    } catch (_) {
      return false;
    }
  }
}

final checkInReminderProvider =
    StateNotifierProvider<CheckInReminderNotifier, bool>(
      (ref) => CheckInReminderNotifier(ref),
    );
