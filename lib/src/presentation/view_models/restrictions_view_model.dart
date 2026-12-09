import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/platform_usage_data_source.dart';
import '../../domain/models/app_usage_summary.dart';
import '../../domain/models/block_routine.dart';
import '../../domain/models/platform_capabilities.dart';
import '../../domain/models/preferred_limit.dart';
import '../../domain/models/restriction_rule.dart';
import '../../domain/models/restriction_event.dart';
import '../../domain/models/usage_session.dart';
import '../../domain/repositories/report_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/usage_repository.dart';

class RestrictionsState {
  const RestrictionsState({
    required this.platform,
    this.rules = const <RestrictionRule>[],
    this.routines = const <BlockRoutine>[],
    this.preferredLimits = const <PreferredLimit>[],
    this.todayUsage = const <AppUsageSummary>[],
    this.hasOverlayPermission = true,
    this.hasNotificationsPermission = true,
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
  });

  factory RestrictionsState.initial(UsagePlatform platform) {
    final capabilities = PlatformCapabilities.forPlatform(platform);
    return RestrictionsState(
      platform: platform,
      hasOverlayPermission: !capabilities.overlayPermission,
      hasNotificationsPermission: !capabilities.notificationsPermission,
      isLoading: true,
    );
  }

  final UsagePlatform platform;
  final List<RestrictionRule> rules;
  final List<BlockRoutine> routines;
  final List<PreferredLimit> preferredLimits;
  final List<AppUsageSummary> todayUsage;
  final bool hasOverlayPermission;
  final bool hasNotificationsPermission;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;

