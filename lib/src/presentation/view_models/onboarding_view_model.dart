import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_usage_summary.dart';
import '../../domain/models/preferred_limit.dart';
import '../../domain/models/restriction_rule.dart';
import '../../domain/models/usage_item.dart';
import '../../domain/repositories/settings_repository.dart';

/// The goal picked on the last onboarding page. Each one suggests a daily
/// preferred time for the usual distracting categories.
enum OnboardingGoal {
  lessScrolling(30),
  moreFocus(45),
  betterBalance(60);

  const OnboardingGoal(this.minutes);

  final int minutes;

  static const categories = [
    UsageCategory.entertainment,
    UsageCategory.communication,
  ];
}

class OnboardingState {
  const OnboardingState({
    this.isLoading = true,
    this.isCompleted = false,
    this.selectedAppKeys = const <String>{},
    this.appMinutes = const <String, int>{},
    this.goal = OnboardingGoal.moreFocus,
    this.pauseWhenOver = false,
    this.isSaving = false,
    this.errorMessage,
  });

  /// Preferred time a newly picked app starts with.
  static const defaultAppMinutes = 30;

  final bool isLoading;
  final bool isCompleted;
  final Set<String> selectedAppKeys;
  final Map<String, int> appMinutes;
  final OnboardingGoal goal;

  /// Also add a soft block (pause screen) at each picked app's time.
  final bool pauseWhenOver;
  final bool isSaving;
  final String? errorMessage;

  int minutesFor(String appKey) => appMinutes[appKey] ?? defaultAppMinutes;

  OnboardingState copyWith({
    bool? isLoading,
    bool? isCompleted,
    Set<String>? selectedAppKeys,
    Map<String, int>? appMinutes,
    OnboardingGoal? goal,
    bool? pauseWhenOver,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OnboardingState(
      isLoading: isLoading ?? this.isLoading,
      isCompleted: isCompleted ?? this.isCompleted,
      selectedAppKeys: selectedAppKeys ?? this.selectedAppKeys,
      appMinutes: appMinutes ?? this.appMinutes,
      goal: goal ?? this.goal,
      pauseWhenOver: pauseWhenOver ?? this.pauseWhenOver,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class OnboardingViewModel extends StateNotifier<OnboardingState> {
  OnboardingViewModel({required SettingsRepository settingsRepository})
    : _settingsRepository = settingsRepository,
      super(const OnboardingState());

  final SettingsRepository _settingsRepository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      state = state.copyWith(
        isLoading: false,
        isCompleted: await _settingsRepository.onboardingCompleted(),
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  void toggleApp(String appKey) {
    final next = Set<String>.of(state.selectedAppKeys);
    if (!next.add(appKey)) {
      next.remove(appKey);
    }
    state = state.copyWith(selectedAppKeys: next, clearError: true);
  }

  void setSelectedApps(Set<String> appKeys) =>
      state = state.copyWith(selectedAppKeys: appKeys, clearError: true);

  void setAppMinutes(String appKey, int minutes) => state = state.copyWith(
    appMinutes: {...state.appMinutes, appKey: minutes.clamp(1, 24 * 60 - 1)},
  );

  void setGoal(OnboardingGoal goal) => state = state.copyWith(goal: goal);

  void setPauseWhenOver(bool value) =>
      state = state.copyWith(pauseWhenOver: value);

  /// Saves a preferred time for each picked app and the goal's categories
  /// (never replacing one the user already set), plus soft blocks when
  /// [OnboardingState.pauseWhenOver] is on, then finishes onboarding.
  Future<void> complete(List<AppUsageSummary> summaries) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final names = {
        for (final summary in summaries) summary.appKey: summary.appName,
      };
      final saved = await _settingsRepository.preferredLimits();
      final appLimits = [
        for (final appKey in state.selectedAppKeys)
          PreferredLimit(
            appKey: appKey,
            appName: names[appKey] ?? appKey,
            minutes: state.minutesFor(appKey),
          ),
      ];
      await _settingsRepository.setPreferredLimits([
        ...saved.where((old) => !appLimits.any(old.hasSameTarget)),
        ...appLimits,
        for (final category in OnboardingGoal.categories)
          if (!saved.any((old) => old.category == category))
            PreferredLimit(category: category, minutes: state.goal.minutes),
      ]);
      if (state.pauseWhenOver) {
        for (final appKey in state.selectedAppKeys) {
          await _settingsRepository.saveRestrictionRule(
            RestrictionRule.dailyLimit(
              appKey: appKey,
              appName: names[appKey] ?? appKey,
              limitMinutes: state.minutesFor(appKey),
            ),
          );
        }
      }
      await _settingsRepository.setOnboardingCompleted(true);
      state = state.copyWith(isSaving: false, isCompleted: true);
    } catch (error) {
      state = state.copyWith(isSaving: false, errorMessage: error.toString());
    }
  }

  Future<void> skip() async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await _settingsRepository.setOnboardingCompleted(true);
      state = state.copyWith(isSaving: false, isCompleted: true);
    } catch (error) {
      state = state.copyWith(isSaving: false, errorMessage: error.toString());
    }
  }
}
