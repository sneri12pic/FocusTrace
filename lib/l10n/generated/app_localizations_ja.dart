// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appCategoryAll => 'すべて';

  @override
  String get appCategoryTitle => 'アプリのカテゴリ';

  @override
  String get appCategoryAutomatic => '自動';

  @override
  String get appCategorySave => 'カテゴリを保存';

  @override
  String get appCategorySaveError => 'カテゴリを保存できませんでした。もう一度お試しください。';

  @override
  String get usageDetailsBarChart => '棒グラフ';

  @override
  String get usageDetailsAreaChart => '使用時間の推移';

  @override
  String get usageDetailsChartSaveError => 'グラフの選択を保存できませんでした。もう一度お試しください。';

  @override
  String get appTitle => 'FocusTrace';

  @override
  String get durationLessThanOneMinute => '1分未満';

  @override
  String durationMinutesShort(int minutes) {
    return '$minutes分';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours時間';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get categoryEntertainment => 'エンターテインメント';

  @override
  String get categoryProductivity => '仕事効率化';

  @override
  String get categoryWeb => 'ウェブ';

  @override
  String get categoryCommunication => 'コミュニケーション';

  @override
  String get categorySystem => 'システム';

  @override
  String get categoryActivity => 'アクティビティ';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingGetStarted => 'はじめる';

  @override
  String get onboardingContinue => '続ける';

  @override
  String get onboardingChooseLater => '後で選ぶ';

  @override
  String get onboardingNoAppsToChooseTitle => '選べるアプリがまだありません';

  @override
  String get onboardingNoAppsToChooseBody =>
      'FocusTraceでアプリを表示するには、現在の使用状況データが必要です。設定をスキップし、後で「設定」から制限を追加できます。';

  @override
  String get onboardingNoMatchingAppsTitle => '一致するアプリがありません';

  @override
  String get onboardingNoMatchingAppsBody => '別の検索語をお試しください。';

  @override
  String get onboardingWelcomeTitle => '大切なことに時間を。';

  @override
  String get onboardingWelcomeBody => 'スクリーンタイムを把握して、自分に合った習慣を作りましょう。';

  @override
  String get onboardingNoPermissionsTitle => '許可する項目はありません';

  @override
  String get onboardingNoPermissionsBody => 'これらの権限が必要なのはAndroidだけです。';

  @override
  String get onboardingUsageAccessTitle => '使用状況へのアクセス';

  @override
  String get onboardingOverlayAccessTitle => '他のアプリの上に表示';

  @override
  String get onboardingNotificationsTitle => '通知';

  @override
  String get onboardingSearchApps => 'アプリを検索';

  @override
  String get restrictionsTitle => '制限';

  @override
  String get restrictionsSearchApps => 'アプリを検索';

  @override
  String get restrictionsAddRestriction => '制限を追加';

  @override
  String get restrictionsAddRoutine => '新しいルーティン';

  @override
  String get restrictionsRoutinesTitle => 'ブロックルーティン';

  @override
  String get restrictionsRoutinesEmptyTitle => 'ブロックルーティンはありません';

  @override
  String get restrictionsRoutinesEmptyBody =>
      'アプリをルーティンにまとめ、グループ全体をオンまたはオフにできます。';

  @override
  String get restrictionsIndividualRulesTitle => '個別の制限';

  @override
  String restrictionsRoutineAppCount(int count) {
    return '$count個のアプリ';
  }

  @override
  String get restrictionsDeleteRoutine => 'ルーティンを削除';

  @override
  String get routineEditorNewTitle => '新しいブロックルーティン';

  @override
  String get routineEditorEditTitle => 'ブロックルーティンを編集';

  @override
  String get routineEditorName => 'ルーティン名';

  @override
  String get routineEditorSearchApps => 'アプリを検索';

  @override
  String get routineEditorNoMatchingApps => '一致するアプリはありません';

  @override
  String get routineEditorSave => 'ルーティンを保存';

  @override
  String get routineDailyLimit => '共有の1日上限';

  @override
  String get routineNoDailyLimit => '1日上限なし';

  @override
  String get routineCustomDuration => 'カスタム';

  @override
  String get routineChooseDuration => '1日上限を選択';

  @override
  String get routineNotFound => 'このルーティンは存在しません。';

  @override
  String get routineRename => 'ルーティン名を変更';

  @override
  String get routineAppsTitle => 'アプリ';

  @override
  String get routineAddApp => 'アプリを追加';

  @override
  String routineAppUsage(String duration) {
    return '今日 $duration · 上限に含む';
  }

  @override
  String routineAppUsageExcluded(String duration) {
    return '今日 $duration · 上限から除外';
  }

  @override
  String get routineRemoveApp => 'アプリを削除';

  @override
  String get routineKeepOneApp => 'ルーティンには1つ以上のアプリが必要です。';

  @override
  String routineDeleteConfirmation(String name) {
    return '$nameを削除しますか？この操作は元に戻せません。';
  }

  @override
  String get routineUsageToday => '今日のカウント対象時間';

  @override
  String get routineNoIncludedApps => '上限を有効にするにはアプリを1つ以上含めてください';

  @override
  String get routineLimitReached => '上限に到達 · 対象アプリは午前0時までブロックされます';

  @override
  String get routineActive => '有効';

  @override
  String get routinePaused => '一時停止';

  @override
  String routineUsageOfLimit(String used, String limit) {
    return '$limit中 $used';
  }

  @override
  String routineRemaining(String duration) {
    return '残り $duration';
  }

  @override
  String get routineSetLimit => '上限を設定';

  @override
  String get routineEditLimit => '上限を編集';

  @override
  String get routineRemoveLimit => '上限を削除';

  @override
  String routineUsageOnly(String duration) {
    return '今日 $duration';
  }

  @override
  String get restrictionsPlatformStatusTitle => 'このプラットフォームの状態のみ';

  @override
  String get restrictionsPlatformStatusBody =>
      'ルールは保存され、ここに表示されます。全画面ブロックは現在Androidでのみ動作します。';

  @override
  String get restrictionsEmptyTitle => 'アプリの制限はありません';

  @override
  String get restrictionsEmptyBody => '使用状況バブルまたは現在のリストでアプリを長押しすると、ルールを追加できます。';

  @override
  String get restrictionsNoAppsAvailable =>
      '利用できるアプリはまだありません。使用状況データが取得されたらダッシュボードを開き、ここで検索してください。';

  @override
  String get restrictionsNoMatchingApps => '一致するアプリがありません';

  @override
  String get restrictionsDeleteRule => 'ルールを削除';

  @override
  String get restrictionsUnblockNow => '今すぐブロック解除';

  @override
  String restrictionsBlockedUntil(String time) {
    return '$timeまでブロック';
  }

  @override
  String get restrictionsTemporaryBlockExpired => '一時ブロックは終了しました';

  @override
  String restrictionsDailyLimitStatus(
    String limitDuration,
    String usedDuration,
  ) {
    return '1日の上限 $limitDuration・$usedDuration 使用済み';
  }

  @override
  String restrictionsScheduleStatus(String startTime, String endTime) {
    return 'スケジュール $startTime～$endTime';
  }

  @override
  String get restrictionsOverlayPermissionTitle => 'オーバーレイ権限が必要です';

  @override
  String get restrictionsOverlayPermissionBody =>
      'FocusTraceがブロック画面を表示するには、Androidの「他のアプリの上に表示」権限が必要です。';

  @override
  String get restrictionsOpenOverlaySettings => 'オーバーレイ設定を開く';

  @override
  String get restrictionsRecheck => '再確認';

  @override
  String get restrictionEditorAllowFullScreenTitle => '全画面ブロックを許可しますか？';

  @override
  String get restrictionEditorAllowFullScreenBody =>
      '制限したアプリが開いたときにブロック画面を表示するには、FocusTraceに「他のアプリの上に表示」権限が必要です。';

  @override
  String get restrictionEditorLater => '後で';

  @override
  String get restrictionEditorOpenSettings => '設定を開く';

  @override
  String get restrictionEditorTypeNow => '今すぐ';

  @override
  String get restrictionEditorTypeLimit => '上限';

  @override
  String get restrictionEditorTypeSchedule => 'スケジュール';

  @override
  String get restrictionEditorSaveRule => 'ルールを保存';

  @override
  String get restrictionEditorTomorrow => '明日';

  @override
  String restrictionEditorDailyLimitPerDay(String duration) {
    return '1日あたり $duration';
  }

  @override
  String dashboardDayTracked(String duration) {
    return '記録・$duration';
  }

  @override
  String get dashboardDayToday => '今日';

  @override
  String get dashboardDayYesterday => '昨日';

  @override
  String get dashboardPreviousDayTooltip => '前の日';

  @override
  String get dashboardNextDayTooltip => '次の日';

  @override
  String get navHome => 'ホーム';

  @override
  String get trackingRunsWhileOpen => 'FocusTraceを開いている間のみ追跡します。';

  @override
  String get dashboardStopTracking => '追跡を停止';

  @override
  String get dashboardStartTracking => '追跡を開始';

  @override
  String get dashboardNoUsageToday => '今日は使用記録がありません。';

  @override
  String get dashboardNoUsageDay => 'この日は使用記録がありません。';

  @override
  String get dashboardUsageUnavailableDay => 'この日の使用データは現在利用できません。';

  @override
  String get dashboardAllTimeMostUsedTitle => '最もよく使うアプリ';

  @override
  String get dashboardUnsupportedPlatform =>
      'FocusTrace MVPはAndroidとWindowsに対応しています。その他のプラットフォームは、独立したプラットフォームデータソースを通じて今後追加できます。';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonUnexpectedError => '問題が発生しました。もう一度お試しください。';

  @override
  String get usageBubblesTitle => '使用状況バブル';

  @override
  String get usageBubblesDescription => 'バブルが大きいほど使用時間が長いことを示します';

  @override
  String get usageBubblesCurrentList => '現在のリスト';

  @override
  String usageListShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'すべて表示（他 $count 件）',
    );
    return '$_temp0';
  }

  @override
  String get usageListShowLess => '表示を減らす';

  @override
  String get actionUnblockNow => '今すぐブロック解除';

  @override
  String get actionUnblockNowDescription => '有効なブロックルールを削除';

  @override
  String get actionRestrictApp => 'アプリを制限...';

  @override
  String get actionRestrictAppDescription => '今すぐブロック、上限設定、スケジュール追加';

  @override
  String percentageValue(String percentage) {
    return '$percentage%';
  }

  @override
  String get actionRemoveFromToday => '今日から削除';

  @override
  String get actionRemoveFromTodayDescription => '今日の統計からこのアプリを非表示';

  @override
  String get actionExcludeFromTracking => '追跡から除外';

  @override
  String get actionExcludeFromTrackingDescription => '追跡を停止し、すべての統計から非表示';

  @override
  String excludeAppDialogTitle(String appName) {
    return '$appNameを除外しますか？';
  }

  @override
  String get excludeAppDialogBody => 'このアプリは追跡されず、統計にも表示されなくなります。「設定」から元に戻せます。';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get actionExclude => '除外';

  @override
  String sessionTotal(String duration) {
    return '合計・$duration';
  }

  @override
  String get sessionDetailsUnavailable => 'このプラットフォームではセッションの詳細を利用できません。';

  @override
  String get sessionNoneRecorded => '記録されたセッションはありません。';

  @override
  String get sessionLongestTitle => '最長のセッション';

  @override
  String sessionOngoingLabel(String startTime, String duration) {
    return '$startTime・$duration';
  }

  @override
  String sessionRangeLabel(String startTime, String endTime, String duration) {
    return '$startTime～$endTime・$duration';
  }

  @override
  String get permissionWindowsPrivacyTitle => 'Windowsのプライバシー';

  @override
  String get permissionUsageAccessRequiredTitle => '使用状況へのアクセスが必要です';

  @override
  String get permissionUsageAccessRequiredBody =>
      'FocusTraceがアプリの使用状況を読み取るには、Androidの「使用状況へのアクセス」が必要です。データはこの端末内に保存されます。';

  @override
  String get permissionOpenUsageAccessSettings => '使用状況へのアクセス設定を開く';

  @override
  String get commonRecheck => '再確認';

  @override
  String get trackingWindowsRunning => 'FocusTraceを開いている間、Windowsの追跡が実行されています。';

  @override
  String get trackingWindowsIdle => 'Windowsの追跡はFocusTraceを開いている間のみ実行されます。';

  @override
  String get trackingAndroidUsageAccess =>
      'Androidの使用状況は「使用状況へのアクセス」から読み取られます。';

  @override
  String get trackingUnsupportedPlatform => 'このプラットフォームでは使用状況の追跡にまだ対応していません。';

  @override
  String get trackingError => '追跡中に問題が発生しました。自動的に再試行します。';

  @override
  String get bubbleOpenDetails => '詳細';

  @override
  String bubblePercentageOfToday(String percentage) {
    return '今日の$percentage%';
  }

  @override
  String usageBubbleSemanticsLabel(String appName, String category) {
    return '$appName、$category';
  }

  @override
  String usageBubbleNearLimitSemanticsLabel(String appName, String category) {
    return '$appName、$category、1日の上限にまもなく到達';
  }

  @override
  String summaryLaunchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回起動',
    );
    return '$_temp0';
  }

  @override
  String usageTrendIncrease(String period, int percentage) {
    return '$period: 使用時間が$percentage%増加';
  }

  @override
  String usageTrendDecrease(String period, int percentage) {
    return '$period: 使用時間が$percentage%減少';
  }

  @override
  String usageTrendUnchanged(String period) {
    return '$period: 使用時間に変化なし';
  }

  @override
  String get usageTrendNew => '新規';

  @override
  String usageTrendNewLabel(String period) {
    return '$period: 新しい使用、比較できる以前のデータなし';
  }

  @override
  String get usageTrendNoUsage => '使用なし';

  @override
  String get usageTrendNoData => 'データなし';

  @override
  String usageTrendUnavailable(String period) {
    return '$period: 比較できる履歴が不足しています';
  }

  @override
  String get usageComparePreviousDayToday => '昨日';

  @override
  String get usageComparePreviousDay => '前日';

  @override
  String get usageCompareWeek => '過去7日間';

  @override
  String get usageCompareMonth => '過去30日間';

  @override
  String summaryShareOfTotal(String percentage) {
    return '合計の$percentage%';
  }

  @override
  String get usageDetailsLastSevenDays => '過去7日間';

  @override
  String get usageDetailsTimeTracked => '追跡時間';

  @override
  String get usageDetailsPeriodSevenDays => '7日間';

  @override
  String get usageDetailsPeriodTwoWeeks => '2週間';

  @override
  String get usageDetailsPeriodMonth => '1か月';

  @override
  String get usageDetailsPeriodYear => '1年間';

  @override
  String usageDetailsPeriodTotal(String period, String duration) {
    return '$period: $duration';
  }

  @override
  String usageDetailsMoreThanYesterday(int percentage) {
    return '昨日より$percentage%多い';
  }

  @override
  String usageDetailsLessThanYesterday(int percentage) {
    return '昨日より$percentage%少ない';
  }

  @override
  String get usageDetailsSameAsYesterday => '昨日と同じ';

  @override
  String get usageDetailsNoYesterdayComparison => '昨日との比較はまだありません';

  @override
  String usageDetailsRankLabel(int rank) {
    return '利用時間第$rank位';
  }

  @override
  String usageDetailsRankLead(String duration, String appName) {
    return '$appNameより$duration多い';
  }

  @override
  String usageDetailsDayValue(String date, String duration) {
    return '$date: $duration';
  }

  @override
  String get reportsTitle => 'レポート';

  @override
  String get reportsWeekly => '週';

  @override
  String get reportsMonthly => '月';

  @override
  String get reportsYearly => '年';

  @override
  String get reportsTotalUsage => '合計使用時間';

  @override
  String get reportsDailyAverage => '1日平均';

  @override
  String get reportsActiveDays => '利用日数';

  @override
  String get reportsTimeOfDayTitle => '時間帯別の使用状況';

  @override
  String get reportsHabitTitle => '習慣の傾向';

  @override
  String get reportsPeakTime => '最も活発な時間';

  @override
  String get reportsFirstUse => '平均初回使用時刻';

  @override
  String get reportsFirstApp => '最も多い最初のアプリ';

  @override
  String get reportsConsistency => '初回使用の一貫性';

  @override
  String reportsVariationMinutes(int minutes) {
    return '± $minutes分';
  }

  @override
  String get reportsWakeHeuristic =>
      '初回使用は、4時間以上操作がなく、04:00〜14:00の間に使われた時刻から推定されます。';

  @override
  String get reportsTopApps => '最も使用したアプリ';

  @override
  String get reportsRestrictionsTitle => '制限アクティビティ';

  @override
  String get reportsBlockedAttempts => 'ブロック回数';

  @override
  String get reportsManualUnblocks => '手動解除回数';

  @override
  String get reportsBlocked => 'ブロック';

  @override
  String get reportsUnblocked => '解除';

  @override
  String get reportsEmpty => 'このレポートを作成するためのローカルデータがまだ十分ではありません。';

  @override
  String get reportsScreenTime => 'スクリーンタイム';

  @override
  String get reportsPeakUsage => '利用のピーク';

  @override
  String get reportsNoHourlyData => 'この期間の時間別データはありません。';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsGeneralSection => '一般';

  @override
  String get settingsActivityDataSection => 'アクティビティとデータ';

  @override
  String get settingsSupportSection => 'サポート';

  @override
  String get settingsPrivacyTitle => 'データとプライバシー';

  @override
  String get settingsPrivacyBody =>
      '使用履歴と設定は、バックアップを書き出さない限りこの端末内に保存されます。FocusTrace がそれらをアップロードすることはありません。';

  @override
  String get settingsClearLocalData => 'ローカルデータを削除';

  @override
  String get settingsDataTransferTitle => 'バックアップと復元';

  @override
  String get settingsDataTransferBody =>
      '持ち運べるバックアップを保存するか、別の FocusTrace インストールからデータを復元できます。読み込んだデータは、この端末にあるデータと統合されます。';

  @override
  String get settingsExportData => 'データを書き出す';

  @override
  String get settingsImportData => 'データを読み込む';

  @override
  String get settingsExportSuccess => 'FocusTrace のバックアップを保存しました。';

  @override
  String get settingsImportSuccess => 'FocusTrace のバックアップを読み込みました。';

  @override
  String get settingsImportDialogTitle => 'FocusTrace のデータを読み込みますか？';

  @override
  String get settingsImportDialogBody =>
      'バックアップは既存のローカルデータと統合されます。同じレコードと設定には、読み込んだ値が使用されます。';

  @override
  String get settingsImportDialogDetail =>
      'バックアップに含まれる場合、制限、ブロックルーティン、除外したアプリ、アプリのカテゴリも対象です。この端末のデータは削除されず、同期のサインイン状態も変わりません。';

  @override
  String get settingsLanguageTitle => '言語';

  @override
  String get settingsVibrationTitle => 'バイブレーション';

  @override
  String get settingsVibrationSubtitle => '保存、切り替え、ブロック時に軽く振動します';

  @override
  String get settingsInteractionsSection => '操作のフィードバック';

  @override
  String get settingsNotificationsTitle => '通知';

  @override
  String get settingsNotificationsSubtitle => '制限の警告とリマインダー。端末の設定を開きます。';

  @override
  String get settingsLanguageSystemDefault => 'システムのデフォルト';

  @override
  String get settingsChooseLanguage => '言語を選択';

  @override
  String get settingsThemeTitle => 'テーマ';

  @override
  String get settingsChooseTheme => 'テーマを選択';

  @override
  String get themeMidnight => 'ミッドナイト';

  @override
  String get themePaper => 'ペーパー';

  @override
  String get themePeachRose => 'ピーチローズ';

  @override
  String get themeSage => 'セージ';

  @override
  String get settingsLanguageUpdateError => '言語設定を適用できませんでした。もう一度お試しください。';

  @override
  String get settingsExcludedAppsTitle => '追跡から除外したアプリ';

  @override
  String get settingsExcludedAppsEmpty =>
      '追跡から除外したアプリはありません。ダッシュボードでアプリを長押しすると、ここに追加できます。';

  @override
  String get settingsStopExcluding => '除外を解除';

  @override
  String get settingsWindowsTrackingComingSoon => '近日公開: Windows追跡';

  @override
  String get settingsSendFeedback => 'フィードバックを送信';

  @override
  String get settingsWindowsTrackingInterval => 'Windowsの追跡間隔';

  @override
  String get settingsWindowsIdleTimeout => 'Windowsのアイドルタイムアウト';

  @override
  String get settingsClearDataDialogTitle => 'すべてのローカルデータを削除しますか？';

  @override
  String get settingsClearDataDeletes =>
      'この端末から削除されるもの：利用履歴とレポート、制限とブロックルーティン、除外したアプリ、アプリのカテゴリ、その他の設定。';

  @override
  String get settingsClearDataKeeps =>
      '残るもの：言語の選択。Androidの権限は変更されません。このデータが必要になる可能性がある場合は、先にバックアップを書き出してください。';

  @override
  String get settingsClearDataKeepsSync =>
      'クラウドアカウントと同期済みのデータは削除されません。この端末での同期はオフになります。';

  @override
  String get settingsClearDataDone => 'ローカルデータを削除しました。';

  @override
  String get settingsCancel => 'キャンセル';

  @override
  String get settingsClear => '削除';

  @override
  String get settingsSave => '保存';

  @override
  String secondsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count秒',
    );
    return '$_temp0';
  }

  @override
  String get settingsSyncSection => 'アカウントと同期';

  @override
  String get settingsSyncTitle => 'クラウド同期';

  @override
  String get settingsSyncBody =>
      'サインインすると、1日の利用時間の合計を自分のアカウントにコピーし、別の端末から確認できます。オンにするまでは無効です。';

  @override
  String get settingsSyncEmail => 'メールアドレス';

  @override
  String get settingsSyncPassword => 'パスワード';

  @override
  String get settingsSyncPasswordRequirements =>
      '15～128文字で入力してください。関連のない単語をいくつか組み合わせると、安全で覚えやすいパスフレーズになります。よく使われるパスワードは使用できません。';

  @override
  String get settingsSyncShowPassword => 'パスワードを表示';

  @override
  String get settingsSyncHidePassword => 'パスワードを非表示';

  @override
  String get settingsSyncSignInHeading => 'アカウントにログイン';

  @override
  String get settingsSyncCreateHeading => '同期用アカウントを作成';

  @override
  String get settingsSyncSwitchToCreate => '同期を初めて使う方：アカウントを作成';

  @override
  String get settingsSyncSwitchToSignIn => 'アカウントをお持ちの方：ログイン';

  @override
  String get settingsSyncSignInInstead => 'ログインに切り替える';

  @override
  String get settingsSyncSigningIn => 'ログイン中…';

  @override
  String get settingsSyncCreatingAccount => 'アカウントを作成中…';

  @override
  String get settingsSyncAccountCreated => 'アカウントを作成しました';

  @override
  String settingsSyncSignedInAs(String email) {
    return '$email としてログイン中';
  }

  @override
  String get settingsSyncCreatedNextStep =>
      '同期はまだオフです。この端末の1日ごとの合計をアカウントにコピーするには、同期をオンにしてください。';

  @override
  String get settingsSyncTurnOnSync => '同期をオンにする';

  @override
  String get settingsSyncAccountCreatedSignInRequired =>
      'アカウントは作成されましたが、自動ログインに失敗しました。パスワードを入力し、「ログイン」をタップして続けてください。';

  @override
  String get settingsSyncErrorRegistration =>
      'アカウントを作成できませんでした。メールアドレスとパスワードを確認し、もう一度お試しください。';

  @override
  String get settingsSyncErrorEmailRequired => 'メールアドレスを入力してください。';

  @override
  String get settingsSyncErrorEmailInvalid =>
      'name@example.com のような有効なメールアドレスを入力してください。';

  @override
  String get settingsSyncErrorPasswordRequired => 'パスワードを入力してください。';

  @override
  String settingsSyncErrorPasswordTooShort(int count) {
    return '15文字以上で入力してください（現在$count文字）。';
  }

  @override
  String get settingsSyncErrorPasswordTooLong => '128文字以内で入力してください。';

  @override
  String get settingsSyncErrorPasswordRejected =>
      'このパスワードはよく使われているか、メールアドレスと一致しています。別のパスワードを選んでください。';

  @override
  String get settingsSyncErrorThrottled =>
      'このネットワークからの試行回数が多すぎます。しばらく待ってから、もう一度お試しください。';

  @override
  String get settingsSyncSignIn => 'サインイン';

  @override
  String get settingsSyncCreateAccount => 'アカウントを作成';

  @override
  String get settingsSyncSignOut => 'ログアウト';

  @override
  String get settingsSyncEnabledLabel => 'この端末を同期する';

  @override
  String get settingsSyncEnabledSubtitle =>
      'オフにすると新しいデータの送信を停止します。同期済みのデータは削除されません。';

  @override
  String get settingsSyncNow => '今すぐ同期';

  @override
  String get settingsSyncNeverSynced => '未同期';

  @override
  String get settingsSyncStateSyncing => '同期中...';

  @override
  String get settingsSyncStateSuccess => '同期が完了しました';

  @override
  String get settingsSyncStateError => '同期に失敗しました';

  @override
  String get settingsSyncErrorOffline => '同期サービスに接続できませんでした。接続を確認して再試行してください。';

  @override
  String get settingsSyncErrorCredentials => 'メールアドレスとパスワードが一致するアカウントはありません。';

  @override
  String get settingsSyncErrorEmailTaken => 'そのメールアドレスのアカウントは既に存在します。';

  @override
  String get settingsSyncErrorWeakPassword => 'もっと長く、推測されにくいパスワードを選んでください。';

  @override
  String get settingsSyncErrorSessionExpired => 'セッションが終了しました。もう一度サインインしてください。';

  @override
  String get settingsSyncErrorRefused => '同期サービスがリクエストを拒否しました。';

  @override
  String get settingsSyncErrorUnknown => '問題が発生しました。再試行してください。';

  @override
  String get settingsSyncDeleteAccount => 'アカウントを削除';

  @override
  String get settingsSyncDeleteTitle => 'FocusTrace アカウントを削除しますか？';

  @override
  String get settingsSyncDeleteBody =>
      'FocusTrace のクラウドアカウントと、サーバーに同期されたすべての利用データが完全に削除されます。元に戻すことはできません。\n\nこの端末の利用履歴は残り、同期はオフになります。';

  @override
  String get settingsSyncDeletePassword => '現在のパスワード';

  @override
  String get settingsSyncDeleteConfirm => '完全に削除';

  @override
  String get settingsSyncDeleted => 'FocusTrace アカウントを削除しました。この端末の利用履歴は残っています。';

  @override
  String get settingsSyncRepeatPassword => 'パスワードを再入力';

  @override
  String get settingsSyncShowRepeatPassword => '再入力したパスワードを表示';

  @override
  String get settingsSyncHideRepeatPassword => '再入力したパスワードを非表示';

  @override
  String get settingsSyncErrorPasswordMismatch => 'パスワードが一致しません。';

  @override
  String get settingsSyncDangerZone => '危険な操作';

  @override
  String get settingsSyncDangerZoneBody =>
      'アカウントを削除すると、アカウントとサーバーに同期されたすべての利用データが完全に削除されます。この端末の利用履歴は残ります。';

  @override
  String get settingsSyncDeleteAcknowledge => 'クラウドアカウントが完全に削除されることを理解しました。';

  @override
  String get settingsSyncDeleting => '削除中…';

  @override
  String get settingsSyncErrorWrongPassword =>
      'パスワードが正しくありません。アカウントは削除されていません。';

  @override
  String get settingsPrivacyBodySync =>
      '利用履歴と設定は、バックアップを書き出すかクラウド同期をオンにしない限り、この端末に保存されたままです。';

  @override
  String get usageCalendarTotalThisMonth => '今月の合計';

  @override
  String get usageCalendarAveragePerDay => '1日の平均';

  @override
  String get usageCalendarAppOpens => '起動回数';

  @override
  String get usageCalendarLongestSession => '最長セッション';

  @override
  String get usageCalendarVsLastMonth => '先月比';

  @override
  String get usageCalendarPreviousMonth => '前の月';

  @override
  String get usageCalendarNextMonth => '次の月';

  @override
  String get usageCalendarTotalTime => '合計時間';

  @override
  String get usageCalendarAverageSession => '平均セッション';

  @override
  String get usageCalendarVsDailyAverage => '1日の平均との比較';

  @override
  String get usageCalendarTimeline => '利用タイムライン';

  @override
  String get usageCalendarNoTimeline => 'この日のセッション詳細はありません';

  @override
  String get usageApproximateNote =>
      '≈ おおよその値：FocusTrace の記録開始前の Android の利用状況の概要より';

  @override
  String get usageApproximateTag => '≈ おおよそ';

  @override
  String get onboardingHistoryChecking => '以前の利用状況を確認しています…';

  @override
  String get onboardingHistoryNone => 'この端末には Android が保存した以前の利用状況がありません';

  @override
  String onboardingHistoryFound(String date) {
    return '$date 以降の利用状況が見つかりました';
  }

  @override
  String restrictionsTimeLeft(String duration) {
    return '残り $duration';
  }

  @override
  String get restrictionsLimitReached => '上限に達しました';

  @override
  String get rxWeek => '今週';

  @override
  String get rxTopApps => 'よく使うアプリ';

  @override
  String rxAverage(int days) {
    return '1日の平均 · 記録日数 $days日';
  }

  @override
  String get rxBusiest => 'よく使う時間帯';

  @override
  String rxPeak(String start, String end) {
    return '記録された利用が最も多いのは$start〜$endです。';
  }

  @override
  String get rxNoInsights => '時間帯を提案するための利用記録がまだ不足しています。';

  @override
  String get rxPlanBlock => 'スケジュールを作成';

  @override
  String get rxYourRules => '設定した制限';

  @override
  String get rxLimit => '制限';

  @override
  String get rxEdit => '編集';

  @override
  String rxRestrict(String app) {
    return '$appを制限';
  }

  @override
  String rxAverageApp(String duration) {
    return '平均 $duration / 日';
  }

  @override
  String get rxType => '制限の種類';

  @override
  String get rxDailyLimit => '1日の上限';

  @override
  String get rxBlockNow => '今すぐブロック';

  @override
  String get rxDifficulty => '解除の難しさ';

  @override
  String get rxEasy => '簡単';

  @override
  String get rxModerate => '普通';

  @override
  String get rxHard => '厳しい';

  @override
  String get rxEasyHint => '確認して解除';

  @override
  String get rxModerateHint => '解除まで5分待つ';

  @override
  String get rxHardHint => 'FocusTraceでの早期解除は不可';

  @override
  String get rxProtectionNote => '有効なルールの変更や削除にも適用されます。';

  @override
  String get rxSetLimit => '1日の上限を設定';

  @override
  String get rxSetSchedule => 'スケジュールを設定';

  @override
  String get rxStartBlock => 'ブロック開始';

  @override
  String rxBelowAverage(String duration) {
    return '1日の平均より$duration短い';
  }

  @override
  String get rxRepeat => '繰り返し';

  @override
  String get rxNextDay => '翌日に終了';

  @override
  String rxEndsAt(String time) {
    return '$timeに終了';
  }

  @override
  String get rxHardConfirm =>
      'このルールでアプリをブロックしている間は、FocusTraceで早期解除、ルールの編集、削除はできません。';

  @override
  String get rxConfirm => '確認';

  @override
  String get rxChangeTitle => '制限を変更しますか？';

  @override
  String get rxChangeBody =>
      '簡単なルールはすぐ変更できます。普通のルールは5分待つ必要があります。厳しいルールは現在のブロックが終了するまで変更できません。';

  @override
  String get rxCooldown => '5分の待機を開始しました。終了後に再試行してください。再確認するまでアプリはブロックされたままです。';

  @override
  String get rxHardLocked => '現在のブロックが終了するまでこのルールは変更できません。';

  @override
  String get rxUnavailable => 'この制限を確認できません。使用状況へのアクセスを確認して再試行してください。';

  @override
  String get rxMinutes => '時間（分）';

  @override
  String get rxRetry => '再試行';

  @override
  String get rxScheduleInvalid => '異なる開始・終了時刻と、少なくとも1つの曜日を選んでください。';

  @override
  String get rxNoUsage => 'この期間の利用記録はありません。制限するアプリは選択できます。';

  @override
  String rxNextBlock(String time) {
    return '次回: $time';
  }

  @override
  String rxPerDay(String duration) {
    return '1日 $duration';
  }

  @override
  String rxUntil(String time) {
    return '$time まで';
  }

  @override
  String rxLeftToday(String duration) {
    return '今日の残り $duration';
  }

  @override
  String rxStarts(String time) {
    return '$time に開始';
  }

  @override
  String get rxStartLabel => '開始';

  @override
  String get rxEndLabel => '終了';

  @override
  String get rxHoursField => '時間';

  @override
  String get rxMinutesField => '分';

  @override
  String get rxAdd => '追加';

  @override
  String get rxNoRulesYet => '制限はまだありません。下のアプリを選ぶか、「追加」をタップしてください。';

  @override
  String get rxChooseApps => '制限するアプリを選ぶ';

  @override
  String get rxSearchAll => 'すべてのアプリを検索';

  @override
  String get rxTodayUsage => '今日のここまでの使用時間';

  @override
  String get rxCreate => '作成';

  @override
  String rxSharedLimit(String duration) {
    return '共有の1日の上限 · $duration';
  }

  @override
  String rxMoreApps(String names, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアプリ',
    );
    return '$names + $_temp0';
  }

  @override
  String get rxPaused => '一時停止中';

  @override
  String rxUsed(String duration) {
    return '$duration 使用';
  }

  @override
  String rxLeft(String duration) {
    return '残り $duration';
  }

  @override
  String get rxEveryDay => '毎日';

  @override
  String get rxUnblockAfterWait => '5分待ってからブロック解除';

  @override
  String rxLockedUntil(String time) {
    return '$time までロック中';
  }

  @override
  String get rxEditDuration => '時間を編集';

  @override
  String get rxSaveChanges => '変更を保存';

  @override
  String get rxEasyExplain =>
      '確認すると早めにブロックを解除できます。ブロック中にこのルールを編集・削除するときも確認が必要です。';

  @override
  String get rxModerateExplain =>
      '早めの解除や、ブロック中のルールの編集・削除をすると5分間の待機が始まります。その間アプリはブロックされたままです。待機後にもう一度操作して確認してください。自動では解除されません。';

  @override
  String get rxHardExplain =>
      'このルールがブロック中の間、FocusTraceは早めに解除せず、ブロックが終わるまで編集・削除もできません。ブロック時間外は通常どおり変更できます。';

  @override
  String get rxModerateUnblockBody =>
      '5分間の待機が始まります。終わるまでアプリはブロックされたままです。その後もう一度「ブロック解除」を選んで確認してください。';

  @override
  String get routineLastAppPrompt => 'このルーティンにはアプリが残っていません。ルーティンを削除しますか？';

  @override
  String get routineKeepRoutine => 'ルーティンを残す';

  @override
  String get routineNamePrompt => 'ルーティン名を追加';

  @override
  String get routineEmpty => 'このルーティンにはまだアプリがありません。上限を使うにはアプリを追加してください。';

  @override
  String get routineNoAppsShort => 'アプリはまだありません';

  @override
  String get routinePickerAll => 'すべて';

  @override
  String routinePickerSelectCategory(String category) {
    return '$category をすべて選択';
  }

  @override
  String get routineAddApps => 'アプリを追加';

  @override
  String routineAddSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアプリを追加',
    );
    return '$_temp0';
  }

  @override
  String routineAppLimit(String duration) {
    return 'アプリ上限 $duration';
  }

  @override
  String get routineNoAppLimit => 'アプリ上限なし';

  @override
  String routineAppLimitTitle(String app) {
    return '$app の1日の上限';
  }

  @override
  String get routineAppLimitHint => 'このアプリだけを制限します。使用時間は共有の時間にも含まれます。';

  @override
  String routineReasonShared(String routine) {
    return '$routine：共有の時間を使い切りました';
  }

  @override
  String routineReasonApp(String routine) {
    return '$routine：アプリの上限に達しました';
  }

  @override
  String get reasonDailyAppLimit => 'アプリの1日の上限に達しました';

  @override
  String reasonScheduleUntil(String time) {
    return 'スケジュールにより $time までブロック';
  }

  @override
  String reasonTemporaryUntil(String time) {
    return '$time まで一時ブロック';
  }

  @override
  String routineOpenDetails(String app) {
    return '$app の詳細を開く';
  }

  @override
  String get usageTimelineHint => 'タップまたはなぞると正確な時刻 · 長押しで時間帯を制限';

  @override
  String get rxRangeQuestion => 'この時間帯を制限しますか？';

  @override
  String get rxRangeHint => 'リングをなぞるかタップして終了時刻を変更';

  @override
  String get rxRangeAction => '制限する';

  @override
  String get rxScheduleDialHint => '赤い端をドラッグするか、移動先をタップ';

  @override
  String get healthConnectTitle => 'Health Connect';

  @override
  String get healthConnectSettingsOff => 'オフ · Hevy などのアプリからワークアウトを取り込む';

  @override
  String healthConnectSettingsOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'オン · $count 件のワークアウトを取り込み済み',
      zero: 'オン · まだ取り込んだワークアウトはありません',
    );
    return '$_temp0';
  }

  @override
  String get healthConnectIntro =>
      'Android の Health Connect を通じて、Hevy などのアプリからワークアウトを取り込みます。任意の機能で、初期設定はオフです。記録、制限、ブロックがこれに依存することはありません。';

  @override
  String get healthConnectDataTitle => 'FocusTrace が読み取るもの';

  @override
  String get healthConnectDataBody =>
      'エクササイズセッションのみです。ワークアウトの種類、名前、開始と終了の時刻、記録したアプリを読み取ります。心拍数、ルート、セットなどそれ以外は読み取らず、FocusTrace は Health Connect に何も書き込みません。取り込んだワークアウトはこの端末に保存され、同期でアップロードされることもバックアップに含まれることもありません。';

  @override
  String get healthConnectImportSwitch => 'ワークアウトを取り込む';

  @override
  String get healthConnectAutoImport => '自動で取り込む';

  @override
  String get healthConnectAutoImportBody =>
      '数時間ごとに新しいワークアウトを確認します。各アプリは独自のタイミングで Health Connect と同期するため、表示まで時間がかかることがあります。';

  @override
  String get healthConnectAutoImportUnsupported =>
      '自動取り込みには新しいバージョンの Health Connect が必要です。「今すぐ取り込む」は引き続き使えます。';

  @override
  String get healthConnectAutoImportBlocked =>
      'Health Connect が FocusTrace のバックグラウンドでの読み取りを許可していないため、自動取り込みを実行できません。Health Connect で許可するか、「今すぐ取り込む」を使ってください。';

  @override
  String get healthConnectImportNow => '今すぐ取り込む';

  @override
  String healthConnectLastSuccess(String time) {
    return '最後に成功した取り込み: $time';
  }

  @override
  String get healthConnectNeverImported => 'まだ何も取り込んでいません';

  @override
  String healthConnectOutcomeImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前回の確認: $count 件のワークアウトを追加または更新',
    );
    return '$_temp0';
  }

  @override
  String get healthConnectOutcomeNoNew => '前回の確認: 新しいワークアウトはありません';

  @override
  String get healthConnectOutcomeUnavailable =>
      '前回の確認に失敗: Health Connect を利用できません';

  @override
  String get healthConnectOutcomePermission =>
      '前回の確認に失敗: Health Connect でエクササイズデータへのアクセスがオフになっています';

  @override
  String get healthConnectOutcomeBackground => '前回の自動確認はバックグラウンドで実行できませんでした';

  @override
  String get healthConnectOutcomeFailed => '前回の確認は完了しませんでした。再度試行されます。';

  @override
  String get healthConnectUnavailable =>
      'この端末では Health Connect を利用できません。Android 9 以降が必要です。';

  @override
  String get healthConnectUpdateRequired =>
      '利用するには Google Play から Health Connect をインストールまたは更新してください。';

  @override
  String get healthConnectGetApp => 'Google Play を開く';

  @override
  String get healthConnectRevoked =>
      'FocusTrace はエクササイズデータにアクセスできなくなりました。取り込みを続けるには、もう一度アクセスを許可してください。';

  @override
  String get healthConnectGrantAgain => 'アクセスを許可';

  @override
  String get healthConnectManage => 'Health Connect でアクセスを管理';

  @override
  String get healthConnectOffNote =>
      'オフにすると、すべての読み取りと予定された取り込みが止まります。FocusTrace の権限が取り消されたり Health Connect 内のデータが変わったりはしないので、そちらで管理してください。取り込み済みのワークアウトは、削除するまでこの端末に残ります。';

  @override
  String get healthConnectDeleteImported => '取り込んだワークアウトを削除';

  @override
  String get healthConnectDeleteTitle => '取り込んだワークアウトを削除しますか？';

  @override
  String get healthConnectDeleteBody =>
      'FocusTrace がこの端末にコピーしたワークアウトを削除します。Health Connect や記録したアプリのデータは変わりません。';

  @override
  String get healthConnectDelete => '削除';

  @override
  String get healthConnectWorkoutsTitle => '取り込んだワークアウト';

  @override
  String get healthConnectNoWorkouts =>
      'まだワークアウトはありません。最初の取り込みは過去 30 日分が対象で、それより前のワークアウトは取り込まれません。';

  @override
  String healthConnectWorkoutSource(String duration, String app) {
    return '$duration · $app から';
  }

  @override
  String get workoutStrength => '筋力トレーニング';

  @override
  String get workoutRunning => 'ランニング';

  @override
  String get workoutWalking => 'ウォーキング';

  @override
  String get workoutCycling => 'サイクリング';

  @override
  String get workoutSwimming => '水泳';

  @override
  String get workoutYoga => 'ヨガ';

  @override
  String get workoutOther => 'ワークアウト';

  @override
  String get settingsClearDataHealth =>
      'Health Connect からの取り込みはオフになり、取り込んだワークアウトは削除されます。Health Connect 内のデータは変わりません。';

  @override
  String get preferredUsageTitle => '希望の利用時間';

  @override
  String get preferredUsageBody =>
      'カテゴリやアプリごとに、1日に使いたい時間を選びます。ブロックはされません。その時間に近づいたときと達したときに、画面の周りに赤い枠が表示されます。';

  @override
  String get preferredUsageAddCategory => 'カテゴリを追加';

  @override
  String get preferredUsageAddApp => 'アプリを追加';

  @override
  String preferredUsagePerDay(String duration) {
    return '1日 $duration';
  }

  @override
  String get preferredUsageRemove => '削除';

  @override
  String get usageByCategory => 'カテゴリ別の使用時間';

  @override
  String get usageCategoryOther => 'その他';

  @override
  String get usageListShowMore => 'もっと見る';

  @override
  String get onboardingPrivacyPill => 'データはスマホの外に出ません。';

  @override
  String get onboardingThemePicker => 'テーマを選ぶ';

  @override
  String get onboardingTimeTitle => '時間の使い道を見てみよう。';

  @override
  String get onboardingTimeBody => 'スマホの使い方がひと目でわかります。';

  @override
  String get onboardingExample => '例';

  @override
  String get onboardingToday => '今日';

  @override
  String get onboardingScreenTime => 'スクリーンタイム';

  @override
  String get onboardingControlTitle => '自分でコントロール。';

  @override
  String get onboardingControlBody => '気が散るアプリに希望の使用時間を設定します。';

  @override
  String get onboardingPreferredTime => '希望の使用時間';

  @override
  String get onboardingNudgesTitle => 'やさしい通知';

  @override
  String get onboardingNudgesBody =>
      '希望の時間に近づくと控えめに、超えるとはっきりお知らせします。自分で選ばない限り何もブロックされません。';

  @override
  String onboardingNudgeLeft(String duration) {
    return '残り$duration';
  }

  @override
  String onboardingNudgeOver(String duration) {
    return '$duration超過';
  }

  @override
  String get onboardingPermissionsTitle => 'いくつかの権限';

  @override
  String get onboardingUsageAccessBody => 'どのアプリをどれくらい使っているかがわかります。';

  @override
  String get onboardingOverlayBody => '制限したアプリの上に一時停止画面を表示します。';

  @override
  String get onboardingNotificationsBody => 'やさしいリマインダーを送ります。';

  @override
  String get onboardingRequired => '必須';

  @override
  String get onboardingForBlocking => 'ブロック用';

  @override
  String get onboardingForNudges => '通知用';

  @override
  String get onboardingStaysOnPhone => 'すべてスマホの中に残ります。アカウント不要、アップロードもしません。';

  @override
  String get onboardingSetUpPermissions => '権限を設定';

  @override
  String get onboardingPickAppsTitle => 'アプリを選ぶ';

  @override
  String get onboardingPickAppsBody => '意識して使いたいアプリを選びましょう。';

  @override
  String get onboardingMostUsedToday => '今日よく使ったアプリ';

  @override
  String get onboardingSetPreferredTime => '希望の時間を設定';

  @override
  String get onboardingSeeAllApps => 'すべてのアプリを見る';

  @override
  String get onboardingGoalTitle => '小さな一歩。\n確かな前進。';

  @override
  String get onboardingGoalBody => '最初の目標を選びましょう。';

  @override
  String get onboardingGoalLessScrolling => 'スクロールを減らす';

  @override
  String get onboardingGoalMoreFocus => '集中を高める';

  @override
  String get onboardingGoalBalance => 'バランスを整える';

  @override
  String get onboardingSuggestedTitle => 'おすすめ';

  @override
  String onboardingSuggestedBody(String duration, String first, String second) {
    return '通知オン・$firstと$secondに1日$duration';
  }

  @override
  String get onboardingPauseTitle => '時間を超えたらアプリを一時停止';

  @override
  String get onboardingPauseBody => '選んだアプリが時間を超えると一時停止画面を表示します。';

  @override
  String get onboardingLetsGo => 'はじめよう';

  @override
  String get stpTitle => 'スクリーンタイムのパターン';

  @override
  String get stpSubtitle => 'デジタル習慣がひと目でわかります。';

  @override
  String get stpThisMonth => '今月';

  @override
  String get stpPreviousPeriod => '前の期間';

  @override
  String get stpNextPeriod => '次の期間';

  @override
  String get stpEmpty => 'この期間の使用記録はありません。';

  @override
  String get stpTotalsOnly => 'この期間は合計のみ記録されているため、タイムラインはありません。';

  @override
  String get stpTapHint => 'ブロックをタップすると詳細を表示します。';

  @override
  String get stpTimelineToday => '今日のタイムライン';

  @override
  String get stpTimelineDay => '日別タイムライン';

  @override
  String get stpTimelineWeek => '週間タイムライン';

  @override
  String get stpTimelineMonth => '月間タイムライン';

  @override
  String get stpLongestSession => '最長セッション';

  @override
  String get stpPeakEntertainment => 'エンタメが多い時間帯';

  @override
  String get stpNotEnoughData => 'まだデータが足りません';

  @override
  String stpPeakTotal(String duration) {
    return 'エンタメ $duration';
  }

  @override
  String stpActiveOf(String active, String elapsed) {
    return '使用 $active / $elapsed';
  }

  @override
  String get stpZoomActive => '使用時間帯';

  @override
  String get stpZoomFullDay => '終日';

  @override
  String get stpNoRecords => '記録なし';

  @override
  String get stpUpcoming => 'これから';

  @override
  String get stpSelectDay => '日をタップするとタイムラインを表示します。';

  @override
  String get stpApps => 'このブロックのアプリ';

  @override
  String get stpTotalsOnlyShort => '合計のみ';

  @override
  String get breakTitle => 'ひと息つこう';

  @override
  String breakContinuousUse(String duration) {
    return '休みなく$durationスマホを使っています。';
  }

  @override
  String breakMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String breakHoursMinutes(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get breakLengthLabel => '休憩の長さ';

  @override
  String get breakStart => '休憩を始める';

  @override
  String get breakLater => 'あとで';

  @override
  String get breakRunningTitle => 'ゆっくり休んでね';

  @override
  String get breakRunningBody => '画面をロックしても大丈夫。タイマーは続きます。';

  @override
  String breakTimeLeft(String time) {
    return '残り$time';
  }

  @override
  String get breakEndEarly => '休憩を終える';

  @override
  String get breakDoneTitle => 'おかえりなさい';

  @override
  String breakDoneAway(int minutes) {
    return '休憩中、画面は$minutes分オフでした。';
  }

  @override
  String breakDoneTimer(int minutes) {
    return '$minutes分のタイマーが終わりました。';
  }

  @override
  String get breakDone => '完了';

  @override
  String get breakSkipNote => 'ボタンを2秒長押しすると、休憩をスキップまたは終了できます。';

  @override
  String get settingsDigitalWellbeingSection => 'デジタルウェルビーイング';

  @override
  String get settingsPreferredUsageSubtitle => '利用時間のお知らせ';

  @override
  String settingsBreakSummary(String interval, String duration) {
    return '$intervalごと · $durationの休憩';
  }

  @override
  String get settingsBreakDisabled => 'オフ';

  @override
  String get settingsBreakHeroTitle => '自分のためのひととき';

  @override
  String get settingsBreakPreview => '休憩画面のプレビュー';

  @override
  String get settingsBreakSection => 'ひと休み';

  @override
  String get settingsBreakEnable => '休憩リマインダーを有効にする';

  @override
  String get settingsBreakEnableSubtitle =>
      '見守るアプリを長く使い続けたときに、そっと提案します。アプリが希望の利用時間を超えると、2倍早く提案します。';

  @override
  String get settingsBreakRemindAfter => '通知までの時間';

  @override
  String get settingsBreakDuration => '休憩の長さの設定';

  @override
  String get settingsBreakNotify => '休憩終了の通知';

  @override
  String get settingsBreakNotifySubtitle => '休憩タイマーが終わったときに静かに通知します。';

  @override
  String get settingsBreakNote =>
      '休憩はただの提案です。いつでもスキップや早めの終了ができ、アプリをブロックすることはありません。';

  @override
  String get settingsBreakNeedsAccess => '使用状況へのアクセスと、他のアプリの上に表示する権限が必要です。';

  @override
  String get breakHoldHint => '2秒間長押し';

  @override
  String get breakLaterUsed => '休憩はすでに一度先延ばししました。2分だけでも効果があります。';

  @override
  String get settingsBreakOffTitle => '休憩をオフにしますか？';

  @override
  String get settingsBreakOffBody => '休憩の提案が止まり、進行中の休憩はすぐに終了します。';

  @override
  String get settingsBreakOffConfirm => 'オフにする';

  @override
  String get breakTimeRemaining => '残り時間';

  @override
  String breakOfMinutes(int minutes) {
    return '$minutes分中';
  }

  @override
  String get breakComplete => '休憩完了';

  @override
  String get settingsBreakApps => '見守るアプリ';

  @override
  String settingsBreakAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアプリ',
      zero: 'まだありません',
    );
    return '$_temp0';
  }

  @override
  String get settingsBreakAppsNone => 'アプリを選ぶか制限を設定すると、休憩がどこを見守るかわかります。';

  @override
  String get settingsBreakAppsSheet =>
      '制限や希望の利用時間があるアプリは常に見守られます。ほかのアプリはここで追加できます。';

  @override
  String get usageTrendDayShort => '日';

  @override
  String get usageTrendWeekShort => '週';

  @override
  String get usageTrendMonthShort => '月';

  @override
  String usageTrendIncreaseAboveCap(String period, int percentage) {
    return '$period: 使用時間が$percentage%以上増加';
  }

  @override
  String get reflectionTitle => '今週の振り返り';

  @override
  String get reflectionSubtitle => '少し立ち止まり、振り返り、自分に優しくする時間。';

  @override
  String get reflectionRecordedUsage => '記録されたスクリーンタイム';

  @override
  String get reflectionQuestion => '今週のスクリーンタイムについて、どう感じていますか？';

  @override
  String get reflectionCalm => '穏やか';

  @override
  String get reflectionBalanced => 'バランスが取れている';

  @override
  String get reflectionOverwhelmed => '圧倒されている';

  @override
  String get reflectionSave => '振り返りを保存';

  @override
  String get reflectionSaved => '振り返りを保存しました';

  @override
  String get checkInBannerTitle => '今日はどんな一日でしたか？';

  @override
  String get checkInBannerSubtitle => '少し振り返ってみましょう';

  @override
  String checkInBannerSaved(String mood) {
    return '記録済み: $mood';
  }

  @override
  String get checkInTitle => 'デイリーチェックイン';

  @override
  String get checkInSubtitle => 'デジタルな一日を振り返る、ちょっとしたひととき。';

  @override
  String get checkInScreenTime => '今日のスクリーンタイム';

  @override
  String get checkInQuestion => '今日のスクリーンタイムはどう感じましたか？';

  @override
  String get checkInNoteLabel => '覚えておきたいことはありますか？';

  @override
  String get checkInNoteHint => 'ひとこと（任意）';

  @override
  String get checkInNotNow => '今はしない';

  @override
  String get checkInWeekTitle => '毎日のチェックイン';

  @override
  String get checkInReminderTitle => '夜のチェックイン';

  @override
  String get remindersTitle => 'リマインダー';

  @override
  String get remindersOff => 'オフ';

  @override
  String remindersOnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件オン',
    );
    return '$_temp0';
  }

  @override
  String get remindersIntro => 'オンにしたものだけ、やさしくお知らせします。1日3件まで。';

  @override
  String get remindersDailySection => '毎日';

  @override
  String get remindersMomentSection => 'その場で';

  @override
  String get remindersQuietSection => 'おやすみ時間';

  @override
  String get remindersQuietNote => '就寝から起床まではお知らせしません（おやすみの準備とチェックインを除く）。';

  @override
  String get reminderCheckInSubtitle => 'チェックイン済みの日はお知らせしません';

  @override
  String get reminderTime => '時刻';

  @override
  String get reminderUsageUpTitle => 'いつもより画面時間が長い';

  @override
  String get reminderUsageUpSubtitle => '過去7日間の同じ時刻と比べ、30分以上多いときだけ。1日1回。';

  @override
  String get reminderUsageUpThreshold => 'お知らせの目安';

  @override
  String get reminderWeeklyTitle => '週のふりかえり';

  @override
  String get reminderWeeklySubtitle => '日曜の夕方、まだふりかえっていなければ';

  @override
  String get reminderScheduleTitle => 'スケジュール開始前';

  @override
  String get reminderScheduleSubtitle => '予定のブロックが始まる10分前';

  @override
  String get reminderReopenTitle => '同じアプリを何度も開く';

  @override
  String get reminderReopenSubtitle => '10分間に同じアプリを5回開いたとき';

  @override
  String get reminderWindDownTitle => 'おやすみの準備';

  @override
  String get reminderWindDownSubtitle => '就寝時刻を過ぎて20分スマホを使ったとき。1晩に1回。';

  @override
  String get reminderBedtime => '就寝';

  @override
  String get reminderWakeUp => '起床';

  @override
  String blockPaused(String app) {
    return '$appは一時停止中です';
  }

  @override
  String get blockTitle => 'ちょっと予定変更。';

  @override
  String blockUntil(String time) {
    return '$timeまで';
  }

  @override
  String get blockGoElsewhere => 'ほかのことをしよう';

  @override
  String get blockAlternativesSubtitle => '選んだ代わりのアプリ';

  @override
  String get blockEditAlternatives => '代わりのアプリを編集';

  @override
  String get blockEmptyAlternatives => '代わりに開きたいアプリを選んでおくと、次回はワンタップで開けます。';

  @override
  String get blockChooseApps => 'アプリを選ぶ';

  @override
  String blockPickerHint(int count) {
    return '一時停止中に表示するアプリを$count個まで選べます。';
  }

  @override
  String get blockGoHome => 'ホーム画面へ';

  @override
  String get blockOpenFocusTrace => 'FocusTraceを開く';

  @override
  String get blockTagGame => '少し遊ぶ';

  @override
  String get blockTagAudio => '少し聴く';

  @override
  String get blockTagVideo => 'ほかのものを観る';

  @override
  String get blockTagImage => 'ながめてみる';

  @override
  String get blockTagSocial => '近況をチェック';

  @override
  String get blockTagNews => '少し読む';

  @override
  String get blockTagMaps => '出かけてみる';

  @override
  String get blockTagProductivity => '何か片づける';

  @override
  String get blockTagOther => '代わりに開く';

  @override
  String quickBlockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String quickBlockHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間',
    );
    return '$_temp0';
  }

  @override
  String quickBlockMenuTitle(String app) {
    return '$appをブロックする時間';
  }

  @override
  String quickBlockLockLabel(String app, String duration) {
    return '$appを$durationブロック';
  }

  @override
  String get quickBlockHoldHint => '長押しで時間を選択';

  @override
  String quickBlockDone(String app, String duration) {
    return '$appを$durationブロックしました';
  }

  @override
  String quickBlockAlreadyBlocked(String app, String time) {
    return '$appは$timeまでブロック中です';
  }

  @override
  String get reportBreakdown => '利用の内訳';

  @override
  String get reportAll => 'すべて表示';

  @override
  String get reportLookBack => '振り返りのひととき';

  @override
  String get reportTotalHourly => '期間内の時間帯別合計';

  @override
  String get reportComparison => '前期間比・完了した日のみ';

  @override
  String reportPeakLabel(String range) {
    return 'ピーク: $range';
  }
}