  RestrictionsState copyWith({
    List<RestrictionRule>? rules,
    List<BlockRoutine>? routines,
    List<PreferredLimit>? preferredLimits,
    List<AppUsageSummary>? todayUsage,
    bool? hasOverlayPermission,
    bool? hasNotificationsPermission,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RestrictionsState(
      platform: platform,
      rules: rules ?? this.rules,
      routines: routines ?? this.routines,
      preferredLimits: preferredLimits ?? this.preferredLimits,
      todayUsage: todayUsage ?? this.todayUsage,
      hasOverlayPermission: hasOverlayPermission ?? this.hasOverlayPermission,
      hasNotificationsPermission:
          hasNotificationsPermission ?? this.hasNotificationsPermission,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class RestrictionsViewModel extends StateNotifier<RestrictionsState> {
  RestrictionsViewModel({
    required SettingsRepository settingsRepository,
    required PlatformUsageDataSource platformDataSource,
    UsageRepository? usageRepository,
    required UsagePlatform platform,
    ReportRepository? reportRepository,
  }) : _settingsRepository = settingsRepository,
       _platformDataSource = platformDataSource,
       _usageRepository = usageRepository,
       _reportRepository = reportRepository,
       super(RestrictionsState.initial(platform));

  final SettingsRepository _settingsRepository;
  final PlatformUsageDataSource _platformDataSource;
  final UsageRepository? _usageRepository;
  final ReportRepository? _reportRepository;

  Future<void> load() async {
    if (state.isSaving) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final (rules, routines, todayUsage, preferredLimits) = await (
        _readRules(),
        _settingsRepository.blockRoutines(),
        _loadTodayUsage(),
        _settingsRepository.preferredLimits(),
      ).wait;
      final (hasOverlayPermission, hasNotificationsPermission) = await (
        _platformDataSource.hasOverlayPermission(),
        _platformDataSource.hasNotificationsPermission(),
      ).wait;
      state = state.copyWith(
        rules: rules,
        routines: routines,
        preferredLimits: preferredLimits,
        todayUsage: todayUsage,
        hasOverlayPermission: hasOverlayPermission,
        hasNotificationsPermission: hasNotificationsPermission,
        isLoading: false,
      );
      await _sync(rules, routines);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  // Preserve ordinary imports/clears, but native enforcement has the final say
  // when a local change would remove or weaken an actively protected rule.
  Future<List<RestrictionRule>> _readRules({
    bool recoverAccepted = false,
  }) async {
    final source = _platformDataSource;
    if (source is RestrictionChangeDataSource) {
      final json = await (source as RestrictionChangeDataSource)
          .readRestrictionConfiguration();
      if (json != null) {
        final native = pruneExpiredBlockNowRules(decodeRules(json));
        final local = await _settingsRepository.restrictionRules();
        if (encodeRules(native) != encodeRules(local)) {
          if (!recoverAccepted) {
            try {
              await _sync(local, await _settingsRepository.blockRoutines());
              return local;
            } catch (_) {
              // A protected native rule cannot be bypassed by replacing SQLite.
            }
          }
          for (final rule in native) {
            await _settingsRepository.saveRestrictionRule(rule);
          }
          for (final rule in local) {
            if (!native.any(
              (r) => r.appKey == rule.appKey && r.type == rule.type,
            )) {
              await _settingsRepository.removeRestrictionRule(
                rule.appKey,
                rule.type,
              );
            }
          }
        }
        return native;
      }
    }
    return _settingsRepository.restrictionRules();
  }

  Future<void> _authorize(List<RestrictionRule> rules) async {
    final source = _platformDataSource;
    for (final rule in rules) {
      if (source is RestrictionChangeDataSource) {
        final status = await (source as RestrictionChangeDataSource)
            .requestRestrictionChange(rule.appKey, rule.type.jsonName);
        if (status != 'allowed') throw StateError('restriction:$status');
      } else if (rule.difficulty != RestrictionDifficulty.easy) {
        throw StateError('restriction:unavailable');
      }
    }
  }

  Future<void> saveRule(RestrictionRule rule, {RestrictionRule? replacing}) {
    return _mutateRules(() async {
      final rules = await _readRules();
      final changed = rules
          .where(
            (r) =>
                r.appKey == rule.appKey &&
                (r.type == rule.type || r.type == replacing?.type),
          )
          .toList();
      await _authorize(changed);
      final next = [...rules.where((r) => !changed.contains(r)), rule];
      await _sync(next, state.routines);
      // Native validation happens before local persistence, including edits that
      // change type. Never remove a protected rule as a separate UI operation.
      await _settingsRepository.saveRestrictionRule(rule);
      if (replacing != null && replacing.type != rule.type) {
        await _settingsRepository.removeRestrictionRule(
          replacing.appKey,
          replacing.type,
        );
      }
    });
  }

  Future<void> deleteRule(String appKey, RestrictionRuleType type) {
    return _mutateRules(() async {
      final rules = await _readRules();
      final removed = rules
          .where((r) => r.appKey == appKey && r.type == type)
          .toList();
      await _authorize(removed);
      await _sync(
        rules.where((r) => !removed.contains(r)).toList(),
        state.routines,
      );
      await _settingsRepository.removeRestrictionRule(appKey, type);
    });
  }

  Future<void> unblockAppNow({
    required String appKey,
    required int usageSecondsToday,
    DateTime? now,
  }) {
    return _mutateRules(() async {
      final currentRules = await _readRules();
      final fresh = _usageRepository == null
          ? null
          : await _usageRepository.getTodaySummaries();
      final usage = fresh == null
          ? usageSecondsToday
          : fresh
                    .where((a) => a.appKey == appKey)
                    .firstOrNull
                    ?.totalDurationSeconds ??
                0;
      final checkedAt = now ?? DateTime.now();
      final blockingRules = currentRules
          .where(
            (rule) => rule.appKey == appKey && rule.blocksAt(checkedAt, usage),
          )
          .toList();
      await _authorize(blockingRules);
      await _sync(
        currentRules.where((r) => !blockingRules.contains(r)).toList(),
        state.routines,
      );
      for (final rule in blockingRules) {
        await _settingsRepository.removeRestrictionRule(rule.appKey, rule.type);
      }
      if (blockingRules.isNotEmpty) {
        try {
          await _reportRepository?.recordRestrictionEvent(
            RestrictionEvent(
              id: 'unblocked:${checkedAt.microsecondsSinceEpoch}:$appKey',
              appKey: appKey,
              appName: blockingRules.first.appName,
              type: RestrictionEventType.unblocked,
              occurredAt: checkedAt,
              reason: 'manual',
            ),
          );
        } catch (_) {
          // Unblocking must succeed even if analytics persistence is unavailable.
        }
      }
    });
  }

  /// Blocks [appKey] for [duration] from [now] with a block-now rule, the same
  /// rule the restriction editor makes. Daily limits and schedules are other
  /// rule types and stay untouched. A running block that already ends later is
  /// kept as it is, never shortened. Returns when the app's block now ends, or
  /// null when nothing was saved (see [RestrictionsState.errorMessage]).
  Future<DateTime?> quickBlock({
    required String appKey,
    required String appName,
    required Duration duration,
    DateTime? now,
  }) async {
    final from = now ?? DateTime.now();
    final until = from.add(duration).millisecondsSinceEpoch;
    int? end;
    await _mutateRules(() async {
      final rules = await _readRules();
      final blockNow = rules
          .where(
            (r) => r.appKey == appKey && r.type == RestrictionRuleType.blockNow,
          )
          .toList();
      final running = blockNow.where((r) => r.blocksAt(from, 0)).firstOrNull;
      if (running != null && running.untilMs! >= until) {
        end = running.untilMs;
        return;
      }
      // Extending keeps the running block's difficulty; the native guard
      // decides, as for any change to an active rule.
      final rule =
          running?.copyWith(untilMs: until) ??
          RestrictionRule.blockNow(
            appKey: appKey,
            appName: appName,
            until: DateTime.fromMillisecondsSinceEpoch(until),
          );
      await _authorize(blockNow);
      await _sync([
        ...rules.where((r) => !blockNow.contains(r)),
        rule,
      ], state.routines);
      await _settingsRepository.saveRestrictionRule(rule);
      end = until;
    });
    return end == null || state.errorMessage != null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(end!);
  }

  /// Runs [mutation], then reloads rules, rechecks the overlay permission,
  /// and pushes the new configuration to the platform side.
  Future<void> _mutateRules(Future<void> Function() mutation) async {
    if (state.isSaving) return;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await mutation();
      final rules = await _readRules();
      final hasOverlayPermission = await _platformDataSource
          .hasOverlayPermission();
      state = state.copyWith(
        rules: rules,
        hasOverlayPermission: hasOverlayPermission,
        isSaving: false,
      );
    } catch (error) {
      try {
        state = state.copyWith(rules: await _readRules(recoverAccepted: true));
      } catch (_) {
        // Keep the original failure visible if storage is still unavailable.
      }
      state = state.copyWith(isSaving: false, errorMessage: error.toString());
    }
  }

  Future<void> openOverlaySettings() async {
    await _platformDataSource.openOverlaySettings();
  }

  Future<void> requestNotificationsPermission() async {
    final granted = await _platformDataSource.requestNotificationsPermission();
    state = state.copyWith(hasNotificationsPermission: granted);
  }

  Future<void> refreshOverlayPermission() async {
    final (hasOverlayPermission, hasNotificationsPermission) = await (
      _platformDataSource.hasOverlayPermission(),
      _platformDataSource.hasNotificationsPermission(),
    ).wait;
    state = state.copyWith(
      hasOverlayPermission: hasOverlayPermission,
      hasNotificationsPermission: hasNotificationsPermission,
    );
    await _sync(state.rules, state.routines);
  }

  Future<void> saveRoutine(BlockRoutine routine) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _settingsRepository.saveBlockRoutine(routine);
      final routines = await _settingsRepository.blockRoutines();
      state = state.copyWith(routines: routines, isSaving: false);
      await _sync(state.rules, routines);
    } catch (error) {
      state = state.copyWith(isSaving: false, errorMessage: error.toString());
    }
  }

  Future<void> refreshRoutineUsage() async {
    try {
      state = state.copyWith(todayUsage: await _loadTodayUsage());
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<List<AppUsageSummary>> _loadTodayUsage() async {
    final usageRepository = _usageRepository;
    if (usageRepository == null) {
      return const <AppUsageSummary>[];
    }
    try {
      return await usageRepository.getTodaySummaries();
    } catch (_) {
      return const <AppUsageSummary>[];
    }
  }

  Future<void> setRoutineEnabled(BlockRoutine routine, bool isEnabled) {
    return saveRoutine(routine.copyWith(isEnabled: isEnabled));
  }

  Future<void> deleteRoutine(String id) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _settingsRepository.removeBlockRoutine(id);
      final routines = await _settingsRepository.blockRoutines();
      state = state.copyWith(routines: routines, isSaving: false);
      await _sync(state.rules, routines);
    } catch (error) {
      state = state.copyWith(isSaving: false, errorMessage: error.toString());
    }
  }

  Future<void> savePreferredLimit(PreferredLimit limit) =>
      _replacePreferredLimit(limit, keep: true);

  Future<void> removePreferredLimit(PreferredLimit limit) =>
      _replacePreferredLimit(limit, keep: false);

  Future<void> _replacePreferredLimit(
    PreferredLimit limit, {
    required bool keep,
  }) async {
    if (state.isSaving || state.isLoading) return;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final limits = [
        ...await _settingsRepository.preferredLimits().then(
          (saved) => saved.where((other) => !other.hasSameTarget(limit)),
        ),
        if (keep) limit,
      ];
      await _settingsRepository.setPreferredLimits(limits);
      state = state.copyWith(preferredLimits: limits, isSaving: false);
      await _sync(state.rules, state.routines);
    } catch (error) {
      state = state.copyWith(isSaving: false, errorMessage: error.toString());
    }
  }

  /// A category limit follows the apps in that category, so moving an app
  /// between categories must reach the blocker.
  Future<void> resyncPreferredLimits() async {
    if (state.isSaving || state.isLoading) return;
    try {
      await _sync(state.rules, state.routines);
    } catch (_) {
      // Nothing to show: the next sync carries the same data.
    }
  }

  Future<void> _sync(
    List<RestrictionRule> rules,
    List<BlockRoutine> routines,
  ) async {
    return _platformDataSource.syncRestrictions(
      encodeRestrictionConfiguration(
        rules,
        routines,
        preferredLimits: await _preferredLimitsForBlocker(),
      ),
    );
  }

  // ponytail: the app list is read once per launch, so an app installed later
  // joins its category limit from the next launch.
  List<AppUsageSummary> _installedApps = const [];

  /// Soft limits never stand in the way of enforcement: on any failure the
  /// rules and routines still sync.
  Future<List<Map<String, Object>>> _preferredLimitsForBlocker() async {
    try {
      final limits = await _settingsRepository.preferredLimits();
      if (_installedApps.isEmpty && limits.any((l) => l.category != null)) {
        _installedApps = await _platformDataSource.getInstalledApps();
      }
      return preferredLimitsForBlocker(
        limits,
        installedApps: _installedApps,
        categoryOverrides: await _settingsRepository.appCategoryOverrides(),
        excludedApps: await _settingsRepository.excludedApps(),
      );
    } catch (_) {
      return const [];
    }
  }
}
