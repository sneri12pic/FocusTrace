import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('pt'),
    Locale('uk'),
  ];

  /// No description provided for @appCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get appCategoryAll;

  /// No description provided for @appCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'App category'**
  String get appCategoryTitle;

  /// No description provided for @appCategoryAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get appCategoryAutomatic;

  /// No description provided for @appCategorySave.
  ///
  /// In en, this message translates to:
  /// **'Save category'**
  String get appCategorySave;

  /// No description provided for @appCategorySaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the category. Please try again.'**
  String get appCategorySaveError;

  /// No description provided for @usageDetailsBarChart.
  ///
  /// In en, this message translates to:
  /// **'Bar chart'**
  String get usageDetailsBarChart;

  /// No description provided for @usageDetailsAreaChart.
  ///
  /// In en, this message translates to:
  /// **'Usage trend'**
  String get usageDetailsAreaChart;

  /// No description provided for @usageDetailsChartSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your chart choice. Please try again.'**
  String get usageDetailsChartSaveError;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace'**
  String get appTitle;

  /// No description provided for @durationLessThanOneMinute.
  ///
  /// In en, this message translates to:
  /// **'<1m'**
  String get durationLessThanOneMinute;

  /// No description provided for @durationMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String durationMinutesShort(int minutes);

  /// No description provided for @durationHoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String durationHoursShort(int hours);

  /// No description provided for @durationHoursMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutesShort(int hours, int minutes);

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categoryProductivity.
  ///
  /// In en, this message translates to:
  /// **'Productivity'**
  String get categoryProductivity;

  /// No description provided for @categoryWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get categoryWeb;

  /// No description provided for @categoryCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get categoryCommunication;

  /// No description provided for @categorySystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get categorySystem;

  /// No description provided for @categoryActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get categoryActivity;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingChooseLater.
  ///
  /// In en, this message translates to:
  /// **'Choose later'**
  String get onboardingChooseLater;

  /// No description provided for @onboardingNoAppsToChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'No apps to choose yet'**
  String get onboardingNoAppsToChooseTitle;

  /// No description provided for @onboardingNoAppsToChooseBody.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace needs current usage data before it can show apps here. You can skip setup and add restrictions later from Settings.'**
  String get onboardingNoAppsToChooseBody;

  /// No description provided for @onboardingNoMatchingAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching apps'**
  String get onboardingNoMatchingAppsTitle;

  /// No description provided for @onboardingNoMatchingAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term.'**
  String get onboardingNoMatchingAppsBody;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Make time for what matters.'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Understand your screen time and build habits that feel right for you.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingNoPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to grant here'**
  String get onboardingNoPermissionsTitle;

  /// No description provided for @onboardingNoPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'These permissions are only needed on Android.'**
  String get onboardingNoPermissionsBody;

  /// No description provided for @onboardingUsageAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage access'**
  String get onboardingUsageAccessTitle;

  /// No description provided for @onboardingOverlayAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get onboardingOverlayAccessTitle;

  /// No description provided for @onboardingNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get onboardingNotificationsTitle;

  /// No description provided for @onboardingSearchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get onboardingSearchApps;

  /// No description provided for @restrictionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restrictions'**
  String get restrictionsTitle;

  /// No description provided for @restrictionsSearchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get restrictionsSearchApps;

  /// No description provided for @restrictionsAddRestriction.
  ///
  /// In en, this message translates to:
  /// **'Add restriction'**
  String get restrictionsAddRestriction;

  /// No description provided for @restrictionsAddRoutine.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get restrictionsAddRoutine;

  /// No description provided for @restrictionsRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Block routines'**
  String get restrictionsRoutinesTitle;

  /// No description provided for @restrictionsRoutinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No block routines'**
  String get restrictionsRoutinesEmptyTitle;

  /// No description provided for @restrictionsRoutinesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Group apps into a routine, then switch the whole group on or off.'**
  String get restrictionsRoutinesEmptyBody;

  /// No description provided for @restrictionsIndividualRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Individual restrictions'**
  String get restrictionsIndividualRulesTitle;

  /// No description provided for @restrictionsRoutineAppCount.
  ///
  /// In en, this message translates to:
  /// **'{count} apps'**
  String restrictionsRoutineAppCount(int count);

  /// No description provided for @restrictionsDeleteRoutine.
  ///
  /// In en, this message translates to:
  /// **'Delete routine'**
  String get restrictionsDeleteRoutine;

  /// No description provided for @routineEditorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New block routine'**
  String get routineEditorNewTitle;

  /// No description provided for @routineEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit block routine'**
  String get routineEditorEditTitle;

  /// No description provided for @routineEditorName.
  ///
  /// In en, this message translates to:
  /// **'Routine name'**
  String get routineEditorName;

  /// No description provided for @routineEditorSearchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get routineEditorSearchApps;

  /// No description provided for @routineEditorNoMatchingApps.
  ///
  /// In en, this message translates to:
  /// **'No matching apps'**
  String get routineEditorNoMatchingApps;

  /// No description provided for @routineEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save routine'**
  String get routineEditorSave;

  /// No description provided for @routineDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily shared limit'**
  String get routineDailyLimit;

  /// No description provided for @routineNoDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'No daily limit'**
  String get routineNoDailyLimit;

  /// No description provided for @routineCustomDuration.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get routineCustomDuration;

  /// No description provided for @routineChooseDuration.
  ///
  /// In en, this message translates to:
  /// **'Choose daily limit'**
  String get routineChooseDuration;

  /// No description provided for @routineNotFound.
  ///
  /// In en, this message translates to:
  /// **'This routine no longer exists.'**
  String get routineNotFound;

  /// No description provided for @routineRename.
  ///
  /// In en, this message translates to:
  /// **'Rename routine'**
  String get routineRename;

  /// No description provided for @routineAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get routineAppsTitle;

  /// No description provided for @routineAddApp.
  ///
  /// In en, this message translates to:
  /// **'Add app'**
  String get routineAddApp;

  /// No description provided for @routineAppUsage.
  ///
  /// In en, this message translates to:
  /// **'{duration} today · Included in limit'**
  String routineAppUsage(String duration);

  /// No description provided for @routineAppUsageExcluded.
  ///
  /// In en, this message translates to:
  /// **'{duration} today · Excluded from limit'**
  String routineAppUsageExcluded(String duration);

  /// No description provided for @routineRemoveApp.
  ///
  /// In en, this message translates to:
  /// **'Remove app'**
  String get routineRemoveApp;

  /// No description provided for @routineKeepOneApp.
  ///
  /// In en, this message translates to:
  /// **'A routine must keep at least one app.'**
  String get routineKeepOneApp;

  /// No description provided for @routineDeleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String routineDeleteConfirmation(String name);

  /// No description provided for @routineUsageToday.
  ///
  /// In en, this message translates to:
  /// **'Counted usage today'**
  String get routineUsageToday;

  /// No description provided for @routineNoIncludedApps.
  ///
  /// In en, this message translates to:
  /// **'Include at least one app to enable the limit'**
  String get routineNoIncludedApps;

  /// No description provided for @routineLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached · included apps are blocked until midnight'**
  String get routineLimitReached;

  /// No description provided for @routineActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get routineActive;

  /// No description provided for @routinePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get routinePaused;

  /// No description provided for @routineUsageOfLimit.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit}'**
  String routineUsageOfLimit(String used, String limit);

  /// No description provided for @routineRemaining.
  ///
  /// In en, this message translates to:
  /// **'{duration} remaining'**
  String routineRemaining(String duration);

  /// No description provided for @routineSetLimit.
  ///
  /// In en, this message translates to:
  /// **'Set limit'**
  String get routineSetLimit;

  /// No description provided for @routineEditLimit.
  ///
  /// In en, this message translates to:
  /// **'Edit limit'**
  String get routineEditLimit;

  /// No description provided for @routineRemoveLimit.
  ///
  /// In en, this message translates to:
  /// **'Remove limit'**
  String get routineRemoveLimit;

  /// No description provided for @routineUsageOnly.
  ///
  /// In en, this message translates to:
  /// **'{duration} today'**
  String routineUsageOnly(String duration);

  /// No description provided for @restrictionsPlatformStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Status only on this platform'**
  String get restrictionsPlatformStatusTitle;

  /// No description provided for @restrictionsPlatformStatusBody.
  ///
  /// In en, this message translates to:
  /// **'Rules are saved and shown here. Full-screen blocking currently runs only on Android.'**
  String get restrictionsPlatformStatusBody;

  /// No description provided for @restrictionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No app restrictions'**
  String get restrictionsEmptyTitle;

  /// No description provided for @restrictionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Long-press an app in the usage bubbles or current list to add a rule.'**
  String get restrictionsEmptyBody;

  /// No description provided for @restrictionsNoAppsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No apps available yet. Open the dashboard after usage data is available, then search here.'**
  String get restrictionsNoAppsAvailable;

  /// No description provided for @restrictionsNoMatchingApps.
  ///
  /// In en, this message translates to:
  /// **'No matching apps'**
  String get restrictionsNoMatchingApps;

  /// No description provided for @restrictionsDeleteRule.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get restrictionsDeleteRule;

  /// No description provided for @restrictionsUnblockNow.
  ///
  /// In en, this message translates to:
  /// **'Unblock now'**
  String get restrictionsUnblockNow;

  /// No description provided for @restrictionsBlockedUntil.
  ///
  /// In en, this message translates to:
  /// **'Blocked until {time}'**
  String restrictionsBlockedUntil(String time);

  /// No description provided for @restrictionsTemporaryBlockExpired.
  ///
  /// In en, this message translates to:
  /// **'Temporary block expired'**
  String get restrictionsTemporaryBlockExpired;

  /// No description provided for @restrictionsDailyLimitStatus.
  ///
  /// In en, this message translates to:
  /// **'Daily limit {limitDuration} · {usedDuration} used'**
  String restrictionsDailyLimitStatus(
    String limitDuration,
    String usedDuration,
  );

  /// No description provided for @restrictionsScheduleStatus.
  ///
  /// In en, this message translates to:
  /// **'Schedule {startTime}–{endTime}'**
  String restrictionsScheduleStatus(String startTime, String endTime);

  /// No description provided for @restrictionsOverlayPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Overlay permission required'**
  String get restrictionsOverlayPermissionTitle;

  /// No description provided for @restrictionsOverlayPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Android needs Display over other apps permission before FocusTrace can show a block screen.'**
  String get restrictionsOverlayPermissionBody;

  /// No description provided for @restrictionsOpenOverlaySettings.
  ///
  /// In en, this message translates to:
  /// **'Open Overlay Settings'**
  String get restrictionsOpenOverlaySettings;

  /// No description provided for @restrictionsRecheck.
  ///
  /// In en, this message translates to:
  /// **'Recheck'**
  String get restrictionsRecheck;

  /// No description provided for @restrictionEditorAllowFullScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow full-screen blocking?'**
  String get restrictionEditorAllowFullScreenTitle;

  /// No description provided for @restrictionEditorAllowFullScreenBody.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace needs Display over other apps permission to show a block screen when a restricted app opens.'**
  String get restrictionEditorAllowFullScreenBody;

  /// No description provided for @restrictionEditorLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get restrictionEditorLater;

  /// No description provided for @restrictionEditorOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get restrictionEditorOpenSettings;

  /// No description provided for @restrictionEditorTypeNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get restrictionEditorTypeNow;

  /// No description provided for @restrictionEditorTypeLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get restrictionEditorTypeLimit;

  /// No description provided for @restrictionEditorTypeSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get restrictionEditorTypeSchedule;

  /// No description provided for @restrictionEditorSaveRule.
  ///
  /// In en, this message translates to:
  /// **'Save rule'**
  String get restrictionEditorSaveRule;

  /// No description provided for @restrictionEditorTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get restrictionEditorTomorrow;

  /// No description provided for @restrictionEditorDailyLimitPerDay.
  ///
  /// In en, this message translates to:
  /// **'{duration} per day'**
  String restrictionEditorDailyLimitPerDay(String duration);

  /// No description provided for @dashboardDayTracked.
  ///
  /// In en, this message translates to:
  /// **'Tracked · {duration}'**
  String dashboardDayTracked(String duration);

  /// No description provided for @dashboardDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashboardDayToday;

  /// No description provided for @dashboardDayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dashboardDayYesterday;

  /// No description provided for @dashboardPreviousDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get dashboardPreviousDayTooltip;

  /// No description provided for @dashboardNextDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get dashboardNextDayTooltip;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @trackingRunsWhileOpen.
  ///
  /// In en, this message translates to:
  /// **'Tracking runs only while FocusTrace is open.'**
  String get trackingRunsWhileOpen;

  /// No description provided for @dashboardStopTracking.
  ///
  /// In en, this message translates to:
  /// **'Stop Tracking'**
  String get dashboardStopTracking;

  /// No description provided for @dashboardStartTracking.
  ///
  /// In en, this message translates to:
  /// **'Start Tracking'**
  String get dashboardStartTracking;

  /// No description provided for @dashboardNoUsageToday.
  ///
  /// In en, this message translates to:
  /// **'No usage recorded for today.'**
  String get dashboardNoUsageToday;

  /// No description provided for @dashboardNoUsageDay.
  ///
  /// In en, this message translates to:
  /// **'No usage recorded for this day.'**
  String get dashboardNoUsageDay;

  /// No description provided for @dashboardUsageUnavailableDay.
  ///
  /// In en, this message translates to:
  /// **'Usage data is currently unavailable for this day.'**
  String get dashboardUsageUnavailableDay;

  /// No description provided for @dashboardAllTimeMostUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'Most used of all time'**
  String get dashboardAllTimeMostUsedTitle;

  /// No description provided for @dashboardUnsupportedPlatform.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace MVP supports Android and Windows. Other platforms can be added later through isolated platform data sources.'**
  String get dashboardUnsupportedPlatform;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonUnexpectedError;

  /// No description provided for @usageBubblesTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage Bubbles'**
  String get usageBubblesTitle;

  /// No description provided for @usageBubblesDescription.
  ///
  /// In en, this message translates to:
  /// **'Bigger bubbles mean more time spent'**
  String get usageBubblesDescription;

  /// No description provided for @usageBubblesCurrentList.
  ///
  /// In en, this message translates to:
  /// **'Current list'**
  String get usageBubblesCurrentList;

  /// No description provided for @usageListShowAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show all (1 more)} other{Show all ({count} more)}}'**
  String usageListShowAll(int count);

  /// No description provided for @usageListShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get usageListShowLess;

  /// No description provided for @actionUnblockNow.
  ///
  /// In en, this message translates to:
  /// **'Unblock now'**
  String get actionUnblockNow;

  /// No description provided for @actionUnblockNowDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove active blocking rules'**
  String get actionUnblockNowDescription;

  /// No description provided for @actionRestrictApp.
  ///
  /// In en, this message translates to:
  /// **'Restrict app...'**
  String get actionRestrictApp;

  /// No description provided for @actionRestrictAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Block now, set a limit, or add a schedule'**
  String get actionRestrictAppDescription;

  /// No description provided for @percentageValue.
  ///
  /// In en, this message translates to:
  /// **'{percentage}%'**
  String percentageValue(String percentage);

  /// No description provided for @actionRemoveFromToday.
  ///
  /// In en, this message translates to:
  /// **'Remove from today'**
  String get actionRemoveFromToday;

  /// No description provided for @actionRemoveFromTodayDescription.
  ///
  /// In en, this message translates to:
  /// **'Hide this app from today\'s stats'**
  String get actionRemoveFromTodayDescription;

  /// No description provided for @actionExcludeFromTracking.
  ///
  /// In en, this message translates to:
  /// **'Exclude from tracking'**
  String get actionExcludeFromTracking;

  /// No description provided for @actionExcludeFromTrackingDescription.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking and hide from all stats'**
  String get actionExcludeFromTrackingDescription;

  /// No description provided for @excludeAppDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Exclude {appName}?'**
  String excludeAppDialogTitle(String appName);

  /// No description provided for @excludeAppDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The app will no longer be tracked or shown in stats. You can undo this from Settings.'**
  String get excludeAppDialogBody;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @actionExclude.
  ///
  /// In en, this message translates to:
  /// **'Exclude'**
  String get actionExclude;

  /// No description provided for @sessionTotal.
  ///
  /// In en, this message translates to:
  /// **'Total · {duration}'**
  String sessionTotal(String duration);

  /// No description provided for @sessionDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Session details not available on this platform.'**
  String get sessionDetailsUnavailable;

  /// No description provided for @sessionNoneRecorded.
  ///
  /// In en, this message translates to:
  /// **'No sessions recorded.'**
  String get sessionNoneRecorded;

  /// No description provided for @sessionLongestTitle.
  ///
  /// In en, this message translates to:
  /// **'Longest sessions'**
  String get sessionLongestTitle;

  /// No description provided for @sessionOngoingLabel.
  ///
  /// In en, this message translates to:
  /// **'{startTime} · {duration}'**
  String sessionOngoingLabel(String startTime, String duration);

  /// No description provided for @sessionRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{startTime} – {endTime} · {duration}'**
  String sessionRangeLabel(String startTime, String endTime, String duration);

  /// No description provided for @permissionWindowsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Windows privacy'**
  String get permissionWindowsPrivacyTitle;

  /// No description provided for @permissionUsageAccessRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage Access required'**
  String get permissionUsageAccessRequiredTitle;

  /// No description provided for @permissionUsageAccessRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace needs Android Usage Access to read your own app usage. Data stays local on this device.'**
  String get permissionUsageAccessRequiredBody;

  /// No description provided for @permissionOpenUsageAccessSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Usage Access Settings'**
  String get permissionOpenUsageAccessSettings;

  /// No description provided for @commonRecheck.
  ///
  /// In en, this message translates to:
  /// **'Recheck'**
  String get commonRecheck;

  /// No description provided for @trackingWindowsRunning.
  ///
  /// In en, this message translates to:
  /// **'Windows tracking is running while FocusTrace is open.'**
  String get trackingWindowsRunning;

  /// No description provided for @trackingWindowsIdle.
  ///
  /// In en, this message translates to:
  /// **'Windows tracking runs only while FocusTrace is open.'**
  String get trackingWindowsIdle;

  /// No description provided for @trackingAndroidUsageAccess.
  ///
  /// In en, this message translates to:
  /// **'Android usage is read from Usage Access.'**
  String get trackingAndroidUsageAccess;

  /// No description provided for @trackingUnsupportedPlatform.
  ///
  /// In en, this message translates to:
  /// **'Usage tracking is not supported on this platform yet.'**
  String get trackingUnsupportedPlatform;

  /// No description provided for @trackingError.
  ///
  /// In en, this message translates to:
  /// **'Tracking ran into a problem. It will retry automatically.'**
  String get trackingError;

  /// No description provided for @bubbleOpenDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get bubbleOpenDetails;

  /// No description provided for @bubblePercentageOfToday.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% of today'**
  String bubblePercentageOfToday(String percentage);

  /// No description provided for @usageBubbleSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'{appName}, {category}'**
  String usageBubbleSemanticsLabel(String appName, String category);

  /// No description provided for @usageBubbleNearLimitSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'{appName}, {category}, daily limit almost reached'**
  String usageBubbleNearLimitSemanticsLabel(String appName, String category);

  /// No description provided for @summaryLaunchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 launch} other{{count} launches}}'**
  String summaryLaunchCount(int count);

  /// No description provided for @usageTrendIncrease.
  ///
  /// In en, this message translates to:
  /// **'{period}: usage increased by {percentage}%'**
  String usageTrendIncrease(String period, int percentage);

  /// No description provided for @usageTrendDecrease.
  ///
  /// In en, this message translates to:
  /// **'{period}: usage decreased by {percentage}%'**
  String usageTrendDecrease(String period, int percentage);

  /// No description provided for @usageTrendUnchanged.
  ///
  /// In en, this message translates to:
  /// **'{period}: usage unchanged'**
  String usageTrendUnchanged(String period);

  /// No description provided for @usageTrendNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get usageTrendNew;

  /// No description provided for @usageTrendNewLabel.
  ///
  /// In en, this message translates to:
  /// **'{period}: new usage, nothing earlier to compare'**
  String usageTrendNewLabel(String period);

  /// No description provided for @usageTrendNoUsage.
  ///
  /// In en, this message translates to:
  /// **'No usage'**
  String get usageTrendNoUsage;

  /// No description provided for @usageTrendNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get usageTrendNoData;

  /// No description provided for @usageTrendUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{period}: not enough history to compare'**
  String usageTrendUnavailable(String period);

  /// No description provided for @usageComparePreviousDayToday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get usageComparePreviousDayToday;

  /// No description provided for @usageComparePreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get usageComparePreviousDay;

  /// No description provided for @usageCompareWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get usageCompareWeek;

  /// No description provided for @usageCompareMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get usageCompareMonth;

  /// No description provided for @summaryShareOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% of total'**
  String summaryShareOfTotal(String percentage);

  /// No description provided for @usageDetailsLastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get usageDetailsLastSevenDays;

  /// No description provided for @usageDetailsTimeTracked.
  ///
  /// In en, this message translates to:
  /// **'Time tracked'**
  String get usageDetailsTimeTracked;

  /// No description provided for @usageDetailsPeriodSevenDays.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get usageDetailsPeriodSevenDays;

  /// No description provided for @usageDetailsPeriodTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get usageDetailsPeriodTwoWeeks;

  /// No description provided for @usageDetailsPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'A month'**
  String get usageDetailsPeriodMonth;

  /// No description provided for @usageDetailsPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get usageDetailsPeriodYear;

  /// No description provided for @usageDetailsPeriodTotal.
  ///
  /// In en, this message translates to:
  /// **'{period}: {duration}'**
  String usageDetailsPeriodTotal(String period, String duration);

  /// No description provided for @usageDetailsMoreThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% more than yesterday'**
  String usageDetailsMoreThanYesterday(int percentage);

  /// No description provided for @usageDetailsLessThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% less than yesterday'**
  String usageDetailsLessThanYesterday(int percentage);

  /// No description provided for @usageDetailsSameAsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Same as yesterday'**
  String get usageDetailsSameAsYesterday;

  /// No description provided for @usageDetailsNoYesterdayComparison.
  ///
  /// In en, this message translates to:
  /// **'No yesterday comparison yet'**
  String get usageDetailsNoYesterdayComparison;

  /// No description provided for @usageDetailsRankLabel.
  ///
  /// In en, this message translates to:
  /// **'#{rank} most used'**
  String usageDetailsRankLabel(int rank);

  /// No description provided for @usageDetailsRankLead.
  ///
  /// In en, this message translates to:
  /// **'{duration} more than {appName}'**
  String usageDetailsRankLead(String duration, String appName);

  /// No description provided for @usageDetailsDayValue.
  ///
  /// In en, this message translates to:
  /// **'{date}: {duration}'**
  String usageDetailsDayValue(String date, String duration);

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get reportsWeekly;

  /// No description provided for @reportsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get reportsMonthly;

  /// No description provided for @reportsYearly.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get reportsYearly;

  /// No description provided for @reportsTotalUsage.
  ///
  /// In en, this message translates to:
  /// **'Total usage'**
  String get reportsTotalUsage;

  /// No description provided for @reportsDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get reportsDailyAverage;

  /// No description provided for @reportsActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get reportsActiveDays;

  /// No description provided for @reportsTimeOfDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage by time of day'**
  String get reportsTimeOfDayTitle;

  /// No description provided for @reportsHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit patterns'**
  String get reportsHabitTitle;

  /// No description provided for @reportsPeakTime.
  ///
  /// In en, this message translates to:
  /// **'Most active time'**
  String get reportsPeakTime;

  /// No description provided for @reportsFirstUse.
  ///
  /// In en, this message translates to:
  /// **'Average first use'**
  String get reportsFirstUse;

  /// No description provided for @reportsFirstApp.
  ///
  /// In en, this message translates to:
  /// **'Most common first app'**
  String get reportsFirstApp;

  /// No description provided for @reportsConsistency.
  ///
  /// In en, this message translates to:
  /// **'First-use consistency'**
  String get reportsConsistency;

  /// No description provided for @reportsVariationMinutes.
  ///
  /// In en, this message translates to:
  /// **'± {minutes} min'**
  String reportsVariationMinutes(int minutes);

  /// No description provided for @reportsWakeHeuristic.
  ///
  /// In en, this message translates to:
  /// **'First use is inferred after at least 4 hours inactive, between 04:00 and 14:00.'**
  String get reportsWakeHeuristic;

  /// No description provided for @reportsTopApps.
  ///
  /// In en, this message translates to:
  /// **'Most used apps'**
  String get reportsTopApps;

  /// No description provided for @reportsRestrictionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restriction activity'**
  String get reportsRestrictionsTitle;

  /// No description provided for @reportsBlockedAttempts.
  ///
  /// In en, this message translates to:
  /// **'Blocked attempts'**
  String get reportsBlockedAttempts;

  /// No description provided for @reportsManualUnblocks.
  ///
  /// In en, this message translates to:
  /// **'Manual unblocks'**
  String get reportsManualUnblocks;

  /// No description provided for @reportsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get reportsBlocked;

  /// No description provided for @reportsUnblocked.
  ///
  /// In en, this message translates to:
  /// **'Unblocked'**
  String get reportsUnblocked;

  /// No description provided for @reportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is not enough local data for this report yet.'**
  String get reportsEmpty;

  /// No description provided for @reportsScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Screen time'**
  String get reportsScreenTime;

  /// No description provided for @reportsPeakUsage.
  ///
  /// In en, this message translates to:
  /// **'Peak usage'**
  String get reportsPeakUsage;

  /// No description provided for @reportsNoHourlyData.
  ///
  /// In en, this message translates to:
  /// **'No hourly data for this period.'**
  String get reportsNoHourlyData;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGeneralSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneralSection;

  /// No description provided for @settingsActivityDataSection.
  ///
  /// In en, this message translates to:
  /// **'Activity & data'**
  String get settingsActivityDataSection;

  /// No description provided for @settingsSupportSection.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupportSection;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Data and privacy'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your usage history and settings stay on this device unless you export a backup. FocusTrace never uploads them.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsClearLocalData.
  ///
  /// In en, this message translates to:
  /// **'Delete local data'**
  String get settingsClearLocalData;

  /// No description provided for @settingsDataTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get settingsDataTransferTitle;

  /// No description provided for @settingsDataTransferBody.
  ///
  /// In en, this message translates to:
  /// **'Save a portable backup or restore data from another FocusTrace installation. Imports merge with data already on this device.'**
  String get settingsDataTransferBody;

  /// No description provided for @settingsExportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get settingsExportData;

  /// No description provided for @settingsImportData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get settingsImportData;

  /// No description provided for @settingsExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace backup saved.'**
  String get settingsExportSuccess;

  /// No description provided for @settingsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace backup imported.'**
  String get settingsImportSuccess;

  /// No description provided for @settingsImportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Import FocusTrace data?'**
  String get settingsImportDialogTitle;

  /// No description provided for @settingsImportDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The backup will be merged with existing local data. Matching records and settings will use the imported values.'**
  String get settingsImportDialogBody;

  /// No description provided for @settingsImportDialogDetail.
  ///
  /// In en, this message translates to:
  /// **'This includes restrictions, block routines, excluded apps and app categories when the backup has them. Nothing on this device is deleted, and the sync sign-in on this device is not changed.'**
  String get settingsImportDialogDetail;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsVibrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsVibrationTitle;

  /// No description provided for @settingsVibrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Small taps when you save, toggle or get blocked'**
  String get settingsVibrationSubtitle;

  /// No description provided for @settingsInteractionsSection.
  ///
  /// In en, this message translates to:
  /// **'Interactions'**
  String get settingsInteractionsSection;

  /// No description provided for @settingsNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Limit warnings and reminders. Opens your phone settings.'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsLanguageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystemDefault;

  /// No description provided for @settingsChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get settingsChooseLanguage;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// No description provided for @settingsChooseTheme.
  ///
  /// In en, this message translates to:
  /// **'Choose theme'**
  String get settingsChooseTheme;

  /// No description provided for @themeMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get themeMidnight;

  /// No description provided for @themePaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get themePaper;

  /// No description provided for @themePeachRose.
  ///
  /// In en, this message translates to:
  /// **'Peach Rose'**
  String get themePeachRose;

  /// No description provided for @themeSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get themeSage;

  /// No description provided for @settingsLanguageUpdateError.
  ///
  /// In en, this message translates to:
  /// **'The language preference could not be applied. Please try again.'**
  String get settingsLanguageUpdateError;

  /// No description provided for @settingsExcludedAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracking exclusions'**
  String get settingsExcludedAppsTitle;

  /// No description provided for @settingsExcludedAppsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No apps are excluded from tracking. Long-press an app on the dashboard to add one here.'**
  String get settingsExcludedAppsEmpty;

  /// No description provided for @settingsStopExcluding.
  ///
  /// In en, this message translates to:
  /// **'Stop excluding'**
  String get settingsStopExcluding;

  /// No description provided for @settingsWindowsTrackingComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: Windows tracking'**
  String get settingsWindowsTrackingComingSoon;

  /// No description provided for @settingsSendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get settingsSendFeedback;

  /// No description provided for @settingsWindowsTrackingInterval.
  ///
  /// In en, this message translates to:
  /// **'Windows tracking interval'**
  String get settingsWindowsTrackingInterval;

  /// No description provided for @settingsWindowsIdleTimeout.
  ///
  /// In en, this message translates to:
  /// **'Windows idle timeout'**
  String get settingsWindowsIdleTimeout;

  /// No description provided for @settingsClearDataDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all local data?'**
  String get settingsClearDataDialogTitle;

  /// No description provided for @settingsClearDataDeletes.
  ///
  /// In en, this message translates to:
  /// **'Deletes from this device: usage history and reports, restrictions and block routines, excluded apps, app categories and other settings.'**
  String get settingsClearDataDeletes;

  /// No description provided for @settingsClearDataKeeps.
  ///
  /// In en, this message translates to:
  /// **'Kept: your language choice. Android permissions are not changed. Export a backup first if you may need this data.'**
  String get settingsClearDataKeeps;

  /// No description provided for @settingsClearDataKeepsSync.
  ///
  /// In en, this message translates to:
  /// **'Your cloud account and data already synced are not deleted. Sync turns off on this device.'**
  String get settingsClearDataKeepsSync;

  /// No description provided for @settingsClearDataDone.
  ///
  /// In en, this message translates to:
  /// **'Local data deleted.'**
  String get settingsClearDataDone;

  /// No description provided for @settingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// No description provided for @settingsClear.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get settingsClear;

  /// No description provided for @settingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSave;

  /// No description provided for @secondsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String secondsCount(int count);

  /// No description provided for @settingsSyncSection.
  ///
  /// In en, this message translates to:
  /// **'Account & sync'**
  String get settingsSyncSection;

  /// No description provided for @settingsSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get settingsSyncTitle;

  /// No description provided for @settingsSyncBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to copy your daily usage totals to your own account, so another device can see them. Off until you turn it on.'**
  String get settingsSyncBody;

  /// No description provided for @settingsSyncEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsSyncEmail;

  /// No description provided for @settingsSyncPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsSyncPassword;

  /// No description provided for @settingsSyncPasswordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Use 15–128 characters. A few unrelated words make a strong, memorable passphrase. Common passwords are not accepted.'**
  String get settingsSyncPasswordRequirements;

  /// No description provided for @settingsSyncShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get settingsSyncShowPassword;

  /// No description provided for @settingsSyncHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get settingsSyncHidePassword;

  /// No description provided for @settingsSyncSignInHeading.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get settingsSyncSignInHeading;

  /// No description provided for @settingsSyncCreateHeading.
  ///
  /// In en, this message translates to:
  /// **'Create a sync account'**
  String get settingsSyncCreateHeading;

  /// No description provided for @settingsSyncSwitchToCreate.
  ///
  /// In en, this message translates to:
  /// **'New to sync? Create an account'**
  String get settingsSyncSwitchToCreate;

  /// No description provided for @settingsSyncSwitchToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get settingsSyncSwitchToSignIn;

  /// No description provided for @settingsSyncSignInInstead.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get settingsSyncSignInInstead;

  /// No description provided for @settingsSyncSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get settingsSyncSigningIn;

  /// No description provided for @settingsSyncCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account…'**
  String get settingsSyncCreatingAccount;

  /// No description provided for @settingsSyncAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get settingsSyncAccountCreated;

  /// No description provided for @settingsSyncSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String settingsSyncSignedInAs(String email);

  /// No description provided for @settingsSyncCreatedNextStep.
  ///
  /// In en, this message translates to:
  /// **'Sync is still off. Turn it on when you want this device\'s daily totals copied to your account.'**
  String get settingsSyncCreatedNextStep;

  /// No description provided for @settingsSyncTurnOnSync.
  ///
  /// In en, this message translates to:
  /// **'Turn on sync'**
  String get settingsSyncTurnOnSync;

  /// No description provided for @settingsSyncAccountCreatedSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Your account was created, but signing in automatically did not work. Enter your password and tap Sign in to continue.'**
  String get settingsSyncAccountCreatedSignInRequired;

  /// No description provided for @settingsSyncErrorRegistration.
  ///
  /// In en, this message translates to:
  /// **'Account not created. Check your email and password and try again.'**
  String get settingsSyncErrorRegistration;

  /// No description provided for @settingsSyncErrorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get settingsSyncErrorEmailRequired;

  /// No description provided for @settingsSyncErrorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address, like name@example.com.'**
  String get settingsSyncErrorEmailInvalid;

  /// No description provided for @settingsSyncErrorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get settingsSyncErrorPasswordRequired;

  /// No description provided for @settingsSyncErrorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 15 characters ({count} so far).'**
  String settingsSyncErrorPasswordTooShort(int count);

  /// No description provided for @settingsSyncErrorPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most 128 characters.'**
  String get settingsSyncErrorPasswordTooLong;

  /// No description provided for @settingsSyncErrorPasswordRejected.
  ///
  /// In en, this message translates to:
  /// **'This password is too common or matches your email. Choose a different one.'**
  String get settingsSyncErrorPasswordRejected;

  /// No description provided for @settingsSyncErrorThrottled.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts from this network. Wait a while, then try again.'**
  String get settingsSyncErrorThrottled;

  /// No description provided for @settingsSyncSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingsSyncSignIn;

  /// No description provided for @settingsSyncCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get settingsSyncCreateAccount;

  /// No description provided for @settingsSyncSignOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsSyncSignOut;

  /// No description provided for @settingsSyncEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync this device'**
  String get settingsSyncEnabledLabel;

  /// No description provided for @settingsSyncEnabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turning this off stops sending new data. Nothing already synced is deleted.'**
  String get settingsSyncEnabledSubtitle;

  /// No description provided for @settingsSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get settingsSyncNow;

  /// No description provided for @settingsSyncNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get settingsSyncNeverSynced;

  /// No description provided for @settingsSyncStateSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get settingsSyncStateSyncing;

  /// No description provided for @settingsSyncStateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sync complete'**
  String get settingsSyncStateSuccess;

  /// No description provided for @settingsSyncStateError.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get settingsSyncStateError;

  /// No description provided for @settingsSyncErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the sync service. Check your connection and try again.'**
  String get settingsSyncErrorOffline;

  /// No description provided for @settingsSyncErrorCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email and password did not match an account.'**
  String get settingsSyncErrorCredentials;

  /// No description provided for @settingsSyncErrorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for that email.'**
  String get settingsSyncErrorEmailTaken;

  /// No description provided for @settingsSyncErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a longer, less common password.'**
  String get settingsSyncErrorWeakPassword;

  /// No description provided for @settingsSyncErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again.'**
  String get settingsSyncErrorSessionExpired;

  /// No description provided for @settingsSyncErrorRefused.
  ///
  /// In en, this message translates to:
  /// **'The sync service refused the request.'**
  String get settingsSyncErrorRefused;

  /// No description provided for @settingsSyncErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get settingsSyncErrorUnknown;

  /// No description provided for @settingsSyncDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsSyncDeleteAccount;

  /// No description provided for @settingsSyncDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your FocusTrace account?'**
  String get settingsSyncDeleteTitle;

  /// No description provided for @settingsSyncDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your FocusTrace cloud account and all usage data synced to the server. It cannot be undone.\n\nUsage history on this device stays, and sync will be turned off.'**
  String get settingsSyncDeleteBody;

  /// No description provided for @settingsSyncDeletePassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get settingsSyncDeletePassword;

  /// No description provided for @settingsSyncDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get settingsSyncDeleteConfirm;

  /// No description provided for @settingsSyncDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your FocusTrace account was deleted. Usage history on this device was kept.'**
  String get settingsSyncDeleted;

  /// No description provided for @settingsSyncRepeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get settingsSyncRepeatPassword;

  /// No description provided for @settingsSyncShowRepeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Show repeated password'**
  String get settingsSyncShowRepeatPassword;

  /// No description provided for @settingsSyncHideRepeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Hide repeated password'**
  String get settingsSyncHideRepeatPassword;

  /// No description provided for @settingsSyncErrorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get settingsSyncErrorPasswordMismatch;

  /// No description provided for @settingsSyncDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get settingsSyncDangerZone;

  /// No description provided for @settingsSyncDangerZoneBody.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account permanently removes it and all usage data synced to the server. Usage history on this device stays.'**
  String get settingsSyncDangerZoneBody;

  /// No description provided for @settingsSyncDeleteAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I understand this permanently deletes my cloud account.'**
  String get settingsSyncDeleteAcknowledge;

  /// No description provided for @settingsSyncDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get settingsSyncDeleting;

  /// No description provided for @settingsSyncErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is not correct. Your account was not deleted.'**
  String get settingsSyncErrorWrongPassword;

  /// No description provided for @settingsPrivacyBodySync.
  ///
  /// In en, this message translates to:
  /// **'Your usage history and settings stay on this device unless you export a backup or turn on cloud sync.'**
  String get settingsPrivacyBodySync;

  /// No description provided for @usageCalendarTotalThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Total this month'**
  String get usageCalendarTotalThisMonth;

  /// No description provided for @usageCalendarAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'Average per day'**
  String get usageCalendarAveragePerDay;

  /// No description provided for @usageCalendarAppOpens.
  ///
  /// In en, this message translates to:
  /// **'App opens'**
  String get usageCalendarAppOpens;

  /// No description provided for @usageCalendarLongestSession.
  ///
  /// In en, this message translates to:
  /// **'Longest session'**
  String get usageCalendarLongestSession;

  /// No description provided for @usageCalendarVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs. last month'**
  String get usageCalendarVsLastMonth;

  /// No description provided for @usageCalendarPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get usageCalendarPreviousMonth;

  /// No description provided for @usageCalendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get usageCalendarNextMonth;

  /// No description provided for @usageCalendarTotalTime.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get usageCalendarTotalTime;

  /// No description provided for @usageCalendarAverageSession.
  ///
  /// In en, this message translates to:
  /// **'Average session'**
  String get usageCalendarAverageSession;

  /// No description provided for @usageCalendarVsDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'vs. your daily average'**
  String get usageCalendarVsDailyAverage;

  /// No description provided for @usageCalendarTimeline.
  ///
  /// In en, this message translates to:
  /// **'Usage timeline'**
  String get usageCalendarTimeline;

  /// No description provided for @usageCalendarNoTimeline.
  ///
  /// In en, this message translates to:
  /// **'No session details for this day'**
  String get usageCalendarNoTimeline;

  /// No description provided for @usageApproximateNote.
  ///
  /// In en, this message translates to:
  /// **'≈ Approximate: from Android\'s own usage summary, before FocusTrace was recording'**
  String get usageApproximateNote;

  /// No description provided for @usageApproximateTag.
  ///
  /// In en, this message translates to:
  /// **'≈ Approximate'**
  String get usageApproximateTag;

  /// No description provided for @onboardingHistoryChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for earlier usage…'**
  String get onboardingHistoryChecking;

  /// No description provided for @onboardingHistoryNone.
  ///
  /// In en, this message translates to:
  /// **'Android has no earlier usage saved on this phone'**
  String get onboardingHistoryNone;

  /// No description provided for @onboardingHistoryFound.
  ///
  /// In en, this message translates to:
  /// **'Found your earlier usage back to {date}'**
  String onboardingHistoryFound(String date);

  /// No description provided for @restrictionsTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{duration} left'**
  String restrictionsTimeLeft(String duration);

  /// No description provided for @restrictionsLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get restrictionsLimitReached;

  /// No description provided for @rxWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rxWeek;

  /// No description provided for @rxTopApps.
  ///
  /// In en, this message translates to:
  /// **'Your most-used apps'**
  String get rxTopApps;

  /// No description provided for @rxAverage.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Daily average · 1 recorded day} other{Daily average · {days} recorded days}}'**
  String rxAverage(int days);

  /// No description provided for @rxBusiest.
  ///
  /// In en, this message translates to:
  /// **'Your busiest hours'**
  String get rxBusiest;

  /// No description provided for @rxPeak.
  ///
  /// In en, this message translates to:
  /// **'Most recorded usage is from {start} to {end}.'**
  String rxPeak(String start, String end);

  /// No description provided for @rxNoInsights.
  ///
  /// In en, this message translates to:
  /// **'Not enough recorded usage to suggest a time yet.'**
  String get rxNoInsights;

  /// No description provided for @rxPlanBlock.
  ///
  /// In en, this message translates to:
  /// **'Plan a schedule'**
  String get rxPlanBlock;

  /// No description provided for @rxYourRules.
  ///
  /// In en, this message translates to:
  /// **'Your restrictions'**
  String get rxYourRules;

  /// No description provided for @rxLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get rxLimit;

  /// No description provided for @rxEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get rxEdit;

  /// No description provided for @rxRestrict.
  ///
  /// In en, this message translates to:
  /// **'Restrict {app}'**
  String rxRestrict(String app);

  /// No description provided for @rxAverageApp.
  ///
  /// In en, this message translates to:
  /// **'Average {duration} / day'**
  String rxAverageApp(String duration);

  /// No description provided for @rxType.
  ///
  /// In en, this message translates to:
  /// **'Restriction type'**
  String get rxType;

  /// No description provided for @rxDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit'**
  String get rxDailyLimit;

  /// No description provided for @rxBlockNow.
  ///
  /// In en, this message translates to:
  /// **'Block now'**
  String get rxBlockNow;

  /// No description provided for @rxDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Unblocking difficulty'**
  String get rxDifficulty;

  /// No description provided for @rxEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get rxEasy;

  /// No description provided for @rxModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get rxModerate;

  /// No description provided for @rxHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get rxHard;

  /// No description provided for @rxEasyHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm to unblock'**
  String get rxEasyHint;

  /// No description provided for @rxModerateHint.
  ///
  /// In en, this message translates to:
  /// **'Wait 5 minutes to unblock'**
  String get rxModerateHint;

  /// No description provided for @rxHardHint.
  ///
  /// In en, this message translates to:
  /// **'No early unblock in FocusTrace'**
  String get rxHardHint;

  /// No description provided for @rxProtectionNote.
  ///
  /// In en, this message translates to:
  /// **'This also applies to changing or removing an active rule.'**
  String get rxProtectionNote;

  /// No description provided for @rxSetLimit.
  ///
  /// In en, this message translates to:
  /// **'Set daily limit'**
  String get rxSetLimit;

  /// No description provided for @rxSetSchedule.
  ///
  /// In en, this message translates to:
  /// **'Set schedule'**
  String get rxSetSchedule;

  /// No description provided for @rxStartBlock.
  ///
  /// In en, this message translates to:
  /// **'Start block'**
  String get rxStartBlock;

  /// No description provided for @rxBelowAverage.
  ///
  /// In en, this message translates to:
  /// **'{duration} below your daily average'**
  String rxBelowAverage(String duration);

  /// No description provided for @rxRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get rxRepeat;

  /// No description provided for @rxNextDay.
  ///
  /// In en, this message translates to:
  /// **'Ends the next day'**
  String get rxNextDay;

  /// No description provided for @rxEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String rxEndsAt(String time);

  /// No description provided for @rxHardConfirm.
  ///
  /// In en, this message translates to:
  /// **'While this rule is blocking an app, you cannot unblock it, edit it, or remove it early in FocusTrace.'**
  String get rxHardConfirm;

  /// No description provided for @rxConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get rxConfirm;

  /// No description provided for @rxChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change restriction?'**
  String get rxChangeTitle;

  /// No description provided for @rxChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Easy rules can be changed now. Moderate rules start a five-minute wait. Hard rules stay locked until the current block ends.'**
  String get rxChangeBody;

  /// No description provided for @rxCooldown.
  ///
  /// In en, this message translates to:
  /// **'Five-minute cooldown requested. Try again after it ends; the app stays blocked until you confirm again.'**
  String get rxCooldown;

  /// No description provided for @rxHardLocked.
  ///
  /// In en, this message translates to:
  /// **'This rule is locked until the current block ends.'**
  String get rxHardLocked;

  /// No description provided for @rxUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify this restriction. Check usage access and try again.'**
  String get rxUnavailable;

  /// No description provided for @rxMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration in minutes'**
  String get rxMinutes;

  /// No description provided for @rxRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get rxRetry;

  /// No description provided for @rxScheduleInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose different start and end times and at least one day.'**
  String get rxScheduleInvalid;

  /// No description provided for @rxNoUsage.
  ///
  /// In en, this message translates to:
  /// **'No recorded usage for this period. You can still choose any app to restrict.'**
  String get rxNoUsage;

  /// No description provided for @rxNextBlock.
  ///
  /// In en, this message translates to:
  /// **'Next: {time}'**
  String rxNextBlock(String time);

  /// No description provided for @rxPerDay.
  ///
  /// In en, this message translates to:
  /// **'{duration} / day'**
  String rxPerDay(String duration);

  /// No description provided for @rxUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String rxUntil(String time);

  /// No description provided for @rxLeftToday.
  ///
  /// In en, this message translates to:
  /// **'{duration} left today'**
  String rxLeftToday(String duration);

  /// No description provided for @rxStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {time}'**
  String rxStarts(String time);

  /// No description provided for @rxStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get rxStartLabel;

  /// No description provided for @rxEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get rxEndLabel;

  /// No description provided for @rxHoursField.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get rxHoursField;

  /// No description provided for @rxMinutesField.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get rxMinutesField;

  /// No description provided for @rxAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get rxAdd;

  /// No description provided for @rxNoRulesYet.
  ///
  /// In en, this message translates to:
  /// **'No restrictions yet. Choose an app below, or tap Add.'**
  String get rxNoRulesYet;

  /// No description provided for @rxChooseApps.
  ///
  /// In en, this message translates to:
  /// **'Choose apps to limit'**
  String get rxChooseApps;

  /// No description provided for @rxSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all apps'**
  String get rxSearchAll;

  /// No description provided for @rxTodayUsage.
  ///
  /// In en, this message translates to:
  /// **'Today\'s usage so far'**
  String get rxTodayUsage;

  /// No description provided for @rxCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get rxCreate;

  /// No description provided for @rxSharedLimit.
  ///
  /// In en, this message translates to:
  /// **'Shared daily limit · {duration}'**
  String rxSharedLimit(String duration);

  /// No description provided for @rxMoreApps.
  ///
  /// In en, this message translates to:
  /// **'{names} + {count, plural, one{1 app} other{{count} apps}}'**
  String rxMoreApps(String names, int count);

  /// No description provided for @rxPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get rxPaused;

  /// No description provided for @rxUsed.
  ///
  /// In en, this message translates to:
  /// **'{duration} used'**
  String rxUsed(String duration);

  /// No description provided for @rxLeft.
  ///
  /// In en, this message translates to:
  /// **'{duration} left'**
  String rxLeft(String duration);

  /// No description provided for @rxEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get rxEveryDay;

  /// No description provided for @rxUnblockAfterWait.
  ///
  /// In en, this message translates to:
  /// **'Unblock after 5-minute wait'**
  String get rxUnblockAfterWait;

  /// No description provided for @rxLockedUntil.
  ///
  /// In en, this message translates to:
  /// **'Locked until {time}'**
  String rxLockedUntil(String time);

  /// No description provided for @rxEditDuration.
  ///
  /// In en, this message translates to:
  /// **'Edit duration'**
  String get rxEditDuration;

  /// No description provided for @rxSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get rxSaveChanges;

  /// No description provided for @rxEasyExplain.
  ///
  /// In en, this message translates to:
  /// **'You can unblock early after confirming. Editing or removing this rule while it blocks also asks for confirmation.'**
  String get rxEasyExplain;

  /// No description provided for @rxModerateExplain.
  ///
  /// In en, this message translates to:
  /// **'Unblocking early, or editing or removing this rule while it blocks, starts a five-minute wait. The app stays blocked meanwhile. When the wait ends, repeat the action and confirm again. Nothing unblocks on its own.'**
  String get rxModerateExplain;

  /// No description provided for @rxHardExplain.
  ///
  /// In en, this message translates to:
  /// **'While this rule is blocking, FocusTrace will not unblock it early, and you cannot edit or remove it until the block ends. Outside blocking times you can change it as usual.'**
  String get rxHardExplain;

  /// No description provided for @rxModerateUnblockBody.
  ///
  /// In en, this message translates to:
  /// **'This starts a five-minute wait. The app stays blocked until it ends. Then choose Unblock again and confirm.'**
  String get rxModerateUnblockBody;

  /// No description provided for @routineLastAppPrompt.
  ///
  /// In en, this message translates to:
  /// **'This routine has no apps left. Delete the routine?'**
  String get routineLastAppPrompt;

  /// No description provided for @routineKeepRoutine.
  ///
  /// In en, this message translates to:
  /// **'Keep routine'**
  String get routineKeepRoutine;

  /// No description provided for @routineNamePrompt.
  ///
  /// In en, this message translates to:
  /// **'Add routine name'**
  String get routineNamePrompt;

  /// No description provided for @routineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No apps in this routine yet. Add apps to use its limits again.'**
  String get routineEmpty;

  /// No description provided for @routineNoAppsShort.
  ///
  /// In en, this message translates to:
  /// **'No apps yet'**
  String get routineNoAppsShort;

  /// No description provided for @routinePickerAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get routinePickerAll;

  /// No description provided for @routinePickerSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select all in {category}'**
  String routinePickerSelectCategory(String category);

  /// No description provided for @routineAddApps.
  ///
  /// In en, this message translates to:
  /// **'Add apps'**
  String get routineAddApps;

  /// No description provided for @routineAddSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Add 1 app} other{Add {count} apps}}'**
  String routineAddSelected(int count);

  /// No description provided for @routineAppLimit.
  ///
  /// In en, this message translates to:
  /// **'App limit {duration}'**
  String routineAppLimit(String duration);

  /// No description provided for @routineNoAppLimit.
  ///
  /// In en, this message translates to:
  /// **'No app limit'**
  String get routineNoAppLimit;

  /// No description provided for @routineAppLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily limit for {app}'**
  String routineAppLimitTitle(String app);

  /// No description provided for @routineAppLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Caps this app alone. Its time still counts toward the shared allowance.'**
  String get routineAppLimitHint;

  /// No description provided for @routineReasonShared.
  ///
  /// In en, this message translates to:
  /// **'{routine}: shared allowance reached'**
  String routineReasonShared(String routine);

  /// No description provided for @routineReasonApp.
  ///
  /// In en, this message translates to:
  /// **'{routine}: app limit reached'**
  String routineReasonApp(String routine);

  /// No description provided for @reasonDailyAppLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily app limit reached'**
  String get reasonDailyAppLimit;

  /// No description provided for @reasonScheduleUntil.
  ///
  /// In en, this message translates to:
  /// **'Blocked by schedule until {time}'**
  String reasonScheduleUntil(String time);

  /// No description provided for @reasonTemporaryUntil.
  ///
  /// In en, this message translates to:
  /// **'Temporary block until {time}'**
  String reasonTemporaryUntil(String time);

  /// No description provided for @routineOpenDetails.
  ///
  /// In en, this message translates to:
  /// **'Open details for {app}'**
  String routineOpenDetails(String app);

  /// No description provided for @usageTimelineHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag for exact times · hold to restrict a time frame'**
  String get usageTimelineHint;

  /// No description provided for @rxRangeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Restrict this time frame?'**
  String get rxRangeQuestion;

  /// No description provided for @rxRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Drag or tap the ring to move the end'**
  String get rxRangeHint;

  /// No description provided for @rxRangeAction.
  ///
  /// In en, this message translates to:
  /// **'Restrict'**
  String get rxRangeAction;

  /// No description provided for @rxScheduleDialHint.
  ///
  /// In en, this message translates to:
  /// **'Drag either red end, or tap where it should go'**
  String get rxScheduleDialHint;

  /// No description provided for @healthConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get healthConnectTitle;

  /// No description provided for @healthConnectSettingsOff.
  ///
  /// In en, this message translates to:
  /// **'Off · import workouts from apps like Hevy'**
  String get healthConnectSettingsOff;

  /// No description provided for @healthConnectSettingsOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{On · no workouts imported yet} =1{On · 1 workout imported} other{On · {count} workouts imported}}'**
  String healthConnectSettingsOn(int count);

  /// No description provided for @healthConnectIntro.
  ///
  /// In en, this message translates to:
  /// **'Import your workouts from apps like Hevy through Android\'s Health Connect. It\'s optional and off by default. Tracking, limits and blocking never depend on it.'**
  String get healthConnectIntro;

  /// No description provided for @healthConnectDataTitle.
  ///
  /// In en, this message translates to:
  /// **'What FocusTrace reads'**
  String get healthConnectDataTitle;

  /// No description provided for @healthConnectDataBody.
  ///
  /// In en, this message translates to:
  /// **'Only exercise sessions: the kind of workout, its name, when it started and ended, and which app recorded it. Nothing else, such as heart rate, routes or sets, is read, and FocusTrace writes nothing to Health Connect. Imported workouts stay on this device: sync doesn\'t upload them and backups don\'t include them.'**
  String get healthConnectDataBody;

  /// No description provided for @healthConnectImportSwitch.
  ///
  /// In en, this message translates to:
  /// **'Import workouts'**
  String get healthConnectImportSwitch;

  /// No description provided for @healthConnectAutoImport.
  ///
  /// In en, this message translates to:
  /// **'Import automatically'**
  String get healthConnectAutoImport;

  /// No description provided for @healthConnectAutoImportBody.
  ///
  /// In en, this message translates to:
  /// **'Checks for new workouts every few hours. Apps sync to Health Connect on their own schedule, so a workout can take a while to show up.'**
  String get healthConnectAutoImportBody;

  /// No description provided for @healthConnectAutoImportUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Automatic import needs a newer version of Health Connect. Import now still works.'**
  String get healthConnectAutoImportUnsupported;

  /// No description provided for @healthConnectAutoImportBlocked.
  ///
  /// In en, this message translates to:
  /// **'Health Connect doesn\'t allow FocusTrace to read in the background, so automatic import can\'t run. Allow it in Health Connect, or use Import now.'**
  String get healthConnectAutoImportBlocked;

  /// No description provided for @healthConnectImportNow.
  ///
  /// In en, this message translates to:
  /// **'Import now'**
  String get healthConnectImportNow;

  /// No description provided for @healthConnectLastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Last successful import: {time}'**
  String healthConnectLastSuccess(String time);

  /// No description provided for @healthConnectNeverImported.
  ///
  /// In en, this message translates to:
  /// **'Nothing imported yet'**
  String get healthConnectNeverImported;

  /// No description provided for @healthConnectOutcomeImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last check: 1 workout added or updated} other{Last check: {count} workouts added or updated}}'**
  String healthConnectOutcomeImported(int count);

  /// No description provided for @healthConnectOutcomeNoNew.
  ///
  /// In en, this message translates to:
  /// **'Last check: no new workouts'**
  String get healthConnectOutcomeNoNew;

  /// No description provided for @healthConnectOutcomeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Last check failed: Health Connect isn\'t available'**
  String get healthConnectOutcomeUnavailable;

  /// No description provided for @healthConnectOutcomePermission.
  ///
  /// In en, this message translates to:
  /// **'Last check failed: access to exercise data is off in Health Connect'**
  String get healthConnectOutcomePermission;

  /// No description provided for @healthConnectOutcomeBackground.
  ///
  /// In en, this message translates to:
  /// **'Last automatic check couldn\'t run in the background'**
  String get healthConnectOutcomeBackground;

  /// No description provided for @healthConnectOutcomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Last check didn\'t finish. It will be tried again.'**
  String get healthConnectOutcomeFailed;

  /// No description provided for @healthConnectUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Health Connect isn\'t available on this device. It needs Android 9 or newer.'**
  String get healthConnectUnavailable;

  /// No description provided for @healthConnectUpdateRequired.
  ///
  /// In en, this message translates to:
  /// **'Install or update Health Connect from Google Play to use this.'**
  String get healthConnectUpdateRequired;

  /// No description provided for @healthConnectGetApp.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play'**
  String get healthConnectGetApp;

  /// No description provided for @healthConnectRevoked.
  ///
  /// In en, this message translates to:
  /// **'FocusTrace no longer has access to your exercise data. Grant it again to keep importing.'**
  String get healthConnectRevoked;

  /// No description provided for @healthConnectGrantAgain.
  ///
  /// In en, this message translates to:
  /// **'Grant access'**
  String get healthConnectGrantAgain;

  /// No description provided for @healthConnectManage.
  ///
  /// In en, this message translates to:
  /// **'Manage access in Health Connect'**
  String get healthConnectManage;

  /// No description provided for @healthConnectOffNote.
  ///
  /// In en, this message translates to:
  /// **'Turning this off stops every read and scheduled import. It doesn\'t remove FocusTrace\'s permission or change anything in Health Connect; manage that there. Workouts already imported stay on this device until you delete them.'**
  String get healthConnectOffNote;

  /// No description provided for @healthConnectDeleteImported.
  ///
  /// In en, this message translates to:
  /// **'Delete imported workouts'**
  String get healthConnectDeleteImported;

  /// No description provided for @healthConnectDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete imported workouts?'**
  String get healthConnectDeleteTitle;

  /// No description provided for @healthConnectDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the workouts FocusTrace copied to this device. Nothing in Health Connect or the apps that recorded them changes.'**
  String get healthConnectDeleteBody;

  /// No description provided for @healthConnectDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get healthConnectDelete;

  /// No description provided for @healthConnectWorkoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Imported workouts'**
  String get healthConnectWorkoutsTitle;

  /// No description provided for @healthConnectNoWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. The first import covers the last 30 days; older workouts aren\'t imported.'**
  String get healthConnectNoWorkouts;

  /// No description provided for @healthConnectWorkoutSource.
  ///
  /// In en, this message translates to:
  /// **'{duration} · from {app}'**
  String healthConnectWorkoutSource(String duration, String app);

  /// No description provided for @workoutStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength training'**
  String get workoutStrength;

  /// No description provided for @workoutRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get workoutRunning;

  /// No description provided for @workoutWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get workoutWalking;

  /// No description provided for @workoutCycling.
  ///
  /// In en, this message translates to:
  /// **'Cycling'**
  String get workoutCycling;

  /// No description provided for @workoutSwimming.
  ///
  /// In en, this message translates to:
  /// **'Swimming'**
  String get workoutSwimming;

  /// No description provided for @workoutYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get workoutYoga;

  /// No description provided for @workoutOther.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workoutOther;

  /// No description provided for @settingsClearDataHealth.
  ///
  /// In en, this message translates to:
  /// **'Health Connect import turns off and imported workouts are deleted. Nothing in Health Connect changes.'**
  String get settingsClearDataHealth;

  /// No description provided for @preferredUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferred usage time'**
  String get preferredUsageTitle;

  /// No description provided for @preferredUsageBody.
  ///
  /// In en, this message translates to:
  /// **'Choose how long you want to spend each day on a category or an app. Nothing gets blocked: a red outline appears around the screen when you get close to that time and when you reach it.'**
  String get preferredUsageBody;

  /// No description provided for @preferredUsageAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get preferredUsageAddCategory;

  /// No description provided for @preferredUsageAddApp.
  ///
  /// In en, this message translates to:
  /// **'Add app'**
  String get preferredUsageAddApp;

  /// No description provided for @preferredUsagePerDay.
  ///
  /// In en, this message translates to:
  /// **'{duration} a day'**
  String preferredUsagePerDay(String duration);

  /// No description provided for @preferredUsageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get preferredUsageRemove;

  /// No description provided for @usageByCategory.
  ///
  /// In en, this message translates to:
  /// **'Usage by category'**
  String get usageByCategory;

  /// No description provided for @usageCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get usageCategoryOther;

  /// No description provided for @usageListShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get usageListShowMore;

  /// No description provided for @onboardingPrivacyPill.
  ///
  /// In en, this message translates to:
  /// **'Your data never leaves your phone.'**
  String get onboardingPrivacyPill;

  /// No description provided for @onboardingThemePicker.
  ///
  /// In en, this message translates to:
  /// **'Choose your look'**
  String get onboardingThemePicker;

  /// No description provided for @onboardingTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'See where your time goes.'**
  String get onboardingTimeTitle;

  /// No description provided for @onboardingTimeBody.
  ///
  /// In en, this message translates to:
  /// **'Get a clear picture of how you use your phone.'**
  String get onboardingTimeBody;

  /// No description provided for @onboardingExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get onboardingExample;

  /// No description provided for @onboardingToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get onboardingToday;

  /// No description provided for @onboardingScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Screen time'**
  String get onboardingScreenTime;

  /// No description provided for @onboardingControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay in control.'**
  String get onboardingControlTitle;

  /// No description provided for @onboardingControlBody.
  ///
  /// In en, this message translates to:
  /// **'Set a preferred time for distracting apps.'**
  String get onboardingControlBody;

  /// No description provided for @onboardingPreferredTime.
  ///
  /// In en, this message translates to:
  /// **'Preferred time'**
  String get onboardingPreferredTime;

  /// No description provided for @onboardingNudgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Gentle nudges'**
  String get onboardingNudgesTitle;

  /// No description provided for @onboardingNudgesBody.
  ///
  /// In en, this message translates to:
  /// **'A soft reminder when you\'re near your preferred time, a stronger one when you go over. Nothing gets blocked unless you choose.'**
  String get onboardingNudgesBody;

  /// No description provided for @onboardingNudgeLeft.
  ///
  /// In en, this message translates to:
  /// **'{duration} left'**
  String onboardingNudgeLeft(String duration);

  /// No description provided for @onboardingNudgeOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {duration}'**
  String onboardingNudgeOver(String duration);

  /// No description provided for @onboardingPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'A few permissions'**
  String get onboardingPermissionsTitle;

  /// No description provided for @onboardingUsageAccessBody.
  ///
  /// In en, this message translates to:
  /// **'See which apps you use and for how long.'**
  String get onboardingUsageAccessBody;

  /// No description provided for @onboardingOverlayBody.
  ///
  /// In en, this message translates to:
  /// **'Show a pause screen over apps you limit.'**
  String get onboardingOverlayBody;

  /// No description provided for @onboardingNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Send gentle reminders.'**
  String get onboardingNotificationsBody;

  /// No description provided for @onboardingRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get onboardingRequired;

  /// No description provided for @onboardingForBlocking.
  ///
  /// In en, this message translates to:
  /// **'For blocking'**
  String get onboardingForBlocking;

  /// No description provided for @onboardingForNudges.
  ///
  /// In en, this message translates to:
  /// **'For nudges'**
  String get onboardingForNudges;

  /// No description provided for @onboardingStaysOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on your phone. No account, nothing uploaded.'**
  String get onboardingStaysOnPhone;

  /// No description provided for @onboardingSetUpPermissions.
  ///
  /// In en, this message translates to:
  /// **'Set up permissions'**
  String get onboardingSetUpPermissions;

  /// No description provided for @onboardingPickAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your apps'**
  String get onboardingPickAppsTitle;

  /// No description provided for @onboardingPickAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Choose apps to be more mindful of.'**
  String get onboardingPickAppsBody;

  /// No description provided for @onboardingMostUsedToday.
  ///
  /// In en, this message translates to:
  /// **'Most used today'**
  String get onboardingMostUsedToday;

  /// No description provided for @onboardingSetPreferredTime.
  ///
  /// In en, this message translates to:
  /// **'Set preferred time'**
  String get onboardingSetPreferredTime;

  /// No description provided for @onboardingSeeAllApps.
  ///
  /// In en, this message translates to:
  /// **'See all apps'**
  String get onboardingSeeAllApps;

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Small steps.\nReal progress.'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a goal to start your journey.'**
  String get onboardingGoalBody;

  /// No description provided for @onboardingGoalLessScrolling.
  ///
  /// In en, this message translates to:
  /// **'Less scrolling'**
  String get onboardingGoalLessScrolling;

  /// No description provided for @onboardingGoalMoreFocus.
  ///
  /// In en, this message translates to:
  /// **'More focus'**
  String get onboardingGoalMoreFocus;

  /// No description provided for @onboardingGoalBalance.
  ///
  /// In en, this message translates to:
  /// **'Better balance'**
  String get onboardingGoalBalance;

  /// No description provided for @onboardingSuggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you'**
  String get onboardingSuggestedTitle;

  /// No description provided for @onboardingSuggestedBody.
  ///
  /// In en, this message translates to:
  /// **'Nudges on · {duration} a day for {first} and {second}'**
  String onboardingSuggestedBody(String duration, String first, String second);

  /// No description provided for @onboardingPauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause apps when I go over'**
  String get onboardingPauseTitle;

  /// No description provided for @onboardingPauseBody.
  ///
  /// In en, this message translates to:
  /// **'Shows a pause screen once a picked app passes its time.'**
  String get onboardingPauseBody;

  /// No description provided for @onboardingLetsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get onboardingLetsGo;

  /// No description provided for @stpTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen time patterns'**
  String get stpTitle;

  /// No description provided for @stpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your digital habits at a glance.'**
  String get stpSubtitle;

  /// No description provided for @stpThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get stpThisMonth;

  /// No description provided for @stpPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get stpPreviousPeriod;

  /// No description provided for @stpNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get stpNextPeriod;

  /// No description provided for @stpEmpty.
  ///
  /// In en, this message translates to:
  /// **'No usage recorded for this period.'**
  String get stpEmpty;

  /// No description provided for @stpTotalsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only totals were recorded for this period, so there is no timeline.'**
  String get stpTotalsOnly;

  /// No description provided for @stpTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a block for details.'**
  String get stpTapHint;

  /// No description provided for @stpTimelineToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s timeline'**
  String get stpTimelineToday;

  /// No description provided for @stpTimelineDay.
  ///
  /// In en, this message translates to:
  /// **'Daily timeline'**
  String get stpTimelineDay;

  /// No description provided for @stpTimelineWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly timeline'**
  String get stpTimelineWeek;

  /// No description provided for @stpTimelineMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly timeline'**
  String get stpTimelineMonth;

  /// No description provided for @stpLongestSession.
  ///
  /// In en, this message translates to:
  /// **'Longest session'**
  String get stpLongestSession;

  /// No description provided for @stpPeakEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Peak entertainment time'**
  String get stpPeakEntertainment;

  /// No description provided for @stpNotEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get stpNotEnoughData;

  /// No description provided for @stpPeakTotal.
  ///
  /// In en, this message translates to:
  /// **'{duration} of entertainment'**
  String stpPeakTotal(String duration);

  /// No description provided for @stpActiveOf.
  ///
  /// In en, this message translates to:
  /// **'Active {active} of {elapsed}'**
  String stpActiveOf(String active, String elapsed);

  /// No description provided for @stpZoomActive.
  ///
  /// In en, this message translates to:
  /// **'Active hours'**
  String get stpZoomActive;

  /// No description provided for @stpZoomFullDay.
  ///
  /// In en, this message translates to:
  /// **'Full day'**
  String get stpZoomFullDay;

  /// No description provided for @stpNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records'**
  String get stpNoRecords;

  /// No description provided for @stpUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get stpUpcoming;

  /// No description provided for @stpSelectDay.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see its timeline.'**
  String get stpSelectDay;

  /// No description provided for @stpApps.
  ///
  /// In en, this message translates to:
  /// **'Apps in this block'**
  String get stpApps;

  /// No description provided for @stpTotalsOnlyShort.
  ///
  /// In en, this message translates to:
  /// **'Totals only'**
  String get stpTotalsOnlyShort;

  /// No description provided for @breakTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a breather'**
  String get breakTitle;

  /// No description provided for @breakContinuousUse.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been on your phone for {duration} without a pause.'**
  String breakContinuousUse(String duration);

  /// No description provided for @breakMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String breakMinutes(int minutes);

  /// No description provided for @breakHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String breakHoursMinutes(int hours, int minutes);

  /// No description provided for @breakLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Break length'**
  String get breakLengthLabel;

  /// No description provided for @breakStart.
  ///
  /// In en, this message translates to:
  /// **'Start my break'**
  String get breakStart;

  /// No description provided for @breakLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get breakLater;

  /// No description provided for @breakRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your breather'**
  String get breakRunningTitle;

  /// No description provided for @breakRunningBody.
  ///
  /// In en, this message translates to:
  /// **'Lock your phone if you like. The timer keeps going.'**
  String get breakRunningBody;

  /// No description provided for @breakTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String breakTimeLeft(String time);

  /// No description provided for @breakEndEarly.
  ///
  /// In en, this message translates to:
  /// **'End break'**
  String get breakEndEarly;

  /// No description provided for @breakDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get breakDoneTitle;

  /// No description provided for @breakDoneAway.
  ///
  /// In en, this message translates to:
  /// **'Your screen was off for {minutes} min of your break.'**
  String breakDoneAway(int minutes);

  /// No description provided for @breakDoneTimer.
  ///
  /// In en, this message translates to:
  /// **'Your {minutes}-minute timer has finished.'**
  String breakDoneTimer(int minutes);

  /// No description provided for @breakDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get breakDone;

  /// No description provided for @breakSkipNote.
  ///
  /// In en, this message translates to:
  /// **'Hold a button for 2 seconds to skip or end a break.'**
  String get breakSkipNote;

  /// No description provided for @settingsDigitalWellbeingSection.
  ///
  /// In en, this message translates to:
  /// **'Digital wellbeing'**
  String get settingsDigitalWellbeingSection;

  /// No description provided for @settingsPreferredUsageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Awareness reminders'**
  String get settingsPreferredUsageSubtitle;

  /// No description provided for @settingsBreakSummary.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} · {duration} break'**
  String settingsBreakSummary(String interval, String duration);

  /// No description provided for @settingsBreakDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsBreakDisabled;

  /// No description provided for @settingsBreakHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'A moment for yourself'**
  String get settingsBreakHeroTitle;

  /// No description provided for @settingsBreakPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview break screen'**
  String get settingsBreakPreview;

  /// No description provided for @settingsBreakSection.
  ///
  /// In en, this message translates to:
  /// **'Take a break'**
  String get settingsBreakSection;

  /// No description provided for @settingsBreakEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable break reminders'**
  String get settingsBreakEnable;

  /// No description provided for @settingsBreakEnableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A gentle suggestion after a long stretch in the apps you watch. It comes twice as soon once an app is past its preferred usage.'**
  String get settingsBreakEnableSubtitle;

  /// No description provided for @settingsBreakRemindAfter.
  ///
  /// In en, this message translates to:
  /// **'Remind me after'**
  String get settingsBreakRemindAfter;

  /// No description provided for @settingsBreakDuration.
  ///
  /// In en, this message translates to:
  /// **'Preferred break duration'**
  String get settingsBreakDuration;

  /// No description provided for @settingsBreakNotify.
  ///
  /// In en, this message translates to:
  /// **'Break completion notifications'**
  String get settingsBreakNotify;

  /// No description provided for @settingsBreakNotifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quiet notification when your break timer ends.'**
  String get settingsBreakNotifySubtitle;

  /// No description provided for @settingsBreakNote.
  ///
  /// In en, this message translates to:
  /// **'Breaks are only suggestions. You can always skip a break or end it early, and a break never blocks any app.'**
  String get settingsBreakNote;

  /// No description provided for @settingsBreakNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'Needs usage access and permission to display over other apps.'**
  String get settingsBreakNeedsAccess;

  /// No description provided for @breakHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Press and hold for 2 seconds'**
  String get breakHoldHint;

  /// No description provided for @breakLaterUsed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve put off one break already. Even 2 minutes helps.'**
  String get breakLaterUsed;

  /// No description provided for @settingsBreakOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off breaks?'**
  String get settingsBreakOffTitle;

  /// No description provided for @settingsBreakOffBody.
  ///
  /// In en, this message translates to:
  /// **'Break suggestions stop, and a break that\'s running ends now.'**
  String get settingsBreakOffBody;

  /// No description provided for @settingsBreakOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get settingsBreakOffConfirm;

  /// No description provided for @breakTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get breakTimeRemaining;

  /// No description provided for @breakOfMinutes.
  ///
  /// In en, this message translates to:
  /// **'of {minutes} min'**
  String breakOfMinutes(int minutes);

  /// No description provided for @breakComplete.
  ///
  /// In en, this message translates to:
  /// **'Break complete'**
  String get breakComplete;

  /// No description provided for @settingsBreakApps.
  ///
  /// In en, this message translates to:
  /// **'Apps to watch'**
  String get settingsBreakApps;

  /// No description provided for @settingsBreakAppsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None yet} =1{1 app} other{{count} apps}}'**
  String settingsBreakAppsCount(int count);

  /// No description provided for @settingsBreakAppsNone.
  ///
  /// In en, this message translates to:
  /// **'Pick apps, or set a limit, so breaks know where to watch.'**
  String get settingsBreakAppsNone;

  /// No description provided for @settingsBreakAppsSheet.
  ///
  /// In en, this message translates to:
  /// **'Apps with a limit or preferred usage are always watched. Add any others here.'**
  String get settingsBreakAppsSheet;

  /// No description provided for @usageTrendDayShort.
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get usageTrendDayShort;

  /// No description provided for @usageTrendWeekShort.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get usageTrendWeekShort;

  /// No description provided for @usageTrendMonthShort.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get usageTrendMonthShort;

  /// No description provided for @usageTrendIncreaseAboveCap.
  ///
  /// In en, this message translates to:
  /// **'{period}: usage increased by more than {percentage}%'**
  String usageTrendIncreaseAboveCap(String period, int percentage);

  /// No description provided for @reflectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection'**
  String get reflectionTitle;

  /// No description provided for @reflectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A moment to look back, notice, and be kind to yourself.'**
  String get reflectionSubtitle;

  /// No description provided for @reflectionRecordedUsage.
  ///
  /// In en, this message translates to:
  /// **'Recorded screen time'**
  String get reflectionRecordedUsage;

  /// No description provided for @reflectionQuestion.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling about your screen time this week?'**
  String get reflectionQuestion;

  /// No description provided for @reflectionCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get reflectionCalm;

  /// No description provided for @reflectionBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get reflectionBalanced;

  /// No description provided for @reflectionOverwhelmed.
  ///
  /// In en, this message translates to:
  /// **'Overwhelmed'**
  String get reflectionOverwhelmed;

  /// No description provided for @reflectionSave.
  ///
  /// In en, this message translates to:
  /// **'Save reflection'**
  String get reflectionSave;

  /// No description provided for @reflectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Reflection saved'**
  String get reflectionSaved;

  /// No description provided for @checkInBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'How did today feel?'**
  String get checkInBannerTitle;

  /// No description provided for @checkInBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a moment to reflect'**
  String get checkInBannerSubtitle;

  /// No description provided for @checkInBannerSaved.
  ///
  /// In en, this message translates to:
  /// **'Checked in: {mood}'**
  String checkInBannerSaved(String mood);

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get checkInTitle;

  /// No description provided for @checkInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A little moment to reflect on your digital day.'**
  String get checkInSubtitle;

  /// No description provided for @checkInScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Screen time today'**
  String get checkInScreenTime;

  /// No description provided for @checkInQuestion.
  ///
  /// In en, this message translates to:
  /// **'How did your screen time feel today?'**
  String get checkInQuestion;

  /// No description provided for @checkInNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Anything you\'d like to remember?'**
  String get checkInNoteLabel;

  /// No description provided for @checkInNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Reflection (optional)'**
  String get checkInNoteHint;

  /// No description provided for @checkInNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get checkInNotNow;

  /// No description provided for @checkInWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily check-ins'**
  String get checkInWeekTitle;

  /// No description provided for @checkInReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening check-in'**
  String get checkInReminderTitle;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get remindersOff;

  /// No description provided for @remindersOnCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 on} other{{count} on}}'**
  String remindersOnCount(int count);

  /// No description provided for @remindersIntro.
  ///
  /// In en, this message translates to:
  /// **'Gentle notifications, only the ones you turn on. Never more than 3 a day.'**
  String get remindersIntro;

  /// No description provided for @remindersDailySection.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get remindersDailySection;

  /// No description provided for @remindersMomentSection.
  ///
  /// In en, this message translates to:
  /// **'In the moment'**
  String get remindersMomentSection;

  /// No description provided for @remindersQuietSection.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get remindersQuietSection;

  /// No description provided for @remindersQuietNote.
  ///
  /// In en, this message translates to:
  /// **'No reminders between bedtime and wake up, except Wind down and your check-in time.'**
  String get remindersQuietNote;

  /// No description provided for @reminderCheckInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Skipped on days you\'ve already checked in'**
  String get reminderCheckInSubtitle;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @reminderUsageUpTitle.
  ///
  /// In en, this message translates to:
  /// **'More screen time than usual'**
  String get reminderUsageUpTitle;

  /// No description provided for @reminderUsageUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compared with your last 7 days at the same time of day, and only when it\'s at least 30 min more. Once a day.'**
  String get reminderUsageUpSubtitle;

  /// No description provided for @reminderUsageUpThreshold.
  ///
  /// In en, this message translates to:
  /// **'Remind me from'**
  String get reminderUsageUpThreshold;

  /// No description provided for @reminderWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection'**
  String get reminderWeeklyTitle;

  /// No description provided for @reminderWeeklySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sunday evening, unless you\'ve already reflected'**
  String get reminderWeeklySubtitle;

  /// No description provided for @reminderScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule starting soon'**
  String get reminderScheduleTitle;

  /// No description provided for @reminderScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'10 min before a scheduled block begins'**
  String get reminderScheduleSubtitle;

  /// No description provided for @reminderReopenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reopening the same app'**
  String get reminderReopenTitle;

  /// No description provided for @reminderReopenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you open an app 5 times in 10 min'**
  String get reminderReopenSubtitle;

  /// No description provided for @reminderWindDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Wind down'**
  String get reminderWindDownTitle;

  /// No description provided for @reminderWindDownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'After 20 min on your phone past bedtime. Once a night.'**
  String get reminderWindDownSubtitle;

  /// No description provided for @reminderBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get reminderBedtime;

  /// No description provided for @reminderWakeUp.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get reminderWakeUp;

  /// No description provided for @blockPaused.
  ///
  /// In en, this message translates to:
  /// **'{app} is paused'**
  String blockPaused(String app);

  /// No description provided for @blockTitle.
  ///
  /// In en, this message translates to:
  /// **'A little change of plans.'**
  String get blockTitle;

  /// No description provided for @blockUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String blockUntil(String time);

  /// No description provided for @blockGoElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Go somewhere else'**
  String get blockGoElsewhere;

  /// No description provided for @blockAlternativesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your chosen alternatives'**
  String get blockAlternativesSubtitle;

  /// No description provided for @blockEditAlternatives.
  ///
  /// In en, this message translates to:
  /// **'Edit alternatives'**
  String get blockEditAlternatives;

  /// No description provided for @blockEmptyAlternatives.
  ///
  /// In en, this message translates to:
  /// **'Pick a few apps you’d rather open, so they’re one tap away next time.'**
  String get blockEmptyAlternatives;

  /// No description provided for @blockChooseApps.
  ///
  /// In en, this message translates to:
  /// **'Choose apps'**
  String get blockChooseApps;

  /// No description provided for @blockPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {count} apps to show when something is paused.'**
  String blockPickerHint(int count);

  /// No description provided for @blockGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home screen'**
  String get blockGoHome;

  /// No description provided for @blockOpenFocusTrace.
  ///
  /// In en, this message translates to:
  /// **'Open FocusTrace'**
  String get blockOpenFocusTrace;

  /// No description provided for @blockTagGame.
  ///
  /// In en, this message translates to:
  /// **'Play a little'**
  String get blockTagGame;

  /// No description provided for @blockTagAudio.
  ///
  /// In en, this message translates to:
  /// **'Listen a little'**
  String get blockTagAudio;

  /// No description provided for @blockTagVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch something else'**
  String get blockTagVideo;

  /// No description provided for @blockTagImage.
  ///
  /// In en, this message translates to:
  /// **'Look around'**
  String get blockTagImage;

  /// No description provided for @blockTagSocial.
  ///
  /// In en, this message translates to:
  /// **'Catch up'**
  String get blockTagSocial;

  /// No description provided for @blockTagNews.
  ///
  /// In en, this message translates to:
  /// **'Read a little'**
  String get blockTagNews;

  /// No description provided for @blockTagMaps.
  ///
  /// In en, this message translates to:
  /// **'Go somewhere'**
  String get blockTagMaps;

  /// No description provided for @blockTagProductivity.
  ///
  /// In en, this message translates to:
  /// **'Get something done'**
  String get blockTagProductivity;

  /// No description provided for @blockTagOther.
  ///
  /// In en, this message translates to:
  /// **'Open instead'**
  String get blockTagOther;

  /// No description provided for @quickBlockMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String quickBlockMinutes(int count);

  /// No description provided for @quickBlockHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String quickBlockHours(int count);

  /// No description provided for @quickBlockMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {app} for'**
  String quickBlockMenuTitle(String app);

  /// No description provided for @quickBlockLockLabel.
  ///
  /// In en, this message translates to:
  /// **'Block {app} for {duration}'**
  String quickBlockLockLabel(String app, String duration);

  /// No description provided for @quickBlockHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold to choose how long'**
  String get quickBlockHoldHint;

  /// No description provided for @quickBlockDone.
  ///
  /// In en, this message translates to:
  /// **'{app} blocked for {duration}'**
  String quickBlockDone(String app, String duration);

  /// No description provided for @quickBlockAlreadyBlocked.
  ///
  /// In en, this message translates to:
  /// **'{app} is already blocked until {time}'**
  String quickBlockAlreadyBlocked(String app, String time);

  /// No description provided for @reportBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Usage breakdown'**
  String get reportBreakdown;

  /// No description provided for @reportAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get reportAll;

  /// No description provided for @reportLookBack.
  ///
  /// In en, this message translates to:
  /// **'A moment to look back'**
  String get reportLookBack;

  /// No description provided for @reportTotalHourly.
  ///
  /// In en, this message translates to:
  /// **'Hourly totals for this period'**
  String get reportTotalHourly;

  /// No description provided for @reportComparison.
  ///
  /// In en, this message translates to:
  /// **'vs. previous period · completed days'**
  String get reportComparison;

  /// No description provided for @reportPeakLabel.
  ///
  /// In en, this message translates to:
  /// **'Peak: {range}'**
  String reportPeakLabel(String range);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'pt',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
