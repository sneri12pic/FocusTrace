// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appCategoryAll => 'Усі';

  @override
  String get appCategoryTitle => 'Категорія застосунку';

  @override
  String get appCategoryAutomatic => 'Автоматично';

  @override
  String get appCategorySave => 'Зберегти категорію';

  @override
  String get appCategorySaveError =>
      'Не вдалося зберегти категорію. Спробуйте ще раз.';

  @override
  String get usageDetailsBarChart => 'Стовпчикова діаграма';

  @override
  String get usageDetailsAreaChart => 'Динаміка використання';

  @override
  String get usageDetailsChartSaveError =>
      'Не вдалося зберегти вибір діаграми. Спробуйте ще раз.';

  @override
  String get appTitle => 'FocusTrace';

  @override
  String get durationLessThanOneMinute => '<1 хв';

  @override
  String durationMinutesShort(int minutes) {
    return '$minutes хв';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours год';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String get categoryEntertainment => 'Розваги';

  @override
  String get categoryProductivity => 'Продуктивність';

  @override
  String get categoryWeb => 'Інтернет';

  @override
  String get categoryCommunication => 'Спілкування';

  @override
  String get categorySystem => 'Система';

  @override
  String get categoryActivity => 'Активність';

  @override
  String get onboardingSkip => 'Пропустити';

  @override
  String get onboardingGetStarted => 'Розпочати';

  @override
  String get onboardingContinue => 'Продовжити';

  @override
  String get onboardingChooseLater => 'Вибрати пізніше';

  @override
  String get onboardingNoAppsToChooseTitle =>
      'Поки немає застосунків для вибору';

  @override
  String get onboardingNoAppsToChooseBody =>
      'FocusTrace потребує актуальних даних про використання, щоб показати застосунки тут. Ви можете пропустити налаштування та додати обмеження пізніше в Налаштуваннях.';

  @override
  String get onboardingNoMatchingAppsTitle => 'Немає відповідних застосунків';

  @override
  String get onboardingNoMatchingAppsBody => 'Спробуйте інший пошуковий запит.';

  @override
  String get onboardingWelcomeTitle => 'Час для того, що важливо.';

  @override
  String get onboardingWelcomeBody =>
      'Зрозумійте свій екранний час і сформуйте звички, які вам підходять.';

  @override
  String get onboardingNoPermissionsTitle => 'Тут нічого надавати';

  @override
  String get onboardingNoPermissionsBody =>
      'Ці дозволи потрібні лише на Android.';

  @override
  String get onboardingUsageAccessTitle => 'Доступ до даних про використання';

  @override
  String get onboardingOverlayAccessTitle => 'Показ поверх інших застосунків';

  @override
  String get onboardingNotificationsTitle => 'Сповіщення';

  @override
  String get onboardingSearchApps => 'Пошук застосунків';

  @override
  String get restrictionsTitle => 'Обмеження';

  @override
  String get restrictionsSearchApps => 'Пошук застосунків';

  @override
  String get restrictionsAddRestriction => 'Додати обмеження';

  @override
  String get restrictionsAddRoutine => 'Нова рутина';

  @override
  String get restrictionsRoutinesTitle => 'Рутини блокування';

  @override
  String get restrictionsRoutinesEmptyTitle => 'Немає рутин блокування';

  @override
  String get restrictionsRoutinesEmptyBody =>
      'Об’єднайте застосунки в рутину та вмикайте або вимикайте всю групу.';

  @override
  String get restrictionsIndividualRulesTitle => 'Окремі обмеження';

  @override
  String restrictionsRoutineAppCount(int count) {
    return 'Застосунків: $count';
  }

  @override
  String get restrictionsDeleteRoutine => 'Видалити рутину';

  @override
  String get routineEditorNewTitle => 'Нова рутина блокування';

  @override
  String get routineEditorEditTitle => 'Редагувати рутину блокування';

  @override
  String get routineEditorName => 'Назва рутини';

  @override
  String get routineEditorSearchApps => 'Пошук застосунків';

  @override
  String get routineEditorNoMatchingApps => 'Немає відповідних застосунків';

  @override
  String get routineEditorSave => 'Зберегти рутину';

  @override
  String get routineDailyLimit => 'Спільний денний ліміт';

  @override
  String get routineNoDailyLimit => 'Без денного ліміту';

  @override
  String get routineCustomDuration => 'Власний';

  @override
  String get routineChooseDuration => 'Виберіть денний ліміт';

  @override
  String get routineNotFound => 'Цієї рутини більше не існує.';

  @override
  String get routineRename => 'Перейменувати рутину';

  @override
  String get routineAppsTitle => 'Застосунки';

  @override
  String get routineAddApp => 'Додати застосунок';

  @override
  String routineAppUsage(String duration) {
    return 'Сьогодні $duration · Враховується в ліміті';
  }

  @override
  String routineAppUsageExcluded(String duration) {
    return 'Сьогодні $duration · Не враховується в ліміті';
  }

  @override
  String get routineRemoveApp => 'Видалити застосунок';

  @override
  String get routineKeepOneApp =>
      'У рутині має залишитися хоча б один застосунок.';

  @override
  String routineDeleteConfirmation(String name) {
    return 'Видалити $name? Цю дію неможливо скасувати.';
  }

  @override
  String get routineUsageToday => 'Враховане використання сьогодні';

  @override
  String get routineNoIncludedApps =>
      'Додайте до ліміту хоча б один застосунок';

  @override
  String get routineLimitReached =>
      'Ліміт вичерпано · враховані застосунки заблоковано до опівночі';

  @override
  String get routineActive => 'Активна';

  @override
  String get routinePaused => 'Призупинена';

  @override
  String routineUsageOfLimit(String used, String limit) {
    return '$used з $limit';
  }

  @override
  String routineRemaining(String duration) {
    return 'Залишилося $duration';
  }

  @override
  String get routineSetLimit => 'Установити ліміт';

  @override
  String get routineEditLimit => 'Змінити ліміт';

  @override
  String get routineRemoveLimit => 'Прибрати ліміт';

  @override
  String routineUsageOnly(String duration) {
    return 'Сьогодні $duration';
  }

  @override
  String get restrictionsPlatformStatusTitle =>
      'На цій платформі — лише статус';

  @override
  String get restrictionsPlatformStatusBody =>
      'Правила зберігаються та відображаються тут. Повноекранне блокування наразі працює лише на Android.';

  @override
  String get restrictionsEmptyTitle => 'Немає обмежень застосунків';

  @override
  String get restrictionsEmptyBody =>
      'Утримуйте застосунок у бульбашках використання або в поточному списку, щоб додати правило.';

  @override
  String get restrictionsNoAppsAvailable =>
      'Застосунки поки недоступні. Відкрийте панель після появи даних про використання, потім шукайте тут.';

  @override
  String get restrictionsNoMatchingApps => 'Немає відповідних застосунків';

  @override
  String get restrictionsDeleteRule => 'Видалити правило';

  @override
  String get restrictionsUnblockNow => 'Розблокувати зараз';

  @override
  String restrictionsBlockedUntil(String time) {
    return 'Заблоковано до $time';
  }

  @override
  String get restrictionsTemporaryBlockExpired =>
      'Тимчасове блокування завершилося';

  @override
  String restrictionsDailyLimitStatus(
    String limitDuration,
    String usedDuration,
  ) {
    return 'Денний ліміт $limitDuration · використано $usedDuration';
  }

  @override
  String restrictionsScheduleStatus(String startTime, String endTime) {
    return 'Розклад $startTime–$endTime';
  }

  @override
  String get restrictionsOverlayPermissionTitle =>
      'Потрібен дозвіл на накладання';

  @override
  String get restrictionsOverlayPermissionBody =>
      'Android потребує дозволу «Показ поверх інших застосунків», щоб FocusTrace міг показувати екран блокування.';

  @override
  String get restrictionsOpenOverlaySettings =>
      'Відкрити налаштування накладання';

  @override
  String get restrictionsRecheck => 'Перевірити ще раз';

  @override
  String get restrictionEditorAllowFullScreenTitle =>
      'Дозволити повноекранне блокування?';

  @override
  String get restrictionEditorAllowFullScreenBody =>
      'FocusTrace потребує дозволу «Показ поверх інших застосунків», щоб показувати екран блокування, коли відкривається обмежений застосунок.';

  @override
  String get restrictionEditorLater => 'Пізніше';

  @override
  String get restrictionEditorOpenSettings => 'Відкрити налаштування';

  @override
  String get restrictionEditorTypeNow => 'Зараз';

  @override
  String get restrictionEditorTypeLimit => 'Ліміт';

  @override
  String get restrictionEditorTypeSchedule => 'Розклад';

  @override
  String get restrictionEditorSaveRule => 'Зберегти правило';

  @override
  String get restrictionEditorTomorrow => 'Завтра';

  @override
  String restrictionEditorDailyLimitPerDay(String duration) {
    return '$duration на день';
  }

  @override
  String dashboardDayTracked(String duration) {
    return 'Відстежено · $duration';
  }

  @override
  String get dashboardDayToday => 'Сьогодні';

  @override
  String get dashboardDayYesterday => 'Вчора';

  @override
  String get dashboardPreviousDayTooltip => 'Попередній день';

  @override
  String get dashboardNextDayTooltip => 'Наступний день';

  @override
  String get navHome => 'Головна';

  @override
  String get trackingRunsWhileOpen =>
      'Відстеження працює лише коли FocusTrace відкрито.';

  @override
  String get dashboardStopTracking => 'Зупинити відстеження';

  @override
  String get dashboardStartTracking => 'Почати відстеження';

  @override
  String get dashboardNoUsageToday =>
      'За сьогодні використання не зафіксовано.';

  @override
  String get dashboardNoUsageDay => 'За цей день використання не зафіксовано.';

  @override
  String get dashboardUsageUnavailableDay =>
      'Дані про використання за цей день наразі недоступні.';

  @override
  String get dashboardAllTimeMostUsedTitle =>
      'Найчастіше використовуваний застосунок';

  @override
  String get dashboardUnsupportedPlatform =>
      'MVP FocusTrace підтримує Android і Windows. Інші платформи можна додати пізніше через ізольовані платформні джерела даних.';

  @override
  String get commonRetry => 'Повторити';

  @override
  String get commonUnexpectedError => 'Щось пішло не так. Спробуйте ще раз.';

  @override
  String get usageBubblesTitle => 'Бульбашки використання';

  @override
  String get usageBubblesDescription =>
      'Більші бульбашки означають більше витраченого часу';

  @override
  String get usageBubblesCurrentList => 'Поточний список';

  @override
  String usageListShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показати все (ще $count)',
      many: 'Показати все (ще $count)',
      few: 'Показати все (ще $count)',
      one: 'Показати все (ще 1)',
    );
    return '$_temp0';
  }

  @override
  String get usageListShowLess => 'Показати менше';

  @override
  String get actionUnblockNow => 'Розблокувати зараз';

  @override
  String get actionUnblockNowDescription =>
      'Видалити активні правила блокування';

  @override
  String get actionRestrictApp => 'Обмежити застосунок...';

  @override
  String get actionRestrictAppDescription =>
      'Заблокувати зараз, встановити ліміт або додати розклад';

  @override
  String percentageValue(String percentage) {
    return '$percentage%';
  }

  @override
  String get actionRemoveFromToday => 'Прибрати з сьогодні';

  @override
  String get actionRemoveFromTodayDescription =>
      'Сховати цей застосунок зі статистики за сьогодні';

  @override
  String get actionExcludeFromTracking => 'Виключити з відстеження';

  @override
  String get actionExcludeFromTrackingDescription =>
      'Припинити відстеження та сховати з усієї статистики';

  @override
  String excludeAppDialogTitle(String appName) {
    return 'Виключити $appName?';
  }

  @override
  String get excludeAppDialogBody =>
      'Застосунок більше не відстежуватиметься й не показуватиметься у статистиці. Це можна скасувати в Налаштуваннях.';

  @override
  String get commonCancel => 'Скасувати';

  @override
  String get actionExclude => 'Виключити';

  @override
  String sessionTotal(String duration) {
    return 'Усього · $duration';
  }

  @override
  String get sessionDetailsUnavailable =>
      'Деталі сеансів недоступні на цій платформі.';

  @override
  String get sessionNoneRecorded => 'Немає записаних сеансів.';

  @override
  String get sessionLongestTitle => 'Найдовші сеанси';

  @override
  String sessionOngoingLabel(String startTime, String duration) {
    return '$startTime · $duration';
  }

  @override
  String sessionRangeLabel(String startTime, String endTime, String duration) {
    return '$startTime – $endTime · $duration';
  }

  @override
  String get permissionWindowsPrivacyTitle => 'Конфіденційність Windows';

  @override
  String get permissionUsageAccessRequiredTitle =>
      'Потрібен доступ до даних про використання';

  @override
  String get permissionUsageAccessRequiredBody =>
      'FocusTrace потребує доступу Android до даних про використання, щоб читати використання ваших власних застосунків. Дані залишаються локально на цьому пристрої.';

  @override
  String get permissionOpenUsageAccessSettings =>
      'Відкрити налаштування доступу';

  @override
  String get commonRecheck => 'Перевірити ще раз';

  @override
  String get trackingWindowsRunning =>
      'Відстеження Windows працює, поки FocusTrace відкрито.';

  @override
  String get trackingWindowsIdle =>
      'Відстеження Windows працює лише коли FocusTrace відкрито.';

  @override
  String get trackingAndroidUsageAccess =>
      'Дані Android зчитуються через доступ до даних про використання.';

  @override
  String get trackingUnsupportedPlatform =>
      'Відстеження використання поки не підтримується на цій платформі.';

  @override
  String get trackingError =>
      'Під час відстеження сталася помилка. Спробу буде повторено автоматично.';

  @override
  String get bubbleOpenDetails => 'Деталі';

  @override
  String bubblePercentageOfToday(String percentage) {
    return '$percentage% від сьогодні';
  }

  @override
  String usageBubbleSemanticsLabel(String appName, String category) {
    return '$appName, $category';
  }

  @override
  String usageBubbleNearLimitSemanticsLabel(String appName, String category) {
    return '$appName, $category, денний ліміт майже вичерпано';
  }

  @override
  String summaryLaunchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count запуску',
      many: '$count запусків',
      few: '$count запуски',
      one: '$count запуск',
    );
    return '$_temp0';
  }

  @override
  String usageTrendIncrease(String period, int percentage) {
    return '$period: використання зросло на $percentage%';
  }

  @override
  String usageTrendDecrease(String period, int percentage) {
    return '$period: використання зменшилося на $percentage%';
  }

  @override
  String usageTrendUnchanged(String period) {
    return '$period: використання без змін';
  }

  @override
  String get usageTrendNew => 'Нове';

  @override
  String usageTrendNewLabel(String period) {
    return '$period: нове використання, немає попередніх даних для порівняння';
  }

  @override
  String get usageTrendNoUsage => 'Без використання';

  @override
  String get usageTrendNoData => 'Немає даних';

  @override
  String usageTrendUnavailable(String period) {
    return '$period: недостатньо історії для порівняння';
  }

  @override
  String get usageComparePreviousDayToday => 'Учора';

  @override
  String get usageComparePreviousDay => 'Попередній день';

  @override
  String get usageCompareWeek => 'Останні 7 днів';

  @override
  String get usageCompareMonth => 'Останні 30 днів';

  @override
  String summaryShareOfTotal(String percentage) {
    return '$percentage% від загального';
  }

  @override
  String get usageDetailsLastSevenDays => 'Останні 7 днів';

  @override
  String get usageDetailsTimeTracked => 'Відстежений час';

  @override
  String get usageDetailsPeriodSevenDays => '7 днів';

  @override
  String get usageDetailsPeriodTwoWeeks => '2 тижні';

  @override
  String get usageDetailsPeriodMonth => 'Місяць';

  @override
  String get usageDetailsPeriodYear => 'Рік';

  @override
  String usageDetailsPeriodTotal(String period, String duration) {
    return '$period: $duration';
  }

  @override
  String usageDetailsMoreThanYesterday(int percentage) {
    return 'На $percentage% більше, ніж учора';
  }

  @override
  String usageDetailsLessThanYesterday(int percentage) {
    return 'На $percentage% менше, ніж учора';
  }

  @override
  String get usageDetailsSameAsYesterday => 'Так само, як учора';

  @override
  String get usageDetailsNoYesterdayComparison => 'Порівняння з учора ще немає';

  @override
  String usageDetailsRankLabel(int rank) {
    return '№$rank за використанням';
  }

  @override
  String usageDetailsRankLead(String duration, String appName) {
    return 'на $duration більше, ніж $appName';
  }

  @override
  String usageDetailsDayValue(String date, String duration) {
    return '$date: $duration';
  }

  @override
  String get reportsTitle => 'Звіти';

  @override
  String get reportsWeekly => 'Тиждень';

  @override
  String get reportsMonthly => 'Місяць';

  @override
  String get reportsYearly => 'Рік';

  @override
  String get reportsTotalUsage => 'Загальне використання';

  @override
  String get reportsDailyAverage => 'Середнє за день';

  @override
  String get reportsActiveDays => 'Активні дні';

  @override
  String get reportsTimeOfDayTitle => 'Використання за часом доби';

  @override
  String get reportsHabitTitle => 'Звички';

  @override
  String get reportsPeakTime => 'Найактивніший час';

  @override
  String get reportsFirstUse => 'Середній час першого використання';

  @override
  String get reportsFirstApp => 'Найчастіший перший застосунок';

  @override
  String get reportsConsistency => 'Стабільність першого використання';

  @override
  String reportsVariationMinutes(int minutes) {
    return '± $minutes хв';
  }

  @override
  String get reportsWakeHeuristic =>
      'Перше використання визначається після щонайменше 4 годин бездіяльності між 04:00 і 14:00.';

  @override
  String get reportsTopApps => 'Найуживаніші застосунки';

  @override
  String get reportsRestrictionsTitle => 'Активність обмежень';

  @override
  String get reportsBlockedAttempts => 'Заблоковані спроби';

  @override
  String get reportsManualUnblocks => 'Ручні розблокування';

  @override
  String get reportsBlocked => 'Заблоковано';

  @override
  String get reportsUnblocked => 'Розблоковано';

  @override
  String get reportsEmpty => 'Для цього звіту ще недостатньо локальних даних.';

  @override
  String get reportsScreenTime => 'Екранний час';

  @override
  String get reportsPeakUsage => 'Пік використання';

  @override
  String get reportsNoHourlyData => 'Немає погодинних даних за цей період.';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get settingsGeneralSection => 'Загальні';

  @override
  String get settingsActivityDataSection => 'Активність і дані';

  @override
  String get settingsSupportSection => 'Підтримка';

  @override
  String get settingsPrivacyTitle => 'Дані та конфіденційність';

  @override
  String get settingsPrivacyBody =>
      'Історія використання та налаштування залишаються на цьому пристрої, якщо ви не експортуєте резервну копію. FocusTrace ніколи не надсилає їх.';

  @override
  String get settingsClearLocalData => 'Видалити локальні дані';

  @override
  String get settingsDataTransferTitle => 'Резервне копіювання та відновлення';

  @override
  String get settingsDataTransferBody =>
      'Збережіть переносну резервну копію або відновіть дані з іншого встановлення FocusTrace. Імпортовані дані об’єднуються з тими, що вже є на цьому пристрої.';

  @override
  String get settingsExportData => 'Експортувати дані';

  @override
  String get settingsImportData => 'Імпортувати дані';

  @override
  String get settingsExportSuccess => 'Резервну копію FocusTrace збережено.';

  @override
  String get settingsImportSuccess => 'Резервну копію FocusTrace імпортовано.';

  @override
  String get settingsImportDialogTitle => 'Імпортувати дані FocusTrace?';

  @override
  String get settingsImportDialogBody =>
      'Резервну копію буде об’єднано з наявними локальними даними. Для однакових записів і налаштувань використовуватимуться імпортовані значення.';

  @override
  String get settingsImportDialogDetail =>
      'Це стосується й обмежень, рутин блокування, виключених застосунків і категорій застосунків, якщо вони є в резервній копії. На цьому пристрої нічого не видаляється, а вхід для синхронізації не змінюється.';

  @override
  String get settingsLanguageTitle => 'Мова';

  @override
  String get settingsVibrationTitle => 'Вібрація';

  @override
  String get settingsVibrationSubtitle =>
      'Легка вібрація під час збереження, перемикання чи блокування';

  @override
  String get settingsInteractionsSection => 'Взаємодія';

  @override
  String get settingsNotificationsTitle => 'Сповіщення';

  @override
  String get settingsNotificationsSubtitle =>
      'Попередження про ліміти та нагадування. Відкриває налаштування телефона.';

  @override
  String get settingsLanguageSystemDefault => 'Системна за замовчуванням';

  @override
  String get settingsChooseLanguage => 'Виберіть мову';

  @override
  String get settingsThemeTitle => 'Тема';

  @override
  String get settingsChooseTheme => 'Виберіть тему';

  @override
  String get themeMidnight => 'Північ';

  @override
  String get themePaper => 'Папір';

  @override
  String get themePeachRose => 'Персикова троянда';

  @override
  String get themeSage => 'Шавлія';

  @override
  String get settingsLanguageUpdateError =>
      'Не вдалося застосувати мовне налаштування. Спробуйте ще раз.';

  @override
  String get settingsExcludedAppsTitle => 'Виключення з відстеження';

  @override
  String get settingsExcludedAppsEmpty =>
      'Немає застосунків, виключених із відстеження. Утримуйте застосунок на панелі, щоб додати його сюди.';

  @override
  String get settingsStopExcluding => 'Не виключати';

  @override
  String get settingsWindowsTrackingComingSoon =>
      'Незабаром: відстеження Windows';

  @override
  String get settingsSendFeedback => 'Надіслати відгук';

  @override
  String get settingsWindowsTrackingInterval => 'Інтервал відстеження Windows';

  @override
  String get settingsWindowsIdleTimeout => 'Тайм-аут бездіяльності Windows';

  @override
  String get settingsClearDataDialogTitle => 'Видалити всі локальні дані?';

  @override
  String get settingsClearDataDeletes =>
      'З цього пристрою буде видалено: історію використання та звіти, обмеження й рутини блокування, виключені застосунки, категорії застосунків та інші налаштування.';

  @override
  String get settingsClearDataKeeps =>
      'Залишиться: вибрана мова. Дозволи Android не змінюються. Спершу експортуйте резервну копію, якщо ці дані можуть знадобитися.';

  @override
  String get settingsClearDataKeepsSync =>
      'Ваш хмарний обліковий запис і вже синхронізовані дані не видаляються. Синхронізацію на цьому пристрої буде вимкнено.';

  @override
  String get settingsClearDataDone => 'Локальні дані видалено.';

  @override
  String get settingsCancel => 'Скасувати';

  @override
  String get settingsClear => 'Видалити';

  @override
  String get settingsSave => 'Зберегти';

  @override
  String secondsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунди',
      many: '$count секунд',
      few: '$count секунди',
      one: '1 секунда',
    );
    return '$_temp0';
  }

  @override
  String get settingsSyncSection => 'Обліковий запис і синхронізація';

  @override
  String get settingsSyncTitle => 'Хмарна синхронізація';

  @override
  String get settingsSyncBody =>
      'Увійдіть, щоб копіювати щоденні підсумки використання до власного облікового запису й бачити їх на іншому пристрої. Вимкнено, доки ви не увімкнете.';

  @override
  String get settingsSyncEmail => 'Електронна пошта';

  @override
  String get settingsSyncPassword => 'Пароль';

  @override
  String get settingsSyncPasswordRequirements =>
      'Використовуйте 15–128 символів. Кілька не пов’язаних між собою слів утворюють надійну парольну фразу, яку легко запам’ятати. Поширені паролі не приймаються.';

  @override
  String get settingsSyncShowPassword => 'Показати пароль';

  @override
  String get settingsSyncHidePassword => 'Приховати пароль';

  @override
  String get settingsSyncSignInHeading => 'Увійдіть у свій обліковий запис';

  @override
  String get settingsSyncCreateHeading =>
      'Створіть обліковий запис для синхронізації';

  @override
  String get settingsSyncSwitchToCreate =>
      'Уперше синхронізуєте? Створіть обліковий запис';

  @override
  String get settingsSyncSwitchToSignIn =>
      'Уже маєте обліковий запис? Увійдіть';

  @override
  String get settingsSyncSignInInstead => 'Натомість увійти';

  @override
  String get settingsSyncSigningIn => 'Вхід…';

  @override
  String get settingsSyncCreatingAccount => 'Створення облікового запису…';

  @override
  String get settingsSyncAccountCreated => 'Обліковий запис створено';

  @override
  String settingsSyncSignedInAs(String email) {
    return 'Ви ввійшли як $email';
  }

  @override
  String get settingsSyncCreatedNextStep =>
      'Синхронізацію ще вимкнено. Увімкніть її, коли захочете копіювати щоденні підсумки цього пристрою до свого облікового запису.';

  @override
  String get settingsSyncTurnOnSync => 'Увімкнути синхронізацію';

  @override
  String get settingsSyncAccountCreatedSignInRequired =>
      'Обліковий запис створено, але автоматичний вхід не вдався. Введіть пароль і натисніть «Увійти», щоб продовжити.';

  @override
  String get settingsSyncErrorRegistration =>
      'Обліковий запис не створено. Перевірте електронну адресу й пароль і спробуйте ще раз.';

  @override
  String get settingsSyncErrorEmailRequired =>
      'Введіть свою електронну адресу.';

  @override
  String get settingsSyncErrorEmailInvalid =>
      'Введіть дійсну електронну адресу, наприклад name@example.com.';

  @override
  String get settingsSyncErrorPasswordRequired => 'Введіть свій пароль.';

  @override
  String settingsSyncErrorPasswordTooShort(int count) {
    return 'Використовуйте щонайменше 15 символів (зараз $count).';
  }

  @override
  String get settingsSyncErrorPasswordTooLong =>
      'Використовуйте не більше 128 символів.';

  @override
  String get settingsSyncErrorPasswordRejected =>
      'Цей пароль надто поширений або збігається з вашою електронною адресою. Виберіть інший.';

  @override
  String get settingsSyncErrorThrottled =>
      'Забагато спроб із цієї мережі. Зачекайте трохи й спробуйте ще раз.';

  @override
  String get settingsSyncSignIn => 'Увійти';

  @override
  String get settingsSyncCreateAccount => 'Створити обліковий запис';

  @override
  String get settingsSyncSignOut => 'Вийти';

  @override
  String get settingsSyncEnabledLabel => 'Синхронізувати цей пристрій';

  @override
  String get settingsSyncEnabledSubtitle =>
      'Вимкнення зупиняє надсилання нових даних. Уже синхронізоване не видаляється.';

  @override
  String get settingsSyncNow => 'Синхронізувати зараз';

  @override
  String get settingsSyncNeverSynced => 'Ще не синхронізовано';

  @override
  String get settingsSyncStateSyncing => 'Синхронізація...';

  @override
  String get settingsSyncStateSuccess => 'Синхронізацію завершено';

  @override
  String get settingsSyncStateError => 'Помилка синхронізації';

  @override
  String get settingsSyncErrorOffline =>
      'Не вдалося зв’язатися зі службою. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get settingsSyncErrorCredentials =>
      'Ця пошта й пароль не відповідають жодному обліковому запису.';

  @override
  String get settingsSyncErrorEmailTaken =>
      'Обліковий запис для цієї пошти вже існує.';

  @override
  String get settingsSyncErrorWeakPassword =>
      'Виберіть довший і менш поширений пароль.';

  @override
  String get settingsSyncErrorSessionExpired =>
      'Ваш сеанс завершився. Увійдіть знову.';

  @override
  String get settingsSyncErrorRefused => 'Служба відхилила запит.';

  @override
  String get settingsSyncErrorUnknown => 'Щось пішло не так. Спробуйте ще раз.';

  @override
  String get settingsSyncDeleteAccount => 'Видалити обліковий запис';

  @override
  String get settingsSyncDeleteTitle => 'Видалити обліковий запис FocusTrace?';

  @override
  String get settingsSyncDeleteBody =>
      'Це назавжди видалить ваш хмарний обліковий запис FocusTrace і всі дані використання, синхронізовані на сервер. Цю дію не можна скасувати.\n\nІсторія використання на цьому пристрої залишиться, а синхронізацію буде вимкнено.';

  @override
  String get settingsSyncDeletePassword => 'Поточний пароль';

  @override
  String get settingsSyncDeleteConfirm => 'Видалити назавжди';

  @override
  String get settingsSyncDeleted =>
      'Ваш обліковий запис FocusTrace видалено. Історію використання на цьому пристрої збережено.';

  @override
  String get settingsSyncRepeatPassword => 'Повторіть пароль';

  @override
  String get settingsSyncShowRepeatPassword => 'Показати повторений пароль';

  @override
  String get settingsSyncHideRepeatPassword => 'Приховати повторений пароль';

  @override
  String get settingsSyncErrorPasswordMismatch => 'Паролі не збігаються.';

  @override
  String get settingsSyncDangerZone => 'Небезпечна зона';

  @override
  String get settingsSyncDangerZoneBody =>
      'Видалення облікового запису назавжди вилучає його та всі дані про використання, синхронізовані з сервером. Історія використання на цьому пристрої залишається.';

  @override
  String get settingsSyncDeleteAcknowledge =>
      'Я розумію, що це назавжди видаляє мій хмарний обліковий запис.';

  @override
  String get settingsSyncDeleting => 'Видалення…';

  @override
  String get settingsSyncErrorWrongPassword =>
      'Пароль неправильний. Обліковий запис не видалено.';

  @override
  String get settingsPrivacyBodySync =>
      'Історія використання та налаштування залишаються на цьому пристрої, доки ви не експортуєте резервну копію або не ввімкнете хмарну синхронізацію.';

  @override
  String get usageCalendarTotalThisMonth => 'Усього цього місяця';

  @override
  String get usageCalendarAveragePerDay => 'У середньому за день';

  @override
  String get usageCalendarAppOpens => 'Відкриття';

  @override
  String get usageCalendarLongestSession => 'Найдовший сеанс';

  @override
  String get usageCalendarVsLastMonth => 'порівняно з минулим місяцем';

  @override
  String get usageCalendarPreviousMonth => 'Попередній місяць';

  @override
  String get usageCalendarNextMonth => 'Наступний місяць';

  @override
  String get usageCalendarTotalTime => 'Загальний час';

  @override
  String get usageCalendarAverageSession => 'Середній сеанс';

  @override
  String get usageCalendarVsDailyAverage => 'порівняно з середнім за день';

  @override
  String get usageCalendarTimeline => 'Хронологія використання';

  @override
  String get usageCalendarNoTimeline => 'Немає даних про сеанси за цей день';

  @override
  String get usageApproximateNote =>
      '≈ Приблизно: зі зведення використання Android, до того як FocusTrace почав записувати';

  @override
  String get usageApproximateTag => '≈ Приблизно';

  @override
  String get onboardingHistoryChecking =>
      'Шукаємо попередні дані про використання…';

  @override
  String get onboardingHistoryNone =>
      'Android не зберіг попередніх даних про використання на цьому телефоні';

  @override
  String onboardingHistoryFound(String date) {
    return 'Знайдено попередні дані про використання з $date';
  }

  @override
  String restrictionsTimeLeft(String duration) {
    return 'Залишилося $duration';
  }

  @override
  String get restrictionsLimitReached => 'Ліміт вичерпано';

  @override
  String get rxWeek => 'Цього тижня';

  @override
  String get rxTopApps => 'Найуживаніші застосунки';

  @override
  String rxAverage(int days) {
    return 'Середнє за день · $days днів із записами';
  }

  @override
  String get rxBusiest => 'Найактивніші години';

  @override
  String rxPeak(String start, String end) {
    return 'Найбільше записаного використання — з $start до $end.';
  }

  @override
  String get rxNoInsights => 'Ще недостатньо записів, щоб запропонувати час.';

  @override
  String get rxPlanBlock => 'Запланувати розклад';

  @override
  String get rxYourRules => 'Ваші обмеження';

  @override
  String get rxLimit => 'Ліміт';

  @override
  String get rxEdit => 'Змінити';

  @override
  String rxRestrict(String app) {
    return 'Обмежити $app';
  }

  @override
  String rxAverageApp(String duration) {
    return 'У середньому $duration / день';
  }

  @override
  String get rxType => 'Тип обмеження';

  @override
  String get rxDailyLimit => 'Денний ліміт';

  @override
  String get rxBlockNow => 'Заблокувати зараз';

  @override
  String get rxDifficulty => 'Складність розблокування';

  @override
  String get rxEasy => 'Легко';

  @override
  String get rxModerate => 'Помірно';

  @override
  String get rxHard => 'Складно';

  @override
  String get rxEasyHint => 'Підтвердьте розблокування';

  @override
  String get rxModerateHint => 'Зачекайте 5 хвилин для розблокування';

  @override
  String get rxHardHint => 'Без дострокового розблокування у FocusTrace';

  @override
  String get rxProtectionNote =>
      'Це також стосується зміни або видалення активного правила.';

  @override
  String get rxSetLimit => 'Установити денний ліміт';

  @override
  String get rxSetSchedule => 'Установити розклад';

  @override
  String get rxStartBlock => 'Почати блокування';

  @override
  String rxBelowAverage(String duration) {
    return 'На $duration менше за денне середнє';
  }

  @override
  String get rxRepeat => 'Повторювати';

  @override
  String get rxNextDay => 'Закінчується наступного дня';

  @override
  String rxEndsAt(String time) {
    return 'Закінчується о $time';
  }

  @override
  String get rxHardConfirm =>
      'Поки це правило блокує застосунок, ви не можете достроково розблокувати його, змінити чи видалити правило у FocusTrace.';

  @override
  String get rxConfirm => 'Підтвердити';

  @override
  String get rxChangeTitle => 'Змінити обмеження?';

  @override
  String get rxChangeBody =>
      'Легкі правила можна змінити одразу. Помірні потребують п’яти хвилин очікування. Складні заблоковані до кінця поточного блокування.';

  @override
  String get rxCooldown =>
      'Почалося п’ятихвилинне очікування. Спробуйте після його завершення; застосунок залишається заблокованим до повторного підтвердження.';

  @override
  String get rxHardLocked =>
      'Це правило заблоковане до завершення поточного блокування.';

  @override
  String get rxUnavailable =>
      'Не вдалося перевірити обмеження. Перевірте доступ до статистики використання та повторіть спробу.';

  @override
  String get rxMinutes => 'Тривалість у хвилинах';

  @override
  String get rxRetry => 'Повторити';

  @override
  String get rxScheduleInvalid =>
      'Виберіть різний час початку й завершення та принаймні один день.';

  @override
  String get rxNoUsage =>
      'За цей період немає записів. Ви все одно можете вибрати застосунок для обмеження.';

  @override
  String rxNextBlock(String time) {
    return 'Наступне: $time';
  }

  @override
  String rxPerDay(String duration) {
    return '$duration / день';
  }

  @override
  String rxUntil(String time) {
    return 'До $time';
  }

  @override
  String rxLeftToday(String duration) {
    return 'Сьогодні залишилося $duration';
  }

  @override
  String rxStarts(String time) {
    return 'Почнеться о $time';
  }

  @override
  String get rxStartLabel => 'Початок';

  @override
  String get rxEndLabel => 'Кінець';

  @override
  String get rxHoursField => 'Години';

  @override
  String get rxMinutesField => 'Хвилини';

  @override
  String get rxAdd => 'Додати';

  @override
  String get rxNoRulesYet =>
      'Обмежень ще немає. Виберіть застосунок нижче або натисніть «Додати».';

  @override
  String get rxChooseApps => 'Виберіть застосунки для обмеження';

  @override
  String get rxSearchAll => 'Шукати серед усіх застосунків';

  @override
  String get rxTodayUsage => 'Використання за сьогодні';

  @override
  String get rxCreate => 'Створити';

  @override
  String rxSharedLimit(String duration) {
    return 'Спільний денний ліміт · $duration';
  }

  @override
  String rxMoreApps(String names, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count застосунку',
      many: '$count застосунків',
      few: '$count застосунки',
      one: '1 застосунок',
    );
    return '$names + $_temp0';
  }

  @override
  String get rxPaused => 'Призупинено';

  @override
  String rxUsed(String duration) {
    return 'Використано $duration';
  }

  @override
  String rxLeft(String duration) {
    return 'Залишилось $duration';
  }

  @override
  String get rxEveryDay => 'Щодня';

  @override
  String get rxUnblockAfterWait => 'Розблокувати після 5 хвилин очікування';

  @override
  String rxLockedUntil(String time) {
    return 'Заблоковано до $time';
  }

  @override
  String get rxEditDuration => 'Змінити тривалість';

  @override
  String get rxSaveChanges => 'Зберегти зміни';

  @override
  String get rxEasyExplain =>
      'Можна розблокувати раніше після підтвердження. Зміна або видалення правила під час блокування теж потребує підтвердження.';

  @override
  String get rxModerateExplain =>
      'Дострокове розблокування, зміна чи видалення правила під час блокування запускає п’ятихвилинне очікування. Увесь цей час застосунок лишається заблокованим. Після очікування повторіть дію й підтвердьте ще раз. Нічого не розблоковується само.';

  @override
  String get rxHardExplain =>
      'Поки це правило блокує, FocusTrace не розблокує застосунок раніше, а змінити чи видалити правило можна лише після завершення блокування. Поза блокуванням його можна змінювати як зазвичай.';

  @override
  String get rxModerateUnblockBody =>
      'Почнеться п’ятихвилинне очікування. До його завершення застосунок лишається заблокованим. Потім знову виберіть «Розблокувати» і підтвердьте.';

  @override
  String get routineLastAppPrompt =>
      'У цій рутині не лишилося застосунків. Видалити рутину?';

  @override
  String get routineKeepRoutine => 'Залишити рутину';

  @override
  String get routineNamePrompt => 'Додайте назву рутини';

  @override
  String get routineEmpty =>
      'У цій рутині ще немає застосунків. Додайте їх, щоб знову користуватися лімітами.';

  @override
  String get routineNoAppsShort => 'Ще немає застосунків';

  @override
  String get routinePickerAll => 'Усі';

  @override
  String routinePickerSelectCategory(String category) {
    return 'Вибрати все в категорії $category';
  }

  @override
  String get routineAddApps => 'Додати застосунки';

  @override
  String routineAddSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Додати $count застосунку',
      many: 'Додати $count застосунків',
      few: 'Додати $count застосунки',
      one: 'Додати $count застосунок',
    );
    return '$_temp0';
  }

  @override
  String routineAppLimit(String duration) {
    return 'Ліміт застосунку $duration';
  }

  @override
  String get routineNoAppLimit => 'Без ліміту застосунку';

  @override
  String routineAppLimitTitle(String app) {
    return 'Денний ліміт для $app';
  }

  @override
  String get routineAppLimitHint =>
      'Обмежує лише цей застосунок. Його час і далі враховується у спільному часі.';

  @override
  String routineReasonShared(String routine) {
    return '$routine: спільний час вичерпано';
  }

  @override
  String routineReasonApp(String routine) {
    return '$routine: ліміт застосунку вичерпано';
  }

  @override
  String get reasonDailyAppLimit => 'Денний ліміт застосунку вичерпано';

  @override
  String reasonScheduleUntil(String time) {
    return 'Заблоковано розкладом до $time';
  }

  @override
  String reasonTemporaryUntil(String time) {
    return 'Тимчасове блокування до $time';
  }

  @override
  String routineOpenDetails(String app) {
    return 'Відкрити подробиці $app';
  }

  @override
  String get usageTimelineHint =>
      'Торкніться або проведіть, щоб побачити точний час · утримуйте, щоб обмежити проміжок';

  @override
  String get rxRangeQuestion => 'Обмежити цей проміжок часу?';

  @override
  String get rxRangeHint =>
      'Проведіть або торкніться кільця, щоб змінити кінець';

  @override
  String get rxRangeAction => 'Обмежити';

  @override
  String get rxScheduleDialHint =>
      'Перетягніть будь-який червоний кінець або торкніться, де він має бути';

  @override
  String get healthConnectTitle => 'Health Connect';

  @override
  String get healthConnectSettingsOff =>
      'Вимкнено · імпорт тренувань із застосунків на кшталт Hevy';

  @override
  String healthConnectSettingsOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Увімкнено · $count тренування імпортовано',
      many: 'Увімкнено · $count тренувань імпортовано',
      few: 'Увімкнено · $count тренування імпортовано',
      one: 'Увімкнено · $count тренування імпортовано',
      zero: 'Увімкнено · тренувань ще не імпортовано',
    );
    return '$_temp0';
  }

  @override
  String get healthConnectIntro =>
      'Імпортуйте тренування із застосунків на кшталт Hevy через Health Connect в Android. Це необов\'язково й за замовчуванням вимкнено. Відстеження, ліміти й блокування ніколи від цього не залежать.';

  @override
  String get healthConnectDataTitle => 'Що читає FocusTrace';

  @override
  String get healthConnectDataBody =>
      'Лише сеанси вправ: вид тренування, його назву, час початку й завершення та застосунок, який його записав. Нічого іншого, як-от пульс, маршрути чи підходи, і FocusTrace нічого не записує в Health Connect. Імпортовані тренування залишаються на цьому пристрої: синхронізація їх не вивантажує, а резервні копії їх не містять.';

  @override
  String get healthConnectImportSwitch => 'Імпортувати тренування';

  @override
  String get healthConnectAutoImport => 'Імпортувати автоматично';

  @override
  String get healthConnectAutoImportBody =>
      'Перевіряє нові тренування кожні кілька годин. Застосунки синхронізуються з Health Connect за власним розкладом, тож тренування може з\'явитися не одразу.';

  @override
  String get healthConnectAutoImportUnsupported =>
      'Для автоматичного імпорту потрібна новіша версія Health Connect. Імпорт вручну працює як і раніше.';

  @override
  String get healthConnectAutoImportBlocked =>
      'Health Connect не дозволяє FocusTrace читати у фоновому режимі, тож автоматичний імпорт не може працювати. Дозвольте це в Health Connect або скористайтеся імпортом вручну.';

  @override
  String get healthConnectImportNow => 'Імпортувати зараз';

  @override
  String healthConnectLastSuccess(String time) {
    return 'Останній успішний імпорт: $time';
  }

  @override
  String get healthConnectNeverImported => 'Ще нічого не імпортовано';

  @override
  String healthConnectOutcomeImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Остання перевірка: $count тренування додано або оновлено',
      many: 'Остання перевірка: $count тренувань додано або оновлено',
      few: 'Остання перевірка: $count тренування додано або оновлено',
      one: 'Остання перевірка: $count тренування додано або оновлено',
    );
    return '$_temp0';
  }

  @override
  String get healthConnectOutcomeNoNew =>
      'Остання перевірка: нових тренувань немає';

  @override
  String get healthConnectOutcomeUnavailable =>
      'Остання перевірка не вдалася: Health Connect недоступний';

  @override
  String get healthConnectOutcomePermission =>
      'Остання перевірка не вдалася: доступ до даних про вправи вимкнено в Health Connect';

  @override
  String get healthConnectOutcomeBackground =>
      'Остання автоматична перевірка не змогла запуститися у фоновому режимі';

  @override
  String get healthConnectOutcomeFailed =>
      'Остання перевірка не завершилася. Її буде повторено.';

  @override
  String get healthConnectUnavailable =>
      'Health Connect недоступний на цьому пристрої. Потрібен Android 9 або новіший.';

  @override
  String get healthConnectUpdateRequired =>
      'Щоб скористатися цим, установіть або оновіть Health Connect у Google Play.';

  @override
  String get healthConnectGetApp => 'Відкрити Google Play';

  @override
  String get healthConnectRevoked =>
      'FocusTrace більше не має доступу до ваших даних про вправи. Надайте його знову, щоб продовжити імпорт.';

  @override
  String get healthConnectGrantAgain => 'Надати доступ';

  @override
  String get healthConnectManage => 'Керувати доступом у Health Connect';

  @override
  String get healthConnectOffNote =>
      'Вимкнення зупиняє всі читання й заплановані імпорти. Воно не відкликає дозвіл FocusTrace і нічого не змінює в Health Connect; керуйте цим там. Уже імпортовані тренування залишаються на цьому пристрої, доки ви їх не видалите.';

  @override
  String get healthConnectDeleteImported => 'Видалити імпортовані тренування';

  @override
  String get healthConnectDeleteTitle => 'Видалити імпортовані тренування?';

  @override
  String get healthConnectDeleteBody =>
      'Буде видалено тренування, які FocusTrace скопіював на цей пристрій. У Health Connect і застосунках, що їх записали, нічого не зміниться.';

  @override
  String get healthConnectDelete => 'Видалити';

  @override
  String get healthConnectWorkoutsTitle => 'Імпортовані тренування';

  @override
  String get healthConnectNoWorkouts =>
      'Тренувань ще немає. Перший імпорт охоплює останні 30 днів; давніші тренування не імпортуються.';

  @override
  String healthConnectWorkoutSource(String duration, String app) {
    return '$duration · з $app';
  }

  @override
  String get workoutStrength => 'Силове тренування';

  @override
  String get workoutRunning => 'Біг';

  @override
  String get workoutWalking => 'Ходьба';

  @override
  String get workoutCycling => 'Велоспорт';

  @override
  String get workoutSwimming => 'Плавання';

  @override
  String get workoutYoga => 'Йога';

  @override
  String get workoutOther => 'Тренування';

  @override
  String get settingsClearDataHealth =>
      'Імпорт із Health Connect вимкнеться, а імпортовані тренування буде видалено. У Health Connect нічого не зміниться.';

  @override
  String get preferredUsageTitle => 'Бажаний час використання';

  @override
  String get preferredUsageBody =>
      'Виберіть, скільки часу на день ви хочете проводити в категорії чи застосунку. Нічого не блокується: коли ви наближаєтеся до цього часу і коли досягаєте його, навколо екрана з’являється червона рамка.';

  @override
  String get preferredUsageAddCategory => 'Додати категорію';

  @override
  String get preferredUsageAddApp => 'Додати застосунок';

  @override
  String preferredUsagePerDay(String duration) {
    return '$duration на день';
  }

  @override
  String get preferredUsageRemove => 'Вилучити';

  @override
  String get usageByCategory => 'Використання за категоріями';

  @override
  String get usageCategoryOther => 'Інше';

  @override
  String get usageListShowMore => 'Показати більше';

  @override
  String get onboardingPrivacyPill => 'Ваші дані ніколи не залишають телефон.';

  @override
  String get onboardingThemePicker => 'Оберіть вигляд';

  @override
  String get onboardingTimeTitle => 'Подивіться, куди йде ваш час.';

  @override
  String get onboardingTimeBody =>
      'Отримайте чітку картину того, як ви користуєтеся телефоном.';

  @override
  String get onboardingExample => 'Приклад';

  @override
  String get onboardingToday => 'Сьогодні';

  @override
  String get onboardingScreenTime => 'Екранний час';

  @override
  String get onboardingControlTitle => 'Залишайтеся при керуванні.';

  @override
  String get onboardingControlBody =>
      'Задайте бажаний час для застосунків, що відволікають.';

  @override
  String get onboardingPreferredTime => 'Бажаний час';

  @override
  String get onboardingNudgesTitle => 'М\'які нагадування';

  @override
  String get onboardingNudgesBody =>
      'Легке нагадування, коли ви наближаєтеся до бажаного часу, і сильніше, коли перевищуєте його. Нічого не блокується, якщо ви самі цього не оберете.';

  @override
  String onboardingNudgeLeft(String duration) {
    return 'Залишилося $duration';
  }

  @override
  String onboardingNudgeOver(String duration) {
    return 'Понад на $duration';
  }

  @override
  String get onboardingPermissionsTitle => 'Кілька дозволів';

  @override
  String get onboardingUsageAccessBody =>
      'Бачте, якими застосунками ви користуєтеся і як довго.';

  @override
  String get onboardingOverlayBody =>
      'Показує екран паузи поверх застосунків, які ви обмежуєте.';

  @override
  String get onboardingNotificationsBody => 'Надсилає м\'які нагадування.';

  @override
  String get onboardingRequired => 'Потрібно';

  @override
  String get onboardingForBlocking => 'Для блокування';

  @override
  String get onboardingForNudges => 'Для нагадувань';

  @override
  String get onboardingStaysOnPhone =>
      'Усе залишається на телефоні. Без акаунта, нічого не вивантажується.';

  @override
  String get onboardingSetUpPermissions => 'Налаштувати дозволи';

  @override
  String get onboardingPickAppsTitle => 'Оберіть застосунки';

  @override
  String get onboardingPickAppsBody =>
      'Оберіть застосунки, з якими хочете бути уважнішими.';

  @override
  String get onboardingMostUsedToday => 'Найбільше сьогодні';

  @override
  String get onboardingSetPreferredTime => 'Задати бажаний час';

  @override
  String get onboardingSeeAllApps => 'Усі застосунки';

  @override
  String get onboardingGoalTitle => 'Маленькі кроки.\nСправжній прогрес.';

  @override
  String get onboardingGoalBody => 'Оберіть ціль, щоб почати.';

  @override
  String get onboardingGoalLessScrolling => 'Менше гортання';

  @override
  String get onboardingGoalMoreFocus => 'Більше фокусу';

  @override
  String get onboardingGoalBalance => 'Кращий баланс';

  @override
  String get onboardingSuggestedTitle => 'Пропонуємо вам';

  @override
  String onboardingSuggestedBody(String duration, String first, String second) {
    return 'Нагадування увімкнено · $duration на день для $first і $second';
  }

  @override
  String get onboardingPauseTitle =>
      'Ставити застосунки на паузу, коли перевищую';

  @override
  String get onboardingPauseBody =>
      'Показує екран паузи, щойно вибраний застосунок перевищить свій час.';

  @override
  String get onboardingLetsGo => 'Почнімо';

  @override
  String get stpTitle => 'Звички екранного часу';

  @override
  String get stpSubtitle => 'Ваші цифрові звички з першого погляду.';

  @override
  String get stpThisMonth => 'Цей місяць';

  @override
  String get stpPreviousPeriod => 'Попередній період';

  @override
  String get stpNextPeriod => 'Наступний період';

  @override
  String get stpEmpty => 'За цей період використання не записано.';

  @override
  String get stpTotalsOnly =>
      'За цей період записано лише підсумки, тому хронології немає.';

  @override
  String get stpTapHint => 'Торкніться блоку, щоб побачити деталі.';

  @override
  String get stpTimelineToday => 'Хронологія сьогодні';

  @override
  String get stpTimelineDay => 'Хронологія дня';

  @override
  String get stpTimelineWeek => 'Хронологія тижня';

  @override
  String get stpTimelineMonth => 'Хронологія місяця';

  @override
  String get stpLongestSession => 'Найдовший сеанс';

  @override
  String get stpPeakEntertainment => 'Пік розваг';

  @override
  String get stpNotEnoughData => 'Поки замало даних';

  @override
  String stpPeakTotal(String duration) {
    return '$duration розваг';
  }

  @override
  String stpActiveOf(String active, String elapsed) {
    return 'Активно $active з $elapsed';
  }

  @override
  String get stpZoomActive => 'Активні години';

  @override
  String get stpZoomFullDay => 'Увесь день';

  @override
  String get stpNoRecords => 'Немає записів';

  @override
  String get stpUpcoming => 'Попереду';

  @override
  String get stpSelectDay => 'Торкніться дня, щоб побачити його хронологію.';

  @override
  String get stpApps => 'Застосунки в цьому блоці';

  @override
  String get stpTotalsOnlyShort => 'Лише підсумки';

  @override
  String get breakTitle => 'Перепочиньте';

  @override
  String breakContinuousUse(String duration) {
    return 'Ви користуєтеся телефоном уже $duration без перерви.';
  }

  @override
  String breakMinutes(int minutes) {
    return '$minutes хв';
  }

  @override
  String breakHoursMinutes(int hours, int minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String get breakLengthLabel => 'Тривалість перерви';

  @override
  String get breakStart => 'Почати перерву';

  @override
  String get breakLater => 'Можливо, пізніше';

  @override
  String get breakRunningTitle => 'Гарного відпочинку';

  @override
  String get breakRunningBody =>
      'Можна заблокувати телефон. Таймер продовжить відлік.';

  @override
  String breakTimeLeft(String time) {
    return 'Залишилось $time';
  }

  @override
  String get breakEndEarly => 'Завершити перерву';

  @override
  String get breakDoneTitle => 'З поверненням';

  @override
  String breakDoneAway(int minutes) {
    return 'Під час перерви екран був вимкнений $minutes хв.';
  }

  @override
  String breakDoneTimer(int minutes) {
    return 'Ваш таймер на $minutes хв завершився.';
  }

  @override
  String get breakDone => 'Готово';

  @override
  String get breakSkipNote =>
      'Утримуйте кнопку 2 секунди, щоб пропустити або завершити перерву.';

  @override
  String get settingsDigitalWellbeingSection => 'Цифрове благополуччя';

  @override
  String get settingsPreferredUsageSubtitle =>
      'Нагадування про час використання';

  @override
  String settingsBreakSummary(String interval, String duration) {
    return 'Кожні $interval · перерва $duration';
  }

  @override
  String get settingsBreakDisabled => 'Вимкнено';

  @override
  String get settingsBreakHeroTitle => 'Мить для себе';

  @override
  String get settingsBreakPreview => 'Попередній перегляд перерви';

  @override
  String get settingsBreakSection => 'Зробіть перерву';

  @override
  String get settingsBreakEnable => 'Увімкнути нагадування про перерви';

  @override
  String get settingsBreakEnableSubtitle =>
      'М\'яка пропозиція після тривалого часу в застосунках, за якими ви стежите. Вона з\'являється вдвічі раніше, коли застосунок перевищує бажаний час.';

  @override
  String get settingsBreakRemindAfter => 'Нагадати через';

  @override
  String get settingsBreakDuration => 'Бажана тривалість перерви';

  @override
  String get settingsBreakNotify => 'Сповіщення про кінець перерви';

  @override
  String get settingsBreakNotifySubtitle =>
      'Тихе сповіщення, коли таймер перерви завершиться.';

  @override
  String get settingsBreakNote =>
      'Перерви — лише пропозиції. Їх завжди можна пропустити або завершити раніше, і перерва ніколи не блокує застосунки.';

  @override
  String get settingsBreakNeedsAccess =>
      'Потрібен доступ до даних про використання і дозвіл на показ поверх інших застосунків.';

  @override
  String get breakHoldHint => 'Утримуйте 2 секунди';

  @override
  String get breakLaterUsed =>
      'Ви вже відклали одну перерву. Навіть 2 хвилини допоможуть.';

  @override
  String get settingsBreakOffTitle => 'Вимкнути перерви?';

  @override
  String get settingsBreakOffBody =>
      'Пропозиції перерв припиняться, а поточна перерва завершиться зараз.';

  @override
  String get settingsBreakOffConfirm => 'Вимкнути';

  @override
  String get breakTimeRemaining => 'Залишилося часу';

  @override
  String breakOfMinutes(int minutes) {
    return 'з $minutes хв';
  }

  @override
  String get breakComplete => 'Перерву завершено';

  @override
  String get settingsBreakApps => 'Застосунки під наглядом';

  @override
  String settingsBreakAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count застосунку',
      many: '$count застосунків',
      few: '$count застосунки',
      one: '1 застосунок',
      zero: 'Поки жодного',
    );
    return '$_temp0';
  }

  @override
  String get settingsBreakAppsNone =>
      'Виберіть застосунки або встановіть ліміт, щоб перерви знали, де стежити.';

  @override
  String get settingsBreakAppsSheet =>
      'Застосунки з лімітом або бажаним часом завжди під наглядом. Додайте інші тут.';

  @override
  String get usageTrendDayShort => 'Д';

  @override
  String get usageTrendWeekShort => 'Т';

  @override
  String get usageTrendMonthShort => 'М';

  @override
  String usageTrendIncreaseAboveCap(String period, int percentage) {
    return '$period: використання зросло більш ніж на $percentage%';
  }

  @override
  String get reflectionTitle => 'Щотижнева рефлексія';

  @override
  String get reflectionSubtitle =>
      'Мить, щоб озирнутися, помітити свої відчуття й поставитися до себе з добротою.';

  @override
  String get reflectionRecordedUsage => 'Зафіксований екранний час';

  @override
  String get reflectionQuestion =>
      'Як ти почуваєшся щодо свого екранного часу цього тижня?';

  @override
  String get reflectionCalm => 'Спокій';

  @override
  String get reflectionBalanced => 'Рівновага';

  @override
  String get reflectionOverwhelmed => 'Перевантаження';

  @override
  String get reflectionSave => 'Зберегти рефлексію';

  @override
  String get reflectionSaved => 'Рефлексію збережено';

  @override
  String get checkInBannerTitle => 'Як минув сьогоднішній день?';

  @override
  String get checkInBannerSubtitle => 'Знайдіть хвилинку, щоб поміркувати';

  @override
  String checkInBannerSaved(String mood) {
    return 'Відмічено: $mood';
  }

  @override
  String get checkInTitle => 'Щоденна відмітка';

  @override
  String get checkInSubtitle =>
      'Хвилинка, щоб озирнутися на свій цифровий день.';

  @override
  String get checkInScreenTime => 'Екранний час сьогодні';

  @override
  String get checkInQuestion =>
      'Як ви почувалися зі своїм екранним часом сьогодні?';

  @override
  String get checkInNoteLabel => 'Хочете щось запам\'ятати?';

  @override
  String get checkInNoteHint => 'Думки (необов\'язково)';

  @override
  String get checkInNotNow => 'Не зараз';

  @override
  String get checkInWeekTitle => 'Ваші щоденні відмітки';

  @override
  String get checkInReminderTitle => 'Вечірня відмітка';

  @override
  String get remindersTitle => 'Нагадування';

  @override
  String get remindersOff => 'Вимкнено';

  @override
  String remindersOnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count увімкнено',
      many: '$count увімкнено',
      few: '$count увімкнено',
      one: '1 увімкнено',
    );
    return '$_temp0';
  }

  @override
  String get remindersIntro =>
      'Делікатні сповіщення, лише ті, що ви ввімкнете. Не більше 3 на день.';

  @override
  String get remindersDailySection => 'Щодня';

  @override
  String get remindersMomentSection => 'У моменті';

  @override
  String get remindersQuietSection => 'Тихі години';

  @override
  String get remindersQuietNote =>
      'Жодних нагадувань між часом сну й пробудження, крім «Час сповільнитися» і вашої відмітки.';

  @override
  String get reminderCheckInSubtitle =>
      'Пропускається в дні, коли ви вже відмітилися';

  @override
  String get reminderTime => 'Час';

  @override
  String get reminderUsageUpTitle => 'Більше часу з екраном, ніж зазвичай';

  @override
  String get reminderUsageUpSubtitle =>
      'Порівняно з останніми 7 днями о тій самій порі, і лише якщо на 30 хв більше. Раз на день.';

  @override
  String get reminderUsageUpThreshold => 'Нагадувати від';

  @override
  String get reminderWeeklyTitle => 'Тижнева рефлексія';

  @override
  String get reminderWeeklySubtitle =>
      'У неділю ввечері, якщо ви ще не підбили підсумки';

  @override
  String get reminderScheduleTitle => 'Розклад скоро почнеться';

  @override
  String get reminderScheduleSubtitle =>
      'За 10 хв до початку запланованого блокування';

  @override
  String get reminderReopenTitle => 'Знову та сама програма';

  @override
  String get reminderReopenSubtitle =>
      'Коли ви відкриваєте програму 5 разів за 10 хв';

  @override
  String get reminderWindDownTitle => 'Час сповільнитися';

  @override
  String get reminderWindDownSubtitle =>
      'Після 20 хв із телефоном після часу сну. Раз за ніч.';

  @override
  String get reminderBedtime => 'Час сну';

  @override
  String get reminderWakeUp => 'Пробудження';

  @override
  String blockPaused(String app) {
    return '$app на паузі';
  }

  @override
  String get blockTitle => 'Невелика зміна планів.';

  @override
  String blockUntil(String time) {
    return 'До $time';
  }

  @override
  String get blockGoElsewhere => 'Займіться чимось іншим';

  @override
  String get blockAlternativesSubtitle => 'Ваші вибрані альтернативи';

  @override
  String get blockEditAlternatives => 'Змінити альтернативи';

  @override
  String get blockEmptyAlternatives =>
      'Виберіть кілька застосунків, які ви радше відкрили б, щоб наступного разу вони були на відстані одного дотику.';

  @override
  String get blockChooseApps => 'Вибрати застосунки';

  @override
  String blockPickerHint(int count) {
    return 'Виберіть до $count застосунків, які показуватимуться, коли щось на паузі.';
  }

  @override
  String get blockGoHome => 'На головний екран';

  @override
  String get blockOpenFocusTrace => 'Відкрити FocusTrace';

  @override
  String get blockTagGame => 'Трохи пограти';

  @override
  String get blockTagAudio => 'Трохи послухати';

  @override
  String get blockTagVideo => 'Подивитися щось інше';

  @override
  String get blockTagImage => 'Роззирнутися';

  @override
  String get blockTagSocial => 'Наздогнати новини';

  @override
  String get blockTagNews => 'Трохи почитати';

  @override
  String get blockTagMaps => 'Кудись вибратися';

  @override
  String get blockTagProductivity => 'Щось зробити';

  @override
  String get blockTagOther => 'Відкрити замість';

  @override
  String quickBlockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хвилини',
      many: '$count хвилин',
      few: '$count хвилини',
      one: '$count хвилину',
    );
    return '$_temp0';
  }

  @override
  String quickBlockHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count години',
      many: '$count годин',
      few: '$count години',
      one: '$count годину',
    );
    return '$_temp0';
  }

  @override
  String quickBlockMenuTitle(String app) {
    return 'Заблокувати $app на';
  }

  @override
  String quickBlockLockLabel(String app, String duration) {
    return 'Заблокувати $app на $duration';
  }

  @override
  String get quickBlockHoldHint => 'Утримуйте, щоб вибрати тривалість';

  @override
  String quickBlockDone(String app, String duration) {
    return '$app заблоковано на $duration';
  }

  @override
  String quickBlockAlreadyBlocked(String app, String time) {
    return '$app уже заблоковано до $time';
  }

  @override
  String get reportBreakdown => 'Використання за категоріями';

  @override
  String get reportAll => 'Переглянути всі';

  @override
  String get reportLookBack => 'Час озирнутися назад';

  @override
  String get reportTotalHourly => 'Підсумки за годинами за цей період';

  @override
  String get reportComparison => 'до попереднього періоду · повні дні';

  @override
  String reportPeakLabel(String range) {
    return 'Пік: $range';
  }
}
