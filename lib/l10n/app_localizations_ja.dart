// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '日本のICカードリーダー';

  @override
  String get home => 'ホーム';

  @override
  String get history => '利用履歴';

  @override
  String get tools => 'ツール';

  @override
  String get settings => '設定';

  @override
  String get homeTitle => 'ICカードリーダー';

  @override
  String get scanPrompt => 'ICカードを読み取ってください';

  @override
  String get homeNfcHint => 'スマートフォンの背面にカードをかざすと、最近の利用履歴を確認できます。';

  @override
  String get scanCard => 'ICカードを読み取る';

  @override
  String get compareBalances => 'カード残高を比較';

  @override
  String get whereToTap => 'カードをかざす位置は？';

  @override
  String get noReadableHistory => '読み取れる利用履歴がありません';

  @override
  String get noReadableHistoryHint =>
      '表示できる履歴がありませんでした。表示できる情報はカードと記録内容によって異なります。';

  @override
  String get nfcStartRetry => 'NFCを開始できませんでした。カードを離してから、もう一度読み取ってください。';

  @override
  String get notice => 'お知らせ';

  @override
  String get recentHistory => '最近の利用履歴';

  @override
  String get viewAll => 'すべて見る';

  @override
  String get noScannedCard => 'まだカードを読み取っていません。';

  @override
  String get noHistoryFound => 'このカードには表示できる利用履歴がありません。';

  @override
  String get balanceAfterLabel => '利用後残高';

  @override
  String get supportedCards => '対応カード';

  @override
  String get supportedCardsHint => 'Suica・PASMO・ICOCAなど、相互利用に対応した日本の交通系ICカード';

  @override
  String get pitapaLimit => 'PiTaPaのポストペイや一部の取引には対応していない場合があります。';

  @override
  String get localCardData => 'カード情報はこの端末で処理されます';

  @override
  String stationCode(String code) {
    return '駅コード $code';
  }

  @override
  String get entryStationUnknown => '入場記録が見つかりましたが、駅名は特定できませんでした。';

  @override
  String get tripInProgress => '乗車中';

  @override
  String enteredAt(String station) {
    return '$stationで入場しました。';
  }

  @override
  String get newVersion => 'アップデートがあります';

  @override
  String get newVersionHint => '最新の機能と改善をご利用いただけます。';

  @override
  String get opening => '開いています';

  @override
  String get update => '更新';

  @override
  String get cancelScan => '読み取りを中止';

  @override
  String get scanTitle => 'カードの読み取り';

  @override
  String get holdTransitCard => '交通系ICカードをかざしてください';

  @override
  String get holdCardStill => 'カードをかざしたまま動かさないでください';

  @override
  String get scanWaitHint => '読み取りが終わるまで、端末背面のNFCアンテナにカードを1枚だけかざしてください。';

  @override
  String get scanTimeElapsed => '読み取りの経過時間';

  @override
  String scanTimeLeft(int seconds) {
    return '残り時間：$seconds秒';
  }

  @override
  String get retryWithoutClosing => '読み取れない場合は、アプリを閉じずにやり直せます。';

  @override
  String get scanComplete => '読み取り完了';

  @override
  String get cardRead => 'カードを読み取りました';

  @override
  String brandCardRead(String brand) {
    return '$brandを読み取りました';
  }

  @override
  String get blocksRead => '読み取ったブロック数';

  @override
  String get decodedRecords => '解析した記録数';

  @override
  String get needsReview => '要確認';

  @override
  String get someDataUnconfirmed => '一部の情報を表示できません';

  @override
  String get someDataUnconfirmedHint =>
      'カードの記録は読み取れましたが、一部の駅名や取引内容は判別できませんでした。';

  @override
  String get historyOnDevice => '読み取った履歴はこの端末に表示されます';

  @override
  String get idmNotStored => 'カードの生のIDmは保存も表示もしません。';

  @override
  String get viewHistory => '利用履歴を見る';

  @override
  String get scanAgain => 'もう一度読み取る';

  @override
  String get unavailableAmount => '確認できません';

  @override
  String get unknownBus => 'バス事業者不明';

  @override
  String get refund => '払い戻し';

  @override
  String get adjustment => '精算';

  @override
  String get unknownTransaction => '取引種別不明';

  @override
  String get stationUnavailable => '駅不明';

  @override
  String get nfcSettingsError => 'NFC設定を開けませんでした。端末の設定でNFCをご確認ください。';

  @override
  String get sessionCleared => '今回の読み取り履歴を消去しました。';

  @override
  String get updateStartError => '更新を開始できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get checkingNfc => 'NFCを確認中';

  @override
  String get nfcOn => 'NFCはオンです';

  @override
  String get turnNfcOn => 'NFCをオンにしてください';

  @override
  String get nfcUnsupported => 'この端末はNFC読み取りに対応していません';

  @override
  String get nfcUnknown => 'NFCの状態を確認できませんでした';

  @override
  String get openNfcSettings => 'NFC設定を開く';

  @override
  String get checkAgain => '再確認';

  @override
  String get couldNotStartNfc => 'NFCを開始できませんでした';

  @override
  String get nfcUnsupportedHint => 'NFC-F（FeliCa）対応のAndroid端末をご使用ください。';

  @override
  String get nfcEnabledHint =>
      'NFCがオンになっていることをご確認ください。Samsung端末でNFCモードを選択できる場合は、標準モードでお試しください。';

  @override
  String get checkCardSupport => 'カードが対応しているか確認する';

  @override
  String get checkCardSupportHint =>
      'Suica・PASMO・ICOCAなどの対応カードを1枚ずつ読み取ってください。端末はNFC-F（FeliCa）に対応している必要があります。';

  @override
  String get scanTimedOut => '読み取りがタイムアウトしました';

  @override
  String get scanTimedOutHint =>
      '財布からカードを取り出し、端末背面で位置を少しずつ変えてお試しください。カードの種類や端末のNFC-F対応状況によっては読み取れません。';

  @override
  String get cardConnectionLost => 'カードとの通信が途切れました';

  @override
  String get cardConnectionLostHint =>
      '読み取りが終わるまで、NFCアンテナにカードを1枚だけかざし、動かさないでください。';

  @override
  String get couldNotReadCard => 'カードを読み取れませんでした';

  @override
  String get couldNotReadCardHint =>
      'もう一度読み取ってください。このエラーでカードや残高が破損したわけではありません。';

  @override
  String get scanFailed => '読み取りを完了できませんでした';

  @override
  String get scanFailedHint =>
      'カードをいったん離し、もう一度お試しください。繰り返し失敗する場合はNFCの設定と対応カードをご確認ください。';

  @override
  String get scanHelp => '読み取りのヘルプ';

  @override
  String get dismissNotice => 'お知らせを閉じる';

  @override
  String get howToScan => 'カードの読み取り方';

  @override
  String get closeHelp => 'ヘルプを閉じる';

  @override
  String get holdOneCard => '端末の背面に交通系ICカードを1枚かざしてください。';

  @override
  String get prepareOneCard => 'カードを1枚用意する';

  @override
  String get prepareOneCardHint =>
      '財布から物理カードを1枚取り出してください。Samsung端末でNFCモードを選択できる場合は、標準モードになっているか確認してください。';

  @override
  String get tapScanHold => '読み取りを開始してカードをかざす';

  @override
  String get tapScanHoldHint =>
      '読み取り画面が開いたら、端末背面のNFCアンテナにカードをかざしてください。アンテナの位置は機種によって異なります。';

  @override
  String get waitForScan => '読み取りが終わるまでカードを動かさない';

  @override
  String get waitForScanHint =>
      '反応がない場合は、カードの位置を少しずらすか、厚いケースや金属製のアクセサリーを外してお試しください。';

  @override
  String get deviceRequirements => '対応端末';

  @override
  String get felicaRequired =>
      'NFC-F（FeliCa）対応端末が必要です。NFCをオンにしても、すべての端末で使えるわけではありません。';

  @override
  String get readOnlyPhysicalCard =>
      'この手順は物理カード用です。アプリでチャージしたり、カード内の記録を変更したりすることはできません。';

  @override
  String get close => '閉じる';

  @override
  String get placementSemantics => 'スマートフォンの背面に交通系ICカードを1枚かざす例';

  @override
  String get nfcPlacementVaries => 'NFCアンテナの位置は機種によって異なります';

  @override
  String get noMatchingHistory => 'この条件に一致する利用履歴はありません。';

  @override
  String get unknownTotalExplanation => '種別を特定できない取引は合計に含めません。';

  @override
  String get topUpTotalExplanation => '確認できたチャージのみを集計します。支出には含めません。';

  @override
  String get spendingTotalExplanation => 'チャージ・特殊な取引・金額を確認できない記録は除外します。';

  @override
  String unknownRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の不明な記録',
    );
    return '$_temp0';
  }

  @override
  String get noTopUpTotal => '集計できるチャージはありません';

  @override
  String get noSpendingTotal => '集計できる支出はありません';

  @override
  String totalCount(int included, int excluded) {
    return '集計対象：$included件 · 対象外：$excluded件';
  }

  @override
  String recentTotalHint(String explanation) {
    return '合計はカードから読み取った最近の記録のみが対象です。\n$explanation';
  }

  @override
  String get currentBalance => '現在のカード残高';

  @override
  String currentBrandBalance(String brand) {
    return '$brandの現在の残高';
  }

  @override
  String get balanceAfterScan => '読み取り後に表示';

  @override
  String get initialBalanceBasis => '初期残高の記録に基づく';

  @override
  String get latestBalanceBasis => '最新の記録に基づく';

  @override
  String get noDisplayableHistory => 'このカードには表示できる利用履歴がありません';

  @override
  String get noHistoryYet => '利用履歴はまだありません';

  @override
  String get initialBalanceOnly => '初期残高のみ確認できました。';

  @override
  String get scanFromHome => 'ホームからICカードを読み取ってください。';

  @override
  String balanceValue(String amount) {
    return '残高 $amount';
  }

  @override
  String get historyDetail => '利用履歴の詳細';

  @override
  String get boarding => '乗車';

  @override
  String get alighting => '降車';

  @override
  String balanceAfterValue(String amount) {
    return '利用後残高：$amount';
  }

  @override
  String get cantCalculateAmount => '金額を確認できません';

  @override
  String get icaZeroAmount => 'このICaの記録は¥0で保存されているため、利用額は表示しません。';

  @override
  String get multipleStationCandidates => '該当する駅が複数あります';

  @override
  String get stationInfoNeedsReview => '一部の駅を特定できませんでした';

  @override
  String get multipleStationHint => '該当する駅を1つに絞れませんでした。下の報告ボタンから正しい駅をお知らせください。';

  @override
  String get stationInfoNeedsReviewHint =>
      '一部の駅名を特定できませんでした。下の報告ボタンから正しい駅名をお知らせください。';

  @override
  String get details => '詳細';

  @override
  String get transactionType => '取引種別';

  @override
  String get boardingStation => '乗車駅';

  @override
  String get alightingStation => '降車駅';

  @override
  String get busOperator => 'バス事業者';

  @override
  String get paymentMethod => '支払い方法';

  @override
  String get combinedCash => '一部を現金で支払い';

  @override
  String get transactionTime => '利用時刻';

  @override
  String get topUpMethod => 'チャージ方法';

  @override
  String get topUpLocation => 'チャージ場所';

  @override
  String get processingLocation => '処理場所';

  @override
  String get processingDetail => '処理内容';

  @override
  String get unknown => '不明';

  @override
  String get balance => '残高';

  @override
  String get reportTransaction => 'この利用履歴の問題を報告';

  @override
  String get stationNotRegistered => 'データベースに未登録の駅';

  @override
  String get spendingTotal => '支出合計';

  @override
  String get topUpTotal => 'チャージ合計';

  @override
  String get unknownRecords => '不明な記録';

  @override
  String get all => 'すべて';

  @override
  String get transport => '交通';

  @override
  String get purchases => '買い物';

  @override
  String get topUp => 'チャージ';

  @override
  String get unconfirmed => '不明';

  @override
  String get checkAmount => '金額を要確認';

  @override
  String get oldestRecord => 'カード内で最も古い記録です。それ以前の残高がないため、金額を計算できません。';

  @override
  String get noDecrease => '残高が減っていません。チャージや払い戻しの可能性があるため、支出として表示しません。';

  @override
  String get notEnoughBalances => '金額の計算に必要な残高の記録が不足しています。';

  @override
  String get unknownTransactionSummary => '取引種別不明';

  @override
  String get busOrTram => 'バス・路面電車の利用';

  @override
  String get railRide => '鉄道の利用';

  @override
  String get busRide => 'バスの利用';

  @override
  String get purchase => '買い物';

  @override
  String get gateWindow => '改札窓口での処理';

  @override
  String get unknownType => '種別不明';

  @override
  String get ticketMachine => '券売機';

  @override
  String get stationGateTerminal => '改札端末';

  @override
  String get stationTerminal => '駅の端末';

  @override
  String get mobile => 'モバイル';

  @override
  String get mobileBenefit => 'モバイル特典';

  @override
  String get storeTerminal => '店舗の端末';

  @override
  String get ticketMachineTopUp => '券売機でチャージ';

  @override
  String ticketMachineTopUpAt(String station) {
    return '券売機でチャージ · $station';
  }

  @override
  String get gateTerminalTopUp => '改札端末でチャージ';

  @override
  String topUpAt(String station) {
    return 'チャージ · $station';
  }

  @override
  String get stationTerminalTopUp => '駅の端末でチャージ';

  @override
  String get mobileBenefitTopUp => 'モバイル特典でチャージ';

  @override
  String get mobileTopUp => 'モバイルでチャージ';

  @override
  String get storeTopUp => '店舗でチャージ';

  @override
  String get cardTopUp => 'カードにチャージ';

  @override
  String get unknownBusOperator => 'バス事業者不明';

  @override
  String get purchaseWithCash => '買い物 · 一部を現金で支払い';

  @override
  String gateWindowAt(String station) {
    return '改札窓口での処理 · $station';
  }

  @override
  String get displaySettings => '表示';

  @override
  String get theme => 'テーマ';

  @override
  String get system => 'システム';

  @override
  String get light => 'ライト';

  @override
  String get dark => 'ダーク';

  @override
  String get stationNames => '駅名の表示';

  @override
  String get stationNamesHint => '確認できた駅は韓国語で表示します。';

  @override
  String get stationFallbackHint => '確認済みの表記がない場合は日本語の駅名を表示します。';

  @override
  String get japanese => '日本語';

  @override
  String get korean => '韓国語';

  @override
  String get english => '英語';

  @override
  String get both => '韓国語＋日本語';

  @override
  String get appLanguage => 'アプリの言語';

  @override
  String get deviceLanguage => '端末の言語';

  @override
  String get appInfo => 'アプリ情報';

  @override
  String get appVersion => 'アプリのバージョン';

  @override
  String get dataSources => 'データの出典と運賃の計算条件';

  @override
  String get dataSourcesHint => '交通パスの運賃データ・ライセンス・計算範囲';

  @override
  String get appUpdate => 'アプリの更新';

  @override
  String get openSource => 'オープンソースライセンス';

  @override
  String get privacyData => 'プライバシーとデータ';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get privacyPolicyHint => 'NFCと報告データの取り扱い';

  @override
  String get clearCurrentHistory => '今回の利用履歴を消去';

  @override
  String get nothingToClear => '消去できる利用履歴はありません。';

  @override
  String transactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の利用履歴',
    );
    return '$_temp0';
  }

  @override
  String get support => 'サポート';

  @override
  String get cardSupport => 'カード読み取りのお問い合わせ';

  @override
  String get cardSupportHint => '読み取りやカードの判別に関する問題を報告';

  @override
  String get developerTools => '開発者向けツール';

  @override
  String get cardDiagnostics => 'カードブランド診断';

  @override
  String get cardDiagnosticsHint => 'ブランドを選択または入力し、メタデータを確認します';

  @override
  String get japanIcCards => '相互利用に対応した日本の交通系ICカード';

  @override
  String get checkingUpdates => '更新を確認中…';

  @override
  String get automaticUpdateCheck => 'アプリを開いたときに更新を確認します。';

  @override
  String get appUpToDate => '最新版を使用しています。';

  @override
  String get updateShownOnHome => '新しいバージョンはホームに表示されます。';

  @override
  String get updateStatusUnavailable => '現在、更新を確認できません。';

  @override
  String get clearHistoryQuestion => '今回の利用履歴を消去しますか？';

  @override
  String get clearHistoryHint => '今回読み取った利用履歴と元の記録を消去します。';

  @override
  String get physicalCardUnchanged => 'カード内のデータは変更されません。';

  @override
  String get clearHistory => '履歴を消去';

  @override
  String get cancel => 'キャンセル';

  @override
  String get comparePasses => '交通パスを比較';

  @override
  String get comparePassesHint => 'パスの価格と運賃の目安を比較';

  @override
  String get contactlessRoutes => 'タッチ決済対応路線';

  @override
  String get contactlessRoutesHint => '事業者・路線別にタッチ決済での乗車に対応しているか確認';

  @override
  String get findLockers => 'コインロッカーを探す';

  @override
  String get findLockersHint => '主要駅や空港のロッカーを検索';

  @override
  String get comparisonUnavailable => 'この読み取り方法ではカードを比較できません。';

  @override
  String comparisonUpdated(String card) {
    return '$cardの残高を更新しました。';
  }

  @override
  String comparisonAdded(String card) {
    return '$cardを追加しました。';
  }

  @override
  String get checkNfcSettings => '端末の設定でNFCをご確認ください。';

  @override
  String get scanStillEnding => '読み取りを終了しています。しばらくしてからお試しください。';

  @override
  String get renameCard => 'カード名を変更';

  @override
  String get cardName => 'カード名';

  @override
  String get enterCardName => '名前を入力してください。';

  @override
  String get saveName => '保存';

  @override
  String get comparisonHelpHint =>
      'カードは1枚ずつ、最大10枚まで読み取れます。カードをタップすると利用履歴を表示します。\n\n残高は最後に読み取ったときの情報で、自動更新されません。更新するには同じカードを再度読み取ってください。\n\n比較画面を離れるかアプリを終了すると比較データは消去されます。ホームに表示される利用履歴は変わりません。';

  @override
  String get exitComparison => '比較を終了';

  @override
  String get comparisonHelp => '残高比較のヘルプ';

  @override
  String comparingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚を比較中',
    );
    return '$_temp0';
  }

  @override
  String get deleteAll => 'すべて消去';

  @override
  String get tapCardHistory => 'カードをタップすると利用履歴を表示します。';

  @override
  String get addCardsToCompare => '比較するカードを追加';

  @override
  String get scanOneAtATime => 'カードを1枚ずつ読み取ってください。';

  @override
  String cardMenu(String card) {
    return '$cardのメニュー';
  }

  @override
  String get rename => '名前を変更';

  @override
  String get delete => '削除';

  @override
  String get addCard => 'カードを追加';

  @override
  String get comparisonLimit => '最大10枚まで比較できます。再読み取りは各カードのメニューから行えます。';

  @override
  String checkedAt(String date) {
    return '読み取り：$date';
  }

  @override
  String get exitComparisonQuestion => '残高の比較を終了しますか？';

  @override
  String get exitComparisonHint => '比較中のカード情報と利用履歴は保存されず、画面を離れると消去されます。';

  @override
  String get exit => '終了';

  @override
  String get clearComparisonQuestion => '比較リストを消去しますか？';

  @override
  String get clearComparisonHint => '比較中のカードとその利用履歴をリストから消去します。';

  @override
  String get balancesUnchanged => 'カード本体の残高は変わりません。';

  @override
  String get mapOffline => '通信状況を確認し、地図を再読み込みしてください。';

  @override
  String get mapStationsUnavailable => '駅の位置を特定できなかったため、地図を表示できません。';

  @override
  String get mapConfigUnavailable => 'この端末では地図が設定されていません。上の駅情報をご覧ください。';

  @override
  String get mapPreparationFailed => '地図を読み込めませんでした。しばらくしてからお試しください。';

  @override
  String get stationLocations => '駅の位置';

  @override
  String get mapLegend => '青：乗車 · 赤：降車';

  @override
  String get mapCandidates => '駅グループや区間の位置候補';

  @override
  String get mapLoading => '地図を読み込み中…';

  @override
  String get refreshMap => '地図を更新';

  @override
  String get mapAttribution => '駅の座標：Wikidata（CC0）';

  @override
  String mapBoth(String station) {
    return '乗車・降車 · $station';
  }

  @override
  String mapBoarding(String station) {
    return '乗車 · $station';
  }

  @override
  String mapAlighting(String station) {
    return '降車 · $station';
  }

  @override
  String mapCandidateRole(String role) {
    return '$role地点の候補';
  }

  @override
  String get comparisonUnidentified => 'カードを特定できませんでした。もう一度読み取ってください。';

  @override
  String get comparisonBalanceUnavailable => '残高を読み取れませんでした。もう一度読み取ってください。';

  @override
  String get comparisonDifferentCard => '別のカードです。元のカードをもう一度読み取ってください。';

  @override
  String get comparisonAtLimit => '比較できるのは最大10枚です。';

  @override
  String defaultCardName(String number) {
    return 'カード$number';
  }

  @override
  String get reportTitle => '問題を報告';

  @override
  String get reportQuestion => 'どの情報に問題がありますか？';

  @override
  String get reportChooseClosest => '最も近い項目を1つ選んでください。';

  @override
  String get reportStationIssue => '駅情報が表示されない・間違っている';

  @override
  String get reportKoreanNameIssue => '駅名の韓国語表記を追加してほしい';

  @override
  String get reportBusIssue => 'バス事業者が表示されない・間違っている';

  @override
  String get reportTypeIssue => '取引種別が間違っている';

  @override
  String get reportAmountIssue => '金額や残高が間違っている';

  @override
  String get reportOther => 'その他';

  @override
  String get reportNext => '次へ';

  @override
  String get reportWhichKoreanStation => 'どの駅の韓国語表記を追加しますか？';

  @override
  String get reportWhichStation => 'どの駅の情報ですか？';

  @override
  String get reportChooseStations => '乗車駅または降車駅を選択してください';

  @override
  String get reportCorrectBoarding => '正しい乗車駅';

  @override
  String get reportCorrectAlighting => '正しい降車駅';

  @override
  String get reportCorrectType => '正しい取引種別';

  @override
  String get reportChooseType => '種別を選択';

  @override
  String get reportCustomType => '取引種別を直接入力';

  @override
  String get reportTicketExample => '例：乗車券の購入';

  @override
  String get reportTransactionType => '取引種別';

  @override
  String get reportKoreanBoarding => '乗車駅の韓国語表記';

  @override
  String get reportKoreanAlighting => '降車駅の韓国語表記';

  @override
  String get reportOptionalDetails => '補足（任意）';

  @override
  String get reportDetailsHint => '補足があれば入力してください。個人情報は記入しないでください。';

  @override
  String get reportBack => '戻る';

  @override
  String get reportReview => '確認に進む';

  @override
  String get reportReviewTitle => '送信前の確認';

  @override
  String get reportIssueType => '報告の種類';

  @override
  String get reportAffectedStation => '対象の駅情報';

  @override
  String get reportNotSelected => '未選択';

  @override
  String get reportSuggestedType => '提案する取引種別';

  @override
  String get reportActualBus => '実際のバス事業者名';

  @override
  String get reportBusArea => '運行する都市・地域';

  @override
  String get reportSuggestedKoreanBoarding => '提案する乗車駅の韓国語表記';

  @override
  String get reportNoInput => '入力なし';

  @override
  String get reportParsedBoardingLine => '読み取りで判別した乗車路線';

  @override
  String get reportSuggestedKoreanAlighting => '提案する降車駅の韓国語表記';

  @override
  String get reportParsedAlightingLine => '読み取りで判別した降車路線';

  @override
  String get reportSelectedRecord => '選択した記録';

  @override
  String get reportTypeAmount => '種別／金額';

  @override
  String get reportUsageDate => '利用日';

  @override
  String get reportAnonymousRecord => '匿名化された元の記録';

  @override
  String get reportPrivacy => 'プライバシー保護';

  @override
  String get reportRecordPrivacy =>
      'カードのIDmは含めません。選んだ利用履歴1件と、入力した駅・都市・路線、バス事業者・運行地域または取引種別、報告内容のみを送信対象とします。';

  @override
  String get reportSendConsent => '上記の情報の送信に同意します。';

  @override
  String get reportSendFailedTitle => '報告を送信できませんでした';

  @override
  String get reportSendAnonymous => '匿名で報告する';

  @override
  String get reportUnexpectedError => '予期しないエラーが発生しました。しばらくしてから再度お試しください。';

  @override
  String get reportStationRequired => '対象の駅を選んでください。';

  @override
  String get reportTypeRequired => '正しい取引種別を選んでください。';

  @override
  String get reportCorrectStationInfo => '正しい駅情報';

  @override
  String get reportBusInfo => 'バス事業者の情報';

  @override
  String get reportSuggestKorean => '駅名の韓国語表記を提案';

  @override
  String get reportDetails => '補足';

  @override
  String get reportStationGuide => '駅名と都市・地域を入力してください。路線名はわかる場合だけ入力してください。';

  @override
  String get reportTypeGuide => '一覧から選ぶか、該当する種別がなければ直接入力してください。';

  @override
  String get reportBusGuide => '実際のバス事業者名と、運行する都市・地域を入力してください。';

  @override
  String get reportKoreanGuide =>
      '乗車駅・降車駅のうち対象となる駅を選んでください。韓国語表記はわかる場合だけ入力してください。';

  @override
  String get reportGeneralGuide => 'ご存じの情報をお知らせいただけると、記録の解析精度の向上に役立ちます。';

  @override
  String get reportNoCustomInput => '直接入力なし';

  @override
  String get reportStationName => '駅名';

  @override
  String get reportCity => '都市・地域';

  @override
  String get reportOptionalLine => '路線名（任意）';

  @override
  String get reportKoreanName => '韓国語表記';

  @override
  String get reportKoreanExample => '例：시부야（不明な場合は入力不要）';

  @override
  String get reportBusOperator => 'バス事業者名';

  @override
  String get reportSelectKoreanStation => '韓国語表記を追加する駅を選んでください。';

  @override
  String get reportSelectIncorrectStation => '表示されない、または情報が間違っている駅を選んでください。';

  @override
  String get reportSelectCorrectType => '正しい取引種別を選択';

  @override
  String get reportCustomTypeGuide => '一覧にない種別は直接入力できます。';

  @override
  String get reportBoarding => '乗車駅';

  @override
  String get reportAlighting => '降車駅';

  @override
  String get reportBothStations => '乗車駅と降車駅の両方';

  @override
  String get reportRail => '鉄道の利用';

  @override
  String get reportBus => 'バスの利用';

  @override
  String get reportPurchase => '買い物';

  @override
  String get reportCharge => 'チャージ';

  @override
  String get reportGateWindow => '改札・窓口での処理';

  @override
  String get reportRefund => '払い戻し';

  @override
  String get reportAdjustment => '精算';

  @override
  String get reportCustomOption => '一覧にない／直接入力';

  @override
  String get reportSelectedHistory => '選択した利用履歴';

  @override
  String get reportUnknownBus => 'バス事業者不明';

  @override
  String get reportUnknownType => '取引種別不明';

  @override
  String get reportAmountUnavailable => '計算できません';

  @override
  String get reportNeedsReview => '要確認';

  @override
  String get reportDiagnosticsUnsupported => 'この読み取り方法はカード診断に対応していません。';

  @override
  String get reportScanPrompt => '端末背面のNFCアンテナにカードを1枚かざしてください。';

  @override
  String get reportDiagnosticsReady => '診断情報を確認しました。まだサーバーに送信していません。';

  @override
  String get reportDiagnosticsCancelled => '診断を中止しました。';

  @override
  String get reportEnableNfc => 'NFCをオンにして、もう一度お試しください。';

  @override
  String get reportDiagnosticsTimeout => '読み取りがタイムアウトしました。もう一度診断してください。';

  @override
  String get reportMetadataFailed =>
      'メタデータを読み取れませんでした。最小限のエラーコードと説明だけでも送信できます。';

  @override
  String get reportDiagnosticsFailed => '診断を完了できませんでした。もう一度お試しください。';

  @override
  String get reportViewPayload => '送信するすべての項目を見る';

  @override
  String get reportPayloadNotice => '以下の内容のみを送信します。この画面を開くだけでは送信されません。';

  @override
  String get reportClose => '閉じる';

  @override
  String get reportSupportReceived => 'お問い合わせを受け付けました';

  @override
  String get reportSupportPrivacy => 'カードのIDm・残高・利用履歴は送信されていません。';

  @override
  String get reportConnectionRetry => '送信できませんでした。通信状況を確認してもう一度お試しください。';

  @override
  String get reportCardSupport => 'カード読み取りのお問い合わせ';

  @override
  String get reportUnreadableQuestion => '読み取れないカードがありますか？';

  @override
  String get reportSupportIntro =>
      'カードの読み取りやブランドの判別に関する問題をお知らせください。\n通常の読み取りで表示する利用履歴は変わりません。';

  @override
  String get reportSupportTopic => 'お問い合わせの種類';

  @override
  String get reportOptionalBrand => 'カードブランド（任意）';

  @override
  String get reportBrandExample => '例：Kitaca（不明な場合は入力不要）';

  @override
  String get reportOptionalProblem => '問題の説明（任意）';

  @override
  String get reportProblemHint => 'どのような問題がありましたか？';

  @override
  String get reportNoPersonalInfo => '氏名・カード番号・連絡先は入力しないでください。';

  @override
  String get reportMinimalDiagnostics => '最小限の診断';

  @override
  String get reportDiagnosticsPrivacy =>
      'システムコード・製造情報（PMm）・一部サービスの有無・通信エラーコードのみを確認します。\nカード全体のデータ・サービスの内容・IDm・カード番号・残高・利用履歴は収集しません。';

  @override
  String get reportScanConsent => '最小限の診断に同意する';

  @override
  String get reportCheckingCard => 'カードを確認中…';

  @override
  String get reportDiagnosticScan => '診断用にカードを読み取る';

  @override
  String get reportCancelDiagnostics => '診断を中止';

  @override
  String get reportReviewPayload => '送信内容を確認';

  @override
  String get reportSendInquiry => '問い合わせを送信';

  @override
  String get reportSupportRetention =>
      'お問い合わせの内容、最小限の診断情報、アプリとOSのバージョン、受付番号、同意文書のバージョンをSupabaseに送信し、カードの読み取りや判別の改善に利用します。\n対応完了から1年後に削除します。確認中のお問い合わせは保持します。匿名認証IDは受付件数の制限に使用します。';

  @override
  String get reportSupportConsent => '問い合わせの送信に同意する';

  @override
  String get reportSupportUnavailable =>
      '問い合わせサービスを利用できません。設定画面に記載のメールアドレスへご連絡ください。';

  @override
  String get reportSending => '送信中…';

  @override
  String get reportAgreeSend => '同意して送信';

  @override
  String get reportEmailContact => '個別の回答をご希望の場合：iccardreader10@gmail.com';

  @override
  String get reportReadingError => 'カードの読み取りエラー';

  @override
  String get reportBrandProblem => 'カードブランドの判別';

  @override
  String get reportChooseTopic => '問い合わせの種類を選択';

  @override
  String get reportReportReceived => '報告を受け付けました';

  @override
  String get reportReportPrivacy => 'カードのIDmや選択していない利用履歴は送信されていません。';

  @override
  String get reportReceiptUnknown => 'お問い合わせの受付を確認できませんでした。もう一度お試しください。';

  @override
  String get reportSupportRateLimit => 'お問い合わせが集中しています。10分後にもう一度お試しください。';

  @override
  String get reportSupportRestricted =>
      'お問い合わせの送信が制限されています。設定画面に記載のメールアドレスへご連絡ください。';

  @override
  String get reportInvalidDiagnostics => '送信内容を確認できませんでした。もう一度診断してください。';

  @override
  String get reportSupportConnection => '問い合わせサービスに接続できませんでした。しばらくしてからお試しください。';

  @override
  String get reportCheckConnection => 'インターネット接続を確認してから、もう一度お試しください。';

  @override
  String get reportReportNotReceived => '報告を受け付けられませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get reportInvalidResponse => 'サーバーからの応答を確認できませんでした。しばらくしてからお試しください。';

  @override
  String get reportAnonymousConnection =>
      '匿名での接続を開始できませんでした。インターネット接続をご確認ください。';

  @override
  String get reportAlreadyReceived => 'この報告はすでに受け付けています。';

  @override
  String get reportReportRateLimit => '短時間に多数の報告が届いています。10分後にもう一度お試しください。';

  @override
  String get reportReportRestricted =>
      '報告の送信が制限されています。必要な場合は設定画面に記載のメールアドレスへご連絡ください。';

  @override
  String get reportInvalidReport => '報告内容を確認できませんでした。入力内容をご確認ください。';

  @override
  String get reportServerConnection => 'サーバーに接続できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get reportReportUnavailable => '報告サービスが設定されていません。アプリの設定をご確認ください。';

  @override
  String get reportUnreadableDescription => 'カードが読み取れない';

  @override
  String get reportBrandDescription => 'カードブランドが表示されない・間違っている';

  @override
  String reportStep(int step) {
    return 'ステップ $step／3';
  }

  @override
  String reportRequiredField(String label) {
    return '「$label」を入力してください。';
  }

  @override
  String get reportReceiptHelp => 'お送りいただいた内容を確認し、\nアプリの改善に役立てます。';

  @override
  String get reportReceiptId => '受付番号';

  @override
  String get reportDone => '完了';

  @override
  String get privacyOverviewTitle => 'カード情報は原則としてお使いの端末で処理します';

  @override
  String get privacyOverviewBody =>
      '交通系ICカードの最近の利用記録をNFCで読み取り、画面に表示します。アプリ終了後は記録を保持しません。カードの生のIDmはNFC通信中に一時的に使用するのみで、保存・表示・送信は行いません。';

  @override
  String get privacyNfcTitle => '1. NFCを使用する目的';

  @override
  String get privacyNfcBody =>
      'NFCの権限は、ユーザーが読み取りを開始した際、日本の交通系ICカードの記録を読み取り、カードの種類を判別するために使用します。別途カード読み取りのお問い合わせで診断する場合は、同意を得た上で最小限のメタデータのみを確認します。カードへの書き込みや変更は行いません。';

  @override
  String get privacyOnDeviceTitle => '2. 端末内で処理する情報';

  @override
  String get privacyOnDeviceBody =>
      '最近の利用履歴に含まれる16バイトの元の記録、日付、取引種別、駅コード・駅名、金額、残高を端末内で解析して表示します。記録は永続的に保存しません。通常の読み取りで別のカードを読み取ると、現在の結果が置き換わります。\n\n複数カードの残高比較では、最大10枚の名前・残高・確認時刻・記録を比較画面のメモリにのみ保持します。カードの区別には比較セッションごとのランダムな鍵で生成した、一時的な照合値を使用します。生のIDmは保持しません。照合値・鍵・カード名をファイルに保存したり、サーバーへ送信したりすることはありません。比較終了時やアプリのプロセス終了時に消去します。個別のカードを削除すると、そのカードの比較情報も消去します。比較画面で読み取っても、ホームに表示されているカードの結果は変わりません。';

  @override
  String get privacyReportsTitle => '3. 問題の報告時に送信する情報';

  @override
  String get privacyReportsBody =>
      '問題の報告は任意です。プレビューを確認し、送信に同意した場合のみ、選択した利用履歴の元の記録・コード・解析情報・日付・金額・残高、入力した駅・都市・路線またはバス事業者・運行する都市や地域・説明、アプリ・解析機能・駅データのバージョン、プラットフォーム・OSバージョンをSupabaseへ送信します。この情報はアプリの改善に使用します。\n\nカード読み取りのお問い合わせは、利用履歴の報告とは別です。診断用の読み取りに同意した場合、システムコード・製造情報（PMm）・許可された一部サービスの有無・通信エラーコードのみを端末内で確認します。送信データ・利用目的・保存期間を確認し、別途明示的に同意した場合に限り、最小限の診断情報、入力したカードの種類と説明、アプリ・OSのバージョン、受付番号、同意文書のバージョンをSupabaseへ送信します。カードの判別と読み取りの改善に利用します。カード全体のデータ、サービスの内容、残高、利用履歴は含めません。画面を離れた後、アプリは問い合わせ内容を保持しません。';

  @override
  String get privacyNotSentTitle => '4. 報告に含めない情報';

  @override
  String get privacyNotSentBody =>
      'カードの生のIDm、選択していない利用履歴、氏名、メールアドレス、端末固有の識別子、現在地、移動経路は報告データに含めません。';

  @override
  String get privacyServicesTitle => '5. 外部の処理サービス';

  @override
  String get privacyServicesBody =>
      '問題の報告にはSupabaseの匿名認証・サーバー・データベースを利用します。匿名認証IDは、送信を10分あたり5件に制限し、悪用を防止する目的でサーバー内のみで使用します。メールアドレス、カードのIDm、端末固有のIDではありません。アプリには表示せず、アクセスを制限したサーバー上でのみ報告情報と併せて使用します。報告はSupabaseの基盤で処理されます。ネットワーク接続に伴う技術情報は、同サービスの運用方針に従って処理される場合があります。';

  @override
  String get privacyMapsTitle => '5-1. Google マップ';

  @override
  String get privacyMapsBody =>
      '鉄道の利用履歴の詳細を開いた際、インターネット接続・駅の位置・地図の設定が確認できると、Google Maps SDKで地図を自動表示します。駅グループや区間は位置の候補を表示します。駅周辺の範囲と座標が地図のリクエストに使われます。GoogleはIPアドレス、端末・OS・SDKの情報、SDK固有の仮名化された識別子、診断情報、利用状況を処理する場合があります。アプリは現在地の権限を求めず、カードのIDm・番号・残高・元の利用記録を地図SDKに渡しません。Googleのプライバシーポリシー（https://policies.google.com/privacy?hl=ja）が適用されます。接続を確認できない場合は地図を表示しません。接続後に「地図を更新」から再試行できます。接続状況は、専用の接続確認サーバーには接続せず、Androidのネットワーク情報を利用して端末内で確認します。地図の停止や更新によって、送信済みのリクエストが取り消されたり削除されたりすることはありません。地図が表示できなくても、カードの読み取りと履歴一覧は利用できます。アプリは地図の利用履歴を別途保存しません。Googleにおける保存や削除は同社の方針に従います。';

  @override
  String get privacyStationDataTitle => '6. 駅コードデータ';

  @override
  String get privacyStationDataBody =>
      '駅名の照会には、許諾を得てアプリに同梱しているYoikoの駅コードデータを使用します。照会は端末内で行い、駅名の特定のためにカードの記録を外部サーバーへ送信することはありません。利用条件は設定の「データの出典と運賃の計算条件」でご覧いただけます。';

  @override
  String get privacyRetentionTitle => '7. 保存期間と削除';

  @override
  String get privacyRetentionBody =>
      'アプリはカードから読み取った記録を永続的に保存しません。対応済みまたは却下された任意の報告は、確認履歴と併せて対応完了後1年間保持し、月次の自動処理で削除します。確認中の報告は意図せず失われないよう自動削除しません。不正な報告を防止するための情報は、サーバーの安全確保のためにのみ保持します。法令で保存が求められる場合は、必要な期間保持することがあります。\n\n駅スタンプを集めると、収集済みの駅の識別子のみが端末内に保存され、アプリを再起動すると復元されます。元の利用記録、移動日、金額、残高、カードのIDmは含まれず、収集記録をサーバーに送信しません。設定の「駅スタンプの収集記録を削除」から消去できます。端末の設定によって、OSのバックアップや機種変更時のデータ移行に含まれる場合があります。';

  @override
  String get privacyContactTitle => '8. ポリシーの変更とお問い合わせ';

  @override
  String get privacyContactBody =>
      'データの取り扱いが変わる場合は、本ポリシーと適用開始日を更新します。情報の開示や削除、アプリの不具合・使い方などのお問い合わせは、iccardreader10@gmail.com へご連絡ください。公開ポリシー（英語）：https://yohan020.github.io/ic_card_reader/privacy-en.html';

  @override
  String get privacyEffectiveDate => '適用開始日：2026年11月15日';

  @override
  String get passRegionHokkaido => '北海道';

  @override
  String get passRegionTohoku => '東北';

  @override
  String get passRegionKanto => '東京・関東';

  @override
  String get passRegionChubu => '中部';

  @override
  String get passRegionKansai => '関西';

  @override
  String get passRegionChugoku => '中国';

  @override
  String get passRegionShikoku => '四国';

  @override
  String get passRegionKyushu => '九州';

  @override
  String get passRegionOkinawa => '沖縄';

  @override
  String get passRegionHokkaidoHint => '札幌・函館など';

  @override
  String get passRegionTohokuHint => '仙台・青森など';

  @override
  String get passRegionKantoHint => '東京・神奈川のおトクなきっぷ';

  @override
  String get passRegionChubuHint => '名古屋・北陸など';

  @override
  String get passRegionKansaiHint => '大阪・京都・奈良のおトクなきっぷ';

  @override
  String get passRegionChugokuHint => '広島・岡山など';

  @override
  String get passRegionShikokuHint => '松山・高松など';

  @override
  String get passRegionKyushuHint => '福岡のおトクなきっぷ';

  @override
  String get passRegionOkinawaHint => '那覇・沖縄';

  @override
  String get passTitle => '交通パスを比較';

  @override
  String get passIntro => '移動予定に基づき、普通運賃とパスの価格を比較します。';

  @override
  String get passCalculationBasis => '計算条件';

  @override
  String get passCalculationNotice =>
      'データで確認できる移動のみ計算し、不明な運賃は合計に含めません。購入前に公式の利用条件と運賃をご確認ください。';

  @override
  String get passSapporo => '地下鉄専用1日乗車券（札幌）';

  @override
  String get passSapporoScope => '札幌市営地下鉄・全線';

  @override
  String get passSubwayDescription => '地下鉄全線の普通運賃と比較します。';

  @override
  String get passSapporoPeriod => '1日券 · 830円';

  @override
  String get passHokkaido => '北海道レールパス';

  @override
  String get passHokkaidoScope => 'JR北海道の路線・普通車指定席';

  @override
  String get passHokkaidoDescription => '5・7・10日間用のパスと鉄道・バスの概算運賃を比較します。';

  @override
  String get passHokkaidoFive => '5日間 · 23,000円';

  @override
  String get passHokkaidoSeven => '7日間 · 29,000円';

  @override
  String get passHokkaidoTen => '10日間 · 38,000円';

  @override
  String get passTokyoScope => '東京メトロ・都営地下鉄';

  @override
  String get passTokyoDescription => '24・48・72時間券のおトク度を比較します。';

  @override
  String get passHours24 => '24時間';

  @override
  String get passHours48 => '48時間';

  @override
  String get passHours72 => '72時間';

  @override
  String get passEnokama => '江の島・鎌倉フリーパス';

  @override
  String get passEnokamaScope => '江ノ電・小田急電鉄';

  @override
  String get passEnokamaDescription => '出発駅別の価格をフリー区間の運賃と比較します。';

  @override
  String get passEnokamaPeriod => '1日券 · 出発駅によって異なります';

  @override
  String get passEnoden => '江ノ電1日乗車券';

  @override
  String get passEnodenScope => '江ノ島電鉄・江ノ電全線';

  @override
  String get passEnodenDescription => '江ノ電の普通運賃と比較します。';

  @override
  String get passEnodenPeriod => '1日券 · 800円';

  @override
  String get passHakone => '箱根フリーパス';

  @override
  String get passHakoneScope => '小田急線の出発駅70駅・箱根エリアの交通機関';

  @override
  String get passHakoneDescription => '出発駅別の大人料金を箱根エリアの運賃と比較します。';

  @override
  String get passDaysTwo => '2日券';

  @override
  String get passDaysThree => '3日券';

  @override
  String get passTokunai => '都区内パス';

  @override
  String get passTokunaiScope => '東京23区内の指定JR区間';

  @override
  String get passTokunaiDescription => '1日券と対象JR区間の普通運賃を比較します。';

  @override
  String get passTokunaiPeriod => '1日券 · 870円';

  @override
  String get passKyotoSubway => '地下鉄1日券（京都）';

  @override
  String get passKyotoSubwayScope => '京都市営地下鉄・全線';

  @override
  String get passOsaka => '大阪周遊パス';

  @override
  String get passOsakaScope => 'Osaka Metro・私鉄・シティバス';

  @override
  String get passOsakaDescription => '1・2日券と、乗り換えを含む普通運賃を比較します。';

  @override
  String get passOsakaOne => '1日券 · 3,500円';

  @override
  String get passOsakaTwo => '2日券 · 5,000円';

  @override
  String get passKyotoBus => '地下鉄・バス1日券（京都）';

  @override
  String get passKyotoBusScope => '京都市営地下鉄・バス概算運賃';

  @override
  String get passKyotoBusDescription => '地下鉄の運賃と、バスの概算運賃を比較します。';

  @override
  String get passKyotoBusPeriod => '1日券 · 1,100円';

  @override
  String get passHankyu => '阪急1日乗車券';

  @override
  String get passHankyuScope => '阪急電鉄全線';

  @override
  String get passHankyuDescription => '阪急電鉄の普通運賃と比較します。';

  @override
  String get passHankyuPeriod => '1日券 · 1,300円';

  @override
  String get passKintetsu => 'KINTETSU RAIL PASS（近鉄レールパス）';

  @override
  String get passKintetsuScope => '近畿日本鉄道・伊賀鉄道・ケーブルカー';

  @override
  String get passKintetsuDescription => '券種ごとに対象区間の普通運賃と比較します。';

  @override
  String get passDaysOne => '1日券';

  @override
  String get passDaysFive => '5日間';

  @override
  String get passDaysFivePlus => '5日間 Plus';

  @override
  String get passOkayama => '岡山・倉敷 tabiwaぐるりんパス';

  @override
  String get passOkayamaScope => 'JR西日本・岡山電気軌道・下電バス';

  @override
  String get passOkayamaDescription => '3日間のパスと鉄道・路面電車・バスの運賃を比較します。';

  @override
  String get passOkayamaPeriod => '3日間 · 3,800円';

  @override
  String get passHiroden => '広電の乗車券';

  @override
  String get passHirodenScope => '広島電鉄・電車全線';

  @override
  String get passHirodenDescription => '普通運賃と1日・8時間・24時間券を比較します。';

  @override
  String get passHirodenOne => '1日券 · 700円';

  @override
  String get passHirodenEight => '8時間券 · 600円';

  @override
  String get passHirodenTwentyFour => '24時間券 · 700円';

  @override
  String get passNagasaki => '長崎電気軌道の乗車券';

  @override
  String get passNagasakiScope => '長崎電気軌道・全線';

  @override
  String get passNagasakiDescription => 'IC・タッチ決済の普通運賃と1日・24時間券を比較します。';

  @override
  String get passNagasakiOne => '1日券 · 600円';

  @override
  String get passFukuoka => '福岡市地下鉄1日乗車券';

  @override
  String get passFukuokaScope => '福岡市地下鉄・全線';

  @override
  String get passFukuokaPeriod => '1日券 · 640円';

  @override
  String get passYui => 'ゆいレールフリー乗車券';

  @override
  String get passYuiScope => '沖縄都市モノレール・全線';

  @override
  String get passYuiDescription => '24・48時間券とゆいレールの普通運賃を比較します。';

  @override
  String get passYuiOne => '24時間券 · 1,000円';

  @override
  String get passYuiTwo => '48時間券 · 1,800円';

  @override
  String get passChooseRegion => '比較する地域を\n選んでください';

  @override
  String get passChooseRegionHint => '旅行先を選ぶと、その地域の交通パスを確認できます。';

  @override
  String get passComingSoon => '準備中';

  @override
  String get passStepSelect => 'パスを選ぶ';

  @override
  String get passStepPlan => '移動予定';

  @override
  String get passStepResult => '比較結果';

  @override
  String get passSelectStation => '駅を選ぶ';

  @override
  String get passRemoveSegment => '移動区間を削除';

  @override
  String get passEstimateNote => '入力した移動区間に基づく概算です。';

  @override
  String passChooseInRegion(String region) {
    return '$regionの\n交通パスを選んでください';
  }

  @override
  String passViewRegion(String region, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$regionの交通パス$_temp0を見る';
  }

  @override
  String passRegionComingSoon(String region) {
    return '$regionの交通パスは準備中です';
  }

  @override
  String passCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0';
  }

  @override
  String passStartComparison(String title) {
    return '$titleを比較';
  }

  @override
  String passSearchStation(String label) {
    return '$label駅を検索';
  }

  @override
  String get passDeparture => '出発';

  @override
  String get passArrival => '到着';

  @override
  String get passFlow001 => '移動区間';

  @override
  String get passFlow002 => '比較結果を見る';

  @override
  String get passFlow003 => 'クリア';

  @override
  String passFlow004(String arg0) {
    return '大人普通運賃 ¥$arg0';
  }

  @override
  String get passFlow005 => '駅を検索';

  @override
  String get passFlow006 => '移動予定を入力';

  @override
  String get passFlow007 => '移動区間を追加';

  @override
  String get passFlow008 => 'パスのほうがおトクです';

  @override
  String passFlow009(String arg0) {
    return '$arg0駅を選択';
  }

  @override
  String get passFlow010 => '2駅を選ぶと運賃を自動表示します。';

  @override
  String get passFlow011 => '節約額の目安';

  @override
  String get passFlow012 => 'どちらも同じ金額です';

  @override
  String get passFlow013 => '該当する駅が見つかりません';

  @override
  String get passFlow014 => '出発と到着を入れ替え';

  @override
  String get passFlow015 => '個別に支払うほうがおトクです';

  @override
  String get passFlow016 => '別の表記やハングルの子音でお試しください。';

  @override
  String get passFlow017 => '比較できる移動区間が不足しています';

  @override
  String get passFlow018 => 'この区間の運賃は確認できません。';

  @override
  String get passFlow019 => 'お探しの駅名を入力してください';

  @override
  String get passFlow020 => 'パスの価格';

  @override
  String passFlow021(String arg0) {
    return '交通費を¥$arg0節約';
  }

  @override
  String get passFlow022 => '移動区間の詳細';

  @override
  String get passFlow023 => 'パスの価格と個別に支払う場合の概算額は同じです';

  @override
  String passFlow024(String arg0) {
    return 'この予定では¥$arg0の差があります';
  }

  @override
  String get passFlow025 => '再試行';

  @override
  String get passFlow026 => 'パスのデータを読み込めませんでした';

  @override
  String get passFlow027 => '日本語・韓国語・英語、またはハングルの子音で検索できます。';

  @override
  String get passFlow028 => '日本語・韓国語、またはハングルの子音で検索できます。';

  @override
  String passFlow029(String arg0) {
    return '$arg0回';
  }

  @override
  String get passFlow030 => '京都市営地下鉄';

  @override
  String get passFlow031 => 'パスの出発駅を選択';

  @override
  String passFlow032(String arg0) {
    return '$arg0日券';
  }

  @override
  String get passFlow033 => '1回追加';

  @override
  String get passFlow034 => '1回減らす';

  @override
  String passFlow035(String arg0) {
    return '対象の出発駅：$arg0駅';
  }

  @override
  String passFlow036(String arg0) {
    return '対象の出発駅：$arg0駅';
  }

  @override
  String passFlow037(String arg0) {
    return '$arg0時間';
  }

  @override
  String passFlow038(String arg0, String arg1) {
    return '$arg0日券、¥$arg1';
  }

  @override
  String passFlow039(String arg0) {
    return '1回¥$arg0';
  }

  @override
  String get passFlow040 => '24時間券';

  @override
  String passFlow041(String arg0) {
    return '検索結果 $arg0件';
  }

  @override
  String get passFlow042 => '検索をクリア';

  @override
  String get passFlow043 => '近鉄全線・伊賀鉄道';

  @override
  String get passFlow044 => '長崎電気軌道';

  @override
  String get passFlow045 => '路線を選択';

  @override
  String get passFlow046 => '多摩線';

  @override
  String get passFlow047 => 'ドニチカキップ';

  @override
  String get passFlow048 => '都営地下鉄';

  @override
  String get passFlow049 => 'バス概算運賃';

  @override
  String get passFlow050 => '札幌市営地下鉄';

  @override
  String get passFlow051 => '実際に改札に入る駅と出る駅を入力すると、運賃を自動で確認できます。';

  @override
  String get passFlow052 => '江ノ島線';

  @override
  String get passFlow053 => '小田原線';

  @override
  String get passFlow054 => '小田急線の出発駅を選択';

  @override
  String get passFlow055 => '運賃データを読み取れませんでした';

  @override
  String get passFlow056 => 'ゆいレール';

  @override
  String get passFlow057 => '個別支払いの概算額';

  @override
  String get passFlow058 => '該当する出発駅が見つかりません。日本語・韓国語・ハングルの子音でお試しください。';

  @override
  String get passFlow059 => '鉄道の普通運賃';

  @override
  String get passFlow060 => '出発駅を検索';

  @override
  String get passFlow061 => '阪急電鉄';

  @override
  String get passFlow062 => '福岡市地下鉄';

  @override
  String get passFlow063 => '広島電鉄';

  @override
  String get passFlow064 => 'JR西日本';

  @override
  String get passFlow065 => ' 手入力したバス運賃のみを含めます。';

  @override
  String passFlow066(String arg0, String arg1) {
    return '$arg0 · 対象区間$arg1件';
  }

  @override
  String passFlow067(String arg0) {
    return '$arg0 · 小田原までの1往復を含む';
  }

  @override
  String passFlow068(String arg0) {
    return '$arg0の価格';
  }

  @override
  String passFlow069(String arg0) {
    return '$arg0を検索';
  }

  @override
  String passFlow070(String arg0) {
    return '$arg0に基づき、札幌市営地下鉄の大人普通運賃を合計します。他社線への乗り換え、割引、小児運賃は対象外です。';
  }

  @override
  String passFlow071(String arg0) {
    return '$arg0に基づき、1回240円の大人普通運賃を合計します。入力した各区間は個別に運賃がかかるものとして扱います。MOBIRY DAYSの割引や乗り換え・再乗車の自動判定は対象外です。';
  }

  @override
  String passFlow072(String arg0) {
    return '$arg0に基づき、大人のIC・タッチ決済運賃を合計します。指定の停留場で同じカードを使って30分以内に乗り換える場合の割引を含みます。現金運賃、バス、小児運賃は対象外です。';
  }

  @override
  String passFlow073(String arg0) {
    return '$arg0を選ぶ';
  }

  @override
  String passFlow074(String arg0, String arg1) {
    return '区間$arg0 · $arg1';
  }

  @override
  String passFlow075(String arg0, String arg1) {
    return '$arg0時間、¥$arg1';
  }

  @override
  String passFlow076(String arg0) {
    return '$arg0時間券';
  }

  @override
  String passFlow077(String arg0, String arg1) {
    return '$arg0時間券、¥$arg1';
  }

  @override
  String passFlow078(String arg0, String arg1) {
    return '$arg0日間、¥$arg1';
  }

  @override
  String get passFlow079 => '1日券 · JR運賃を算出';

  @override
  String get passFlow080 => '1日券3,500円 · 2日券5,000円 · 乗り換えを自動計算';

  @override
  String get passFlow081 => '1回あたり約300円';

  @override
  String get passFlow082 => '24／48／72時間 · 運賃を自動計算';

  @override
  String get passFlow083 => '2日間';

  @override
  String get passFlow084 => '2日券と同じ奈良交通の区間に加え、三重交通と鳥羽市かもめバスの指定区間';

  @override
  String get passFlow085 => '3日間';

  @override
  String get passFlow086 => '8時間券';

  @override
  String get passFlow087 => '確認済みの鉄道・バス運賃データを読み込んでいます。';

  @override
  String get passFlow088 => '比較するパスを選んでください';

  @override
  String get passFlow089 => '比較結果をご利用の前に';

  @override
  String get passFlow090 =>
      '公表されている距離・運賃規則で確認できた鉄道運賃と、大阪シティバスの普通運賃を自動で合計します。施設への無料入場に相当する金額は含めません。';

  @override
  String get passFlow091 => '公式案内を開けませんでした。';

  @override
  String get passFlow092 =>
      '公式案内で対象と確認できたバスの大人普通運賃のみ、合計額を入力してください。アプリではバスの適用可否を判定しません。';

  @override
  String get passFlow093 => '公式の対象区間を確認';

  @override
  String get passFlow094 => '観光施設の入場・割引特典は含みません。';

  @override
  String get passFlow095 =>
      '観光施設の特典、対象外のバス、特急料金や座席料金は含みません。複数の事業者をまたぐ場合は、対応駅ネットワーク上の距離に基づく推奨ルートで計算します。購入前に実際の経路と最新の公式条件をご確認ください。';

  @override
  String get passFlow096 => '施設の特典は含みません。バスの代表運賃は実際の運賃と異なることがあります。';

  @override
  String get passFlow097 => '観光施設も利用すると、さらにおトクになる場合があります。';

  @override
  String get passFlow098 => '観光特急バス';

  @override
  String get passFlow099 => '京都のバス利用（概算）';

  @override
  String get passFlow100 => '京都の地下鉄・バス1日券で予定している乗車回数を入力してください。';

  @override
  String get passFlow101 => '京都市営地下鉄の駅を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow102 => '京都市営地下鉄の移動区間を入力してください。';

  @override
  String get passFlow103 => '京都市営地下鉄の普通運賃';

  @override
  String get passFlow104 => '京都市営地下鉄全線の大人普通運賃のみを計算します。他社線への乗り換えや割引は対象外です。';

  @override
  String get passFlow105 =>
      '京都市営地下鉄全線の大人普通運賃のみを合計します。1日券は利用当日の終電まで有効です。他社線への乗り換えや割引は対象外です。';

  @override
  String get passFlow106 => '地下鉄は選んだ駅間の大人普通運賃、バスは入力した乗車回数に基づく概算です。';

  @override
  String get passFlow107 => '京都市営地下鉄の駅を選ぶと、大人運賃を自動表示します。';

  @override
  String get passFlow108 => '交通費だけなら個別に支払うほうがおトクです';

  @override
  String get passFlow109 => '交通費のみ';

  @override
  String passFlow110(String arg0) {
    return '交通費だけで¥$arg0節約';
  }

  @override
  String get passFlow111 => '交通手段を選択';

  @override
  String get passFlow112 => '交通パス比較（試作版）';

  @override
  String get passFlow113 => '区間ごとの適用範囲';

  @override
  String get passFlow114 => 'このパスの対象区間のみを計算します。特急料金、ロープウェイ、割引、その他の特典は含めません。';

  @override
  String get passFlow115 => '実際に改札に入る駅と出る近鉄の駅を入力すると、大人普通運賃を自動表示します。';

  @override
  String get passFlow116 => '長崎電気軌道 1日乗車券';

  @override
  String get passFlow117 => '長崎電気軌道 24時間乗車券';

  @override
  String get passFlow118 => '長崎電気軌道の移動区間を入力してください。';

  @override
  String get passFlow119 => '長崎電気軌道の普通運賃';

  @override
  String get passFlow120 => '長崎電気軌道の停留場を選ぶと、大人のIC・タッチ決済運賃を自動表示します。';

  @override
  String get passFlow121 => '奈良交通：奈良公園・西ノ京・法隆寺の指定区間';

  @override
  String get passFlow122 => '奈良交通：奈良公園・西ノ京・法隆寺・飛鳥・室生・山の辺の道の指定区間';

  @override
  String get passFlow123 => '路面電車・バスの利用';

  @override
  String get passFlow124 => '路面電車・バスの普通運賃';

  @override
  String get passFlow125 => 'データを準備中';

  @override
  String get passFlow126 => '到着駅';

  @override
  String get passFlow127 => '東京メトロ';

  @override
  String get passFlow128 => '都区内パス（1日）';

  @override
  String get passFlow129 => '都区内パスの対象JR区間';

  @override
  String get passFlow130 => '2地点を選ぶと大人普通運賃を表示します。';

  @override
  String get passFlow131 => '箱根登山電車';

  @override
  String get passFlow132 =>
      '鉄道・ケーブルカー・ロープウェイ・観光船は実際の運賃、バスは平均運賃と乗車回数で計算します。ロマンスカーの特急料金は含めません。';

  @override
  String get passFlow133 => 'ロープウェイ';

  @override
  String get passFlow134 => 'バスの代表運賃は実際に利用する区間の運賃と異なる場合があります。';

  @override
  String get passFlow135 => 'バス運賃（任意）';

  @override
  String get passFlow136 => 'バス運賃は概算です';

  @override
  String get passFlow137 => 'バス利用（概算）';

  @override
  String get passFlow138 => 'バスの乗車を1回追加';

  @override
  String get passFlow139 => 'バスの乗車を1回減らす';

  @override
  String get passFlow140 => 'バス運賃は概算です。実際の経路や乗り換え運賃によって異なります。';

  @override
  String get passFlow141 => 'バス運賃は乗車回数から概算';

  @override
  String get passFlow142 => '普通／快速';

  @override
  String get passFlow143 => '比較対象外';

  @override
  String get passFlow144 => '対象外の運賃（比較には含めません）';

  @override
  String get passFlow145 => '比較に必要な移動区間が不足しています';

  @override
  String get passFlow146 => '札幌市営地下鉄の駅を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow147 => '札幌市営地下鉄の移動区間を入力してください。';

  @override
  String get passFlow148 => '札幌市営地下鉄の普通運賃';

  @override
  String get passFlow149 => '札幌市営地下鉄の大人普通運賃のみを計算します。他社線への乗り換えや割引は対象外です。';

  @override
  String passFlow150(String arg0) {
    return '選んだパスの対象区間内の大人普通運賃のみを合計します。区間外の乗り越し精算、特急料金、ロープウェイ、割引、その他の特典は含めません。$arg0';
  }

  @override
  String get passFlow151 =>
      '選んだ小田急線の駅からのパス料金を、藤沢までの大人IC往復運賃と入力したフリー区間内の運賃の合計と比較します。';

  @override
  String get passFlow152 => '箱根フリーパスのおトク度は、大人普通運賃のみで比較します。';

  @override
  String get passFlow153 =>
      '1回240円の大人普通運賃で計算します。入力した各区間は個別に運賃がかかるものとして扱います。MOBIRY DAYSの割引や乗り換え・再乗車の自動判定は対象外です。';

  @override
  String get passFlow154 =>
      '大人のIC・タッチ決済運賃で計算します。指定の停留場で同じカードを使って30分以内に乗り換える場合の割引を含みます。現金運賃、バス、小児運賃は対象外です。';

  @override
  String get passFlow155 => '下電バスの代表運賃';

  @override
  String get passFlow156 => '市バスの普通運賃';

  @override
  String get passFlow157 => '実際に改札を出る駅を入力してください。推奨ルートは時刻表に基づく最速ルートではありません。';

  @override
  String get passFlow158 => '実際に改札を出る駅を入力してください。確認できない運賃は計算しません。';

  @override
  String get passFlow159 => '比較する移動区間はまだありません';

  @override
  String get passFlow160 => 'アプリを起動し直すか、もう一度お試しください。';

  @override
  String passFlow161(String arg0) {
    return '1回あたり約¥$arg0';
  }

  @override
  String get passFlow162 => '江ノ電の移動区間を入力してください。';

  @override
  String get passFlow163 => '江ノ電の普通運賃';

  @override
  String get passFlow164 => '江ノ電全15駅の大人普通運賃のみを合計します。ほかの特典・割引、他社線への乗り換えは対象外です。';

  @override
  String get passFlow165 => '江ノ電内の移動のみ、大人普通運賃で計算します。ほかの特典・割引、他社線への乗り換えは対象外です。';

  @override
  String get passFlow166 => '江ノ電と小田急線のフリー区間の駅を検索できます。';

  @override
  String get passFlow167 => '実際に改札に入る江ノ電の駅と出る駅を入力すると、大人普通運賃を自動表示します。';

  @override
  String get passFlow168 => '江ノ島電鉄';

  @override
  String get passFlow169 => '江ノ島電鉄・江ノ電';

  @override
  String get passFlow170 => '江の島・鎌倉フリーパス（1日）';

  @override
  String get passFlow171 => '駅';

  @override
  String get passFlow172 => '駅で購入する場合の価格 · 事前購入は1,000円引き';

  @override
  String get passFlow173 => '駅・運賃データを準備してから、もう一度お試しください。';

  @override
  String get passFlow174 => '例：800';

  @override
  String get passFlow175 => '概算額に差はありません';

  @override
  String passFlow176(String arg0) {
    return '節約額の目安 ¥$arg0';
  }

  @override
  String get passFlow177 => '大阪シティバス';

  @override
  String passFlow178(String arg0) {
    return '大阪シティバス · $arg0回';
  }

  @override
  String get passFlow179 => '大阪周遊パス · 1日券';

  @override
  String get passFlow180 => '大阪周遊パス · 2日券';

  @override
  String get passFlow181 => '大阪・奈良・京都の近鉄線（大阪線は三本松まで）';

  @override
  String get passFlow182 => '大阪難波～近鉄奈良、京都～筒井、長田～生駒、鳥居前～生駒山上';

  @override
  String get passFlow183 => '大阪では交通費のみを比較します';

  @override
  String get passFlow184 => '岡山・倉敷 tabiwaぐるりんパス · 3日間';

  @override
  String get passFlow185 => '事業者情報を確認できません';

  @override
  String passFlow186(String arg0) {
    return 'ゆいレール · $arg0';
  }

  @override
  String get passFlow187 => 'ゆいレールの駅を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow188 => 'ゆいレールの移動区間を入力してください。';

  @override
  String get passFlow189 => 'ゆいレールの普通運賃';

  @override
  String get passFlow190 => 'ゆいレールの大人普通運賃のみを計算します。他社線への乗り換えや割引は対象外です。';

  @override
  String passFlow191(String arg0) {
    return 'ゆいレールの大人普通運賃のみを合計します。$arg0時間券は発行時刻から有効です。他社線への乗り換えや割引は対象外です。';
  }

  @override
  String get passFlow192 => '有効期間外';

  @override
  String get passFlow193 => '対象となる移動区間を入力すると、比較の計算条件を確認できます。';

  @override
  String get passFlow194 => 'パスの対象外です。比較の合計額には含めません。';

  @override
  String get passFlow195 => '移動予定を編集';

  @override
  String get passFlow196 => '利用当日の移動区間だけを入力してください。';

  @override
  String passFlow197(String arg0) {
    return '利用開始日から連続する$arg0日間の移動区間だけを入力してください。';
  }

  @override
  String get passFlow198 => '列車種別';

  @override
  String get passFlow199 => '乗車回数';

  @override
  String get passFlow200 => '交通手段ごとに乗車回数を入力してください。';

  @override
  String get passFlow201 => '通常の1日券';

  @override
  String get passFlow202 => '個別に支払うほうがおトクです';

  @override
  String get passFlow203 => '一般の市バス';

  @override
  String get passFlow204 =>
      '一般の市バスと観光特急バスの乗車回数のみを集計します。実際の経路、事業者、調整運賃区間、深夜割増、パス対象外の路線は自動判定しません。';

  @override
  String get passFlow205 => '普通運賃の合計';

  @override
  String get passFlow206 => '一部の路線やデマンドバスはパスの対象外です。';

  @override
  String passFlow207(String arg0, String arg1, String arg2, String arg3) {
    return '入力した移動区間に基づく概算です。\nバスは概算のため実際の運賃と異なる場合があります。\n\nパスの価格 ¥$arg0\n区間の運賃 ¥$arg1\nバスの概算運賃 ¥$arg2\n節約額の目安 ¥$arg3';
  }

  @override
  String get passFlow208 => '対象バスの運賃（手入力）';

  @override
  String get passFlow209 => '対象バス運賃の合計';

  @override
  String get passFlow210 => '対象外 · 合計に含めません';

  @override
  String get passFlow211 => '対象鉄道の普通運賃';

  @override
  String get passFlow212 => '事業者ごとの大人平均運賃です。停留場ごとの運賃ではありません。';

  @override
  String get passFlow213 => '大阪周遊パス対象の一般路線';

  @override
  String passFlow214(String arg0) {
    return '大阪周遊パス対象の一般路線の利用 · 1回¥$arg0';
  }

  @override
  String get passFlow215 => '対応データに経路が見つかりませんでした。';

  @override
  String get passFlow216 => '対応データにこの駅間の経路または運賃が見つかりませんでした。';

  @override
  String get passFlow217 => '地下鉄の移動区間またはバスの乗車回数を入力してください。';

  @override
  String get passFlow218 => '地下鉄の普通運賃';

  @override
  String get passFlow219 =>
      '実際に改札を出る地下鉄駅を入力してください。バス運賃の前提は設定の「データの出典と運賃の計算条件」で確認できます。';

  @override
  String get passFlow220 => '自動計算による参考結果';

  @override
  String passFlow221(String arg0, String arg1) {
    return '鉄道$arg0駅・乗り換え$arg1箇所・一般の市バス運賃を使用します。施設の特典は含みません。';
  }

  @override
  String get passFlow222 => '鉄道の移動区間を選ぶか、バスの乗車回数を入力してください。';

  @override
  String get passFlow223 => '出発駅';

  @override
  String get passFlow224 => '出発駅から藤沢までの1往復を含む';

  @override
  String get passFlow225 => '出発駅と到着駅を入れ替え';

  @override
  String get passFlow226 => '出発駅と到着駅の両方を選んでください。';

  @override
  String get passFlow227 => '出発駅と到着駅を設定した区間を追加すると、節約額を計算できます。';

  @override
  String get passFlow228 => '出発駅と到着駅を選ぶ';

  @override
  String passFlow229(String arg0) {
    return '$arg0日券の価格は出発駅によって異なります。';
  }

  @override
  String get passFlow230 => 'パスの価格は出発駅によって異なります。';

  @override
  String passFlow231(String arg0) {
    return '出発駅を選ぶと、$arg0日券の価格が適用されます。';
  }

  @override
  String get passFlow232 => '出発駅を選ぶと、その駅からのパス価格が適用されます。';

  @override
  String get passFlow233 => 'ケーブルカー';

  @override
  String get passFlow234 => '乗車回数';

  @override
  String get passFlow235 => '土曜・日曜・祝日および12月29日～1月3日のみ利用できます。';

  @override
  String get passFlow236 => '特急';

  @override
  String get passFlow237 => '特急の料金は普通車指定席で計算します。バスは1回300円の概算です。';

  @override
  String passFlow238(String arg0) {
    return 'パスの価格より¥$arg0安くなります。';
  }

  @override
  String get passFlow239 => 'パスの対象';

  @override
  String get passFlow240 => '対象区間の普通運賃';

  @override
  String get passFlow241 => '対象区間と運賃を入力';

  @override
  String get passFlow242 => 'パスの対象区間外です。';

  @override
  String get passFlow243 => 'パスの対象外';

  @override
  String get passFlow244 => 'パスの出発駅と江ノ電・小田急線のフリー区間内の移動を選ぶと、大人IC運賃で比較できます。';

  @override
  String get passFlow245 =>
      'パスの出発駅から藤沢までの1往復、江ノ電全線、小田急線の藤沢～片瀬江ノ島のみ計算します。フリー区間外の追加移動、特急・座席料金、割引は含めません。';

  @override
  String get passFlow246 => 'パスの対象区間を入力してください。';

  @override
  String passFlow247(String arg0) {
    return 'パスのほうが¥$arg0高くなります';
  }

  @override
  String get passFlow248 => '試作版';

  @override
  String get passFlow249 => 'アプリを起動する前に試作版データを再生成してください。';

  @override
  String get passFlow250 => 'フリー区間内の出発駅';

  @override
  String passFlow251(String arg0) {
    return '箱根フリーパス · $arg0日券';
  }

  @override
  String get passFlow252 => '阪急電鉄87駅の大人普通運賃のみを合計します。神戸高速線や他社線への乗り換えは対象外です。';

  @override
  String get passFlow253 => '阪急電鉄内の移動のみ計算します。神戸高速線、特急・座席料金、割引、他社線への乗り換えは対象外です。';

  @override
  String get passFlow254 => '阪急電鉄の駅を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow255 => '阪急電鉄の移動区間を入力してください。';

  @override
  String get passFlow256 => '阪急電鉄の普通運賃';

  @override
  String get passFlow257 => '箱根海賊船';

  @override
  String passFlow258(String arg0) {
    return '北海道レールパス · $arg0日間';
  }

  @override
  String get passFlow259 => 'OK';

  @override
  String get passFlow260 => '乗車回数の内訳';

  @override
  String get passFlow261 => '藤沢までの往復を含む';

  @override
  String get passFlow262 => '福岡市地下鉄の駅を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow263 => '福岡市地下鉄の移動区間を入力してください。';

  @override
  String get passFlow264 => '福岡市地下鉄の普通運賃';

  @override
  String get passFlow265 => '福岡市地下鉄の大人普通運賃のみを計算します。他社線への乗り換えや割引は対象外です。';

  @override
  String get passFlow266 =>
      '福岡市地下鉄の大人普通運賃のみを合計します。1日券は改札で利用した日の始発から終電まで有効です。他社線への乗り換えや割引は対象外です。';

  @override
  String get passFlow267 => '広電 電車一日乗車券';

  @override
  String get passFlow268 => '広電 電車24時間乗車券';

  @override
  String get passFlow269 => '広電 電車8時間乗車券';

  @override
  String get passFlow270 => '広島電鉄の移動区間を入力してください。';

  @override
  String get passFlow271 => '広島電鉄の普通運賃';

  @override
  String get passFlow272 => '広島電鉄の停留場を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow273 => 'JR東日本';

  @override
  String get passFlow274 => 'JR西日本の駅を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow275 => 'JR西日本の普通運賃';

  @override
  String get passFlow276 => 'JRの移動区間または路面電車・バスの乗車回数を入力してください。';

  @override
  String get passFlow277 => 'JR北海道 · 普通／快速';

  @override
  String get passFlow278 => 'JR北海道 · 特急';

  @override
  String get passFlow279 => 'JR北海道バス';

  @override
  String get passFlow280 => 'JR北海道の駅を選ぶと、大人普通運賃を自動表示します。';

  @override
  String get passFlow281 => 'JR北海道の大人運賃を計算します。特急は普通車指定席のみ、バスは1回300円の概算です。';

  @override
  String get passFlow282 =>
      'JR・路面電車の運賃と、入力した下電バスの乗車回数を集計します。施設入場・レンタサイクルの特典、特急料金、割引、他社線への乗り換えは含めません。';

  @override
  String get passFlow283 =>
      'JRと岡山電気軌道の大人普通運賃を合計します。下電バスの代表運賃は実際の停留所間運賃と異なることがあります。施設やレンタサイクルの特典は含めません。';

  @override
  String get passFlow284 => '東京メトロ ↔ 都営地下鉄';

  @override
  String get passFlow285 =>
      '東京メトロと都営地下鉄の乗り換えは、公式の指定駅で60分以内に乗り換え、70円の割引を適用する前提です。購入前に公式の運賃と購入条件を再確認してください。';

  @override
  String get passFlow286 => 'Tokyo Subway 24-hour Ticket';

  @override
  String get passFlow287 => 'Tokyo Subway 48-hour Ticket';

  @override
  String get passFlow288 => 'Tokyo Subway 72-hour Ticket';

  @override
  String get passFlow289 => 'Androidアプリではウェブ試作版で確認済みの商品のみを掲載しています。';

  @override
  String get passSource001 => '京都市交通局の地下鉄運賃';

  @override
  String get passSource002 => '京都市オープンデータ：京都市営地下鉄 駅間距離・運賃';

  @override
  String get passSource003 =>
      '「京都市営地下鉄 駅間距離・運賃」（京都市、CC BY 4.0）を加工。1日券は利用当日の終電まで有効です。他社線への乗り換え、割引、小児運賃は対象外です。';

  @override
  String get passSource004 =>
      '「京都市営地下鉄 駅間距離・運賃」（京都市、CC BY 4.0）を加工。バスの経路・事業者・変動運賃区間・深夜割増・対象外路線は自動判定しません。';

  @override
  String get passSource005 =>
      '選んだパスの対象区間のみ、301駅・45,150駅間の大人普通運賃で計算します。指定バスは対象と確認して手入力した運賃のみを使用します。';

  @override
  String get passSource006 =>
      'JR北海道310駅の大人普通運賃を参照します。確認済みの特急区間では普通車指定席の料金を選べます。ジェイ・アール北海道バスは1回300円として、入力した乗車回数から概算します。';

  @override
  String get passSource007 =>
      '実際の36駅間について、方向別の大人普通運賃1,260件を端末内で参照します。中洲川端・博多の乗り換え路線コードは、重複計算を防ぐため駅ごとにまとめます。';

  @override
  String get passSource008 =>
      '38停留場間の方向別の大人IC・タッチ決済運賃1,406件を端末内で参照します。昭和町通は赤迫方面のみ停車するため、出発と到着の方向を区別します。';

  @override
  String get passSource009 =>
      '実際の46駅の隣接駅間営業キロと公式運賃区分から大人普通運賃を計算します。さっぽろ・大通は乗り換え路線にかかわらず、それぞれ1駅として扱います。';

  @override
  String get passSource010 =>
      '77停留場のうち異なる2か所を選ぶと、大人普通運賃240円を適用します。入力した区間ごとに1回分の運賃を計上します。';

  @override
  String get passSource011 => '江ノ電1日乗車券「のりおりくん」・江ノ電全線';

  @override
  String get passSource012 => '地下鉄1日券（京都）';

  @override
  String get passSource013 => '地下鉄1日券（京都）：公式案内';

  @override
  String get passSource014 => '地下鉄・バス1日券（京都）';

  @override
  String get passSource015 => '地下鉄・バス1日券（京都）：公式案内';

  @override
  String get passSource016 => '京都市営地下鉄・入力に基づくバス概算運賃';

  @override
  String get passSource017 => '京都市営地下鉄・全線';

  @override
  String get passSource018 =>
      '京都市営地下鉄の駅間距離と大人運賃区分から普通運賃を計算し、入力した区間の合計を大人1日券800円と比較します。';

  @override
  String get passSource019 =>
      '地下鉄は京都市営地下鉄の駅間距離と大人運賃区分を使用します。バスは入力した回数のみで概算し、一般市バスは230円、観光特急バスは500円です。';

  @override
  String get passSource020 => '交通パス別のデータ出典';

  @override
  String get passSource021 => 'KINTETSU RAIL PASS（近鉄レールパス）';

  @override
  String get passSource022 => '長崎電気軌道：2026年の路線と運賃';

  @override
  String get passSource023 => '長崎電気軌道：旅客営業規則';

  @override
  String get passSource024 => '長崎電気軌道の乗車券';

  @override
  String get passSource025 => 'データの出典';

  @override
  String get passSource026 => 'データの出典と運賃の計算条件';

  @override
  String get passSource027 =>
      '都区内パス対象77駅間の営業キロとJR東日本の大人IC運賃表を基に作成したオフライン運賃表を使用します。';

  @override
  String get passSource028 => '都区内パス';

  @override
  String get passSource029 => 'パスを選ぶと、運賃の計算方法・出典・制限事項を確認できます。';

  @override
  String get passSource030 => '地下鉄専用1日乗車券（札幌）';

  @override
  String get passSource031 => '地下鉄専用1日乗車券（札幌）：公式案内';

  @override
  String get passSource032 => '札幌市営地下鉄の運賃：オープンデータ';

  @override
  String get passSource033 => '札幌市営地下鉄の運賃';

  @override
  String get passSource034 =>
      '選んだ小田急線の出発駅のパス価格を、藤沢までの大人IC往復運賃と、入力した江ノ電・小田急線のフリー区間内の運賃の合計と比較します。';

  @override
  String get passSource035 =>
      '大人1日乗車券（600円）と24時間乗車券（700円）を比較します。IC・タッチ決済運賃を使用し、指定停留場で同じカードを使って30分以内に乗り換える場合の割引を含みます。駅・路線・運賃規則の派生データにはWikipedia執筆者のCC BY-SA 4.0が適用されます。公式PDF原本は同梱しません。現金運賃、バス、小児運賃は対象外です。';

  @override
  String get passSource036 =>
      '小田急線70駅からの大人2日券・3日券の価格を参照します。登山電車・ケーブルカー・ロープウェイ・観光船は実際の運賃、バスは事業者別の平均運賃と入力回数に基づく概算です。';

  @override
  String get passSource037 =>
      '大人の地下鉄1日券（830円）とドニチカキップ（520円）を比較します。ドニチカキップは土曜・日曜・祝日と12月29日～1月3日のみ有効です。運賃区分は札幌市オープンデータ（CC BY 4.0）と公式案内で確認しました。駅順と隣接駅間距離の派生データにはWikipedia執筆者のCC BY-SA 4.0が適用されます。他社線乗り換え、割引、小児運賃は対象外です。';

  @override
  String get passSource038 =>
      '時刻表上の最速経路、施設特典、対象外バス、特急・座席料金は含みません。京阪の一部の営業キロデータにはWikipedia執筆者のCC BY-SA 4.0が適用されます。';

  @override
  String get passSource039 => '下電バスの運賃改定のお知らせ';

  @override
  String get passSource040 => '江ノ電15駅の営業キロと大人普通運賃区分を使い、2駅間の運賃を計算します。';

  @override
  String get passSource041 => '江ノ電1日乗車券';

  @override
  String get passSource042 => '江ノ電1日乗車券「のりおりくん」：公式案内';

  @override
  String get passSource043 =>
      '江ノ電の駅・営業キロ・運賃区分を加工しています。派生運賃データにはWikipedia執筆者のCC BY-SA 4.0が適用されます。特典、割引、他社線への乗り換えは対象外です。';

  @override
  String get passSource044 => '江ノ電全線・小田急線 藤沢～片瀬江ノ島';

  @override
  String get passSource045 => '江の島・鎌倉フリーパス';

  @override
  String get passSource046 => '江の島・鎌倉フリーパス：公式案内';

  @override
  String get passSource047 =>
      '駅順・営業キロの派生データにはWikipedia執筆者のCC BY-SA 4.0が適用されます。全線の運賃を公式の駅別運賃で確認しました。OKICAなど決済方法別の割引、他社線への乗り換え、小児運賃は対象外です。';

  @override
  String get passSource048 => '駅の位置を示す地図';

  @override
  String get passSource049 =>
      '駅情報は福岡市オープンデータ（CC BY）と現行の公式案内で確認しました。運賃は2026年9月3日時点の大人運賃です。1日券は改札で利用した日の始発から終電まで有効です。他社線乗り換え、割引、小児運賃は対象外です。';

  @override
  String get passSource050 =>
      '駅・運賃・停車順の派生データはCC BY-SA 4.0の条件と元の出典表記を維持しています。特急は定期便が停車する確認済みの駅間のみ選べます。バス運賃は概算です。グリーン車、観光列車、臨時列車、SLは対象外です。';

  @override
  String get passSource051 =>
      '小田急線の営業キロ・運賃区分と江ノ電の営業キロを加工しています。派生データにはWikipedia執筆者のCC BY-SA 4.0が適用されます。特急・座席料金、割引、フリー区間外の追加移動は対象外です。';

  @override
  String get passSource052 => '小田急線の出発駅別価格・指定の箱根エリア交通機関';

  @override
  String get passSource053 =>
      '小田急線区間には出発駅～小田原の1往復のみ含みます。ロマンスカーの特急券は別途必要です。駅・距離の派生データにはWikipedia執筆者のCC BY-SA 4.0、構造化識別子にはWikidata CC0が適用されます。バスは概算です。';

  @override
  String get passSource054 => 'Osaka Metro・私鉄・シティバス';

  @override
  String get passSource055 => '大阪シティバスの案内';

  @override
  String get passSource056 => '大阪周遊パス';

  @override
  String get passSource057 => '大阪周遊パス：公式案内';

  @override
  String get passSource058 => '岡山電気軌道の運賃';

  @override
  String get passSource059 => '岡山・倉敷 tabiwaぐるりんパス';

  @override
  String get passSource060 => '岡山・倉敷 tabiwaぐるりんパス：公式案内';

  @override
  String get passSource061 => '沖縄都市モノレール・全線';

  @override
  String get passSource062 => '運賃の計算条件';

  @override
  String get passSource063 => '運賃とパスの条件は変更される場合があります。購入前に公式情報をご確認ください。';

  @override
  String get passSource064 =>
      'ゆいレール19駅間の方向別大人普通運賃342件を端末内で参照します。入力した全区間の運賃を24時間券・48時間券と比較します。';

  @override
  String get passSource065 => 'ゆいレールの運賃：公式案内';

  @override
  String get passSource066 => 'ゆいレールフリー乗車券';

  @override
  String get passSource067 => 'ゆいレールフリー乗車券：公式案内';

  @override
  String get passSource068 =>
      '利用履歴の詳細で使う駅の座標はWikidata P625（CC0）から作成しました。駅コード・駅名・事業者・路線を照合し、確認できない位置は表示しません。実際の移動経路ではなく、駅の参考位置です。背景地図はGoogle マップを使用し、表示される出典表記に従います。\nhttps://www.wikidata.org/wiki/Wikidata:Licensing';

  @override
  String get passSource069 => '日本語版ウィキペディア：近鉄・伊賀鉄道の各路線';

  @override
  String get passSource070 => '日本語版ウィキペディア：江ノ島電鉄・江ノ島電鉄線';

  @override
  String get passSource071 => '日本語版ウィキペディア：小田急線・江ノ電';

  @override
  String get passSource072 => '日本語版ウィキペディア：沖縄都市モノレール線';

  @override
  String get passSource073 => '日本語版ウィキペディア：長崎電気軌道';

  @override
  String get passSource074 => '日本語版ウィキペディア：阪急の駅・営業キロ';

  @override
  String get passSource075 => '長崎電気軌道・1日／24時間乗車券・全線';

  @override
  String get passSource076 => '電車一日乗車券・デジタル8時間券／24時間券';

  @override
  String get passSource077 =>
      '紙の電車一日乗車券（700円）、デジタル8時間券（600円）、24時間券（700円）を比較します。停留場の識別子はWikidata CC0、整理した駅コード・運賃・商品情報はWikimedia由来のCC BY-SA 4.0に従います。MOBIRY DAYSの距離制割引、乗り換え・再乗車の自動判定、バス、フェリー、小児運賃は対象外です。';

  @override
  String get passSource078 => '地下鉄専用1日乗車券・ドニチカキップ・札幌市営地下鉄全線';

  @override
  String get passSource079 => '比較結果は参考用の概算です。お出かけ前に対象区間と最新運賃をご確認ください。';

  @override
  String get passSource080 => '公表されている事業者の運賃、駅間距離、乗り換えを基に普通運賃を計算します。';

  @override
  String get passSource081 => '阪急1dayパス・阪急全線（神戸高速線を除く）';

  @override
  String get passSource082 => '阪急1dayパス：公式案内';

  @override
  String get passSource083 => '箱根ナビ：ロープウェイ・海賊船の運賃';

  @override
  String get passSource084 => '箱根フリーパス';

  @override
  String get passSource085 => '箱根フリーパス：公式料金表';

  @override
  String get passSource086 => '箱根フリーパス：公式案内';

  @override
  String get passSource087 =>
      '阪急線の隣接駅間営業キロを加工しています。派生運賃データにはWikipedia執筆者のCC BY-SA 4.0が適用されます。神戸高速線、特急・座席料金、割引、ICの特例、他社線への乗り換えは対象外です。';

  @override
  String get passSource088 => '阪急電鉄の旅客営業規則';

  @override
  String get passSource089 => '阪急87駅の隣接駅間営業キロと大人普通運賃区分から算出した普通運賃を使用します。';

  @override
  String get passSource090 => '阪急1日乗車券';

  @override
  String get passSource091 => '北海道レールパス';

  @override
  String get passSource092 => '北海道レールパス：公式案内';

  @override
  String get passSource093 => '確認事項';

  @override
  String get passSource094 => '福岡市地下鉄1日乗車券';

  @override
  String get passSource095 => '福岡市の駅オープンデータ';

  @override
  String get passSource096 => '福岡市地下鉄';

  @override
  String get passSource097 => '福岡市地下鉄1日乗車券：公式案内';

  @override
  String get passSource098 => '福岡市地下鉄の運賃';

  @override
  String get passSource099 => '広電の乗車券';

  @override
  String get passSource100 => '広島電鉄の運賃改定';

  @override
  String get passSource101 => '広島電鉄の電車乗車券：公式案内';

  @override
  String get passSource102 => '東京23区内の指定JR東日本区間';

  @override
  String get passSource103 => 'JR東日本 都区内パス：公式案内';

  @override
  String get passSource104 => 'JR東日本の運賃・料金案内';

  @override
  String get passSource105 => 'JR西日本・岡山電気軌道・下電バス';

  @override
  String get passSource106 =>
      'JR西日本の対象35駅間の大人普通運賃1,190件を参照します。岡山電気軌道は1回160円で計上します。下電バスは入力した回数と選択した系統の代表運賃を使用します。';

  @override
  String get passSource107 =>
      'JRの駅間距離の派生データにはWikipedia執筆者のCC BY-SA 4.0が適用されます。下電バスの児島～倉敷・とこはい号は代表運賃を使用し、停留所によって異なる場合があります。施設やレンタサイクルの特典、特急、割引、他社線への乗り換えは対象外です。';

  @override
  String get passSource108 => 'JR北海道の列車案内';

  @override
  String get passSource109 => 'JR北海道の路線・5／7／10日間用';

  @override
  String get passSource110 => 'KINTETSU RAIL PASS・1日／2日／5日／5日 Plus';

  @override
  String get passSource111 => 'KINTETSU RAIL PASS：券種別の公式案内';

  @override
  String get passSource112 => 'MOBIRY DAYSの運賃';

  @override
  String get passSource113 => '公共交通オープンデータセンター（ODPT）';

  @override
  String get passSource114 =>
      'ODPTの駅情報と大人IC運賃データを使用し、東京メトロ・都営地下鉄の対象区間の運賃を計算します。';

  @override
  String get passSource115 => 'Osaka Metroの運賃';

  @override
  String get passSource116 => 'tabiwa商品詳細';

  @override
  String get passSource117 => '東京メトロ・都営地下鉄';

  @override
  String get passSource118 => 'Tokyo Subway Ticket：公式案内';

  @override
  String get passSource119 =>
      'Wikidata（CC0）とWikipedia／Wikimediaの営業キロ情報（CC BY-SA 4.0）から作成しています。特急には別途特急券が必要です。ロープウェイ、割引、特典は対象外です。';

  @override
  String get passMeta001 => '江ノ島電鉄';

  @override
  String get passMeta002 => '江ノ電';

  @override
  String get passMeta003 => '小田急電鉄';

  @override
  String get passMeta004 => '小田急多摩線';

  @override
  String get passMeta005 => '小田急江ノ島線';

  @override
  String get passMeta006 => '小田急小田原線';

  @override
  String get passMeta007 => '阪急電鉄';

  @override
  String get passMeta008 => 'JR北海道';

  @override
  String get passMeta009 => '京都市営地下鉄';

  @override
  String get passMeta010 => '烏丸線';

  @override
  String get passMeta011 => '東西線';

  @override
  String get passMeta012 => 'Osaka Metro';

  @override
  String get passMeta013 => '大阪シティバス';

  @override
  String get passMeta014 => '阪神電車';

  @override
  String get passMeta015 => '京阪電車';

  @override
  String get passMeta016 => '近畿日本鉄道';

  @override
  String get passMeta017 => '近鉄';

  @override
  String get passMeta018 => '伊賀鉄道';

  @override
  String get passMeta019 => '南海電鉄';

  @override
  String get passMeta020 => '札幌市営地下鉄';

  @override
  String get passMeta021 => '広島電鉄';

  @override
  String get passMeta022 => '長崎電気軌道';

  @override
  String get passMeta023 => 'JR西日本';

  @override
  String get passMeta024 => 'ゆいレール';

  @override
  String get passMeta025 => '箱根登山電車';

  @override
  String get passMeta026 => 'ケーブルカー';

  @override
  String get passMeta027 => 'ロープウェイ';

  @override
  String get passMeta028 => '箱根海賊船';

  @override
  String get passMeta029 => '都営地下鉄';

  @override
  String get passMeta030 => '御堂筋線';

  @override
  String get passMeta031 => '今里筋線';

  @override
  String get passMeta032 => '千日前線';

  @override
  String get passMeta033 => '四つ橋線';

  @override
  String get passMeta034 => '中央線';

  @override
  String get passMeta035 => 'ニュートラム';

  @override
  String get passMeta036 => '長堀鶴見緑地線';

  @override
  String get passMeta037 => '谷町線';

  @override
  String get passMeta038 => '堺筋線';

  @override
  String get passMeta039 => '中之島線';

  @override
  String get passMeta040 => '京阪本線';

  @override
  String get passMeta041 => '南海本線';

  @override
  String get passMeta042 => '高野線';

  @override
  String get passMeta043 => '南大阪線';

  @override
  String get passMeta044 => '難波線';

  @override
  String get passMeta045 => '宝塚本線';

  @override
  String get passMeta046 => '京都本線';

  @override
  String get passMeta047 => '千里線';

  @override
  String get passMeta048 => '神戸本線';

  @override
  String get passMeta049 => '阪神なんば線';

  @override
  String get passMeta050 => '本線';

  @override
  String get passMeta051 => '都区内パスの対象JR区間';

  @override
  String get passMeta052 => 'JR東日本';

  @override
  String get passMeta053 => '東京メトロ ↔ 都営地下鉄';

  @override
  String get passMeta054 => '岡山電気軌道';

  @override
  String get passMeta055 => '下電バス：児島～倉敷';

  @override
  String get passMeta056 => 'とこはい号';

  @override
  String get passMeta057 => 'ジーンズバス';

  @override
  String get passMeta058 => '鷲羽山夕景鑑賞バス';

  @override
  String get passMeta059 => '全線均一運賃';

  @override
  String get passMeta060 => '全区間の代表運賃';

  @override
  String get passMeta061 => '代表運賃';

  @override
  String get passMeta062 => '金・土・日・祝日に運行';

  @override
  String get passMeta063 => '金・土・祝前日に運行';

  @override
  String get passMeta064 => '烏丸線／東西線';

  @override
  String get exportCsv => 'CSVに書き出す';

  @override
  String get exportAll => 'すべての利用履歴';

  @override
  String get exportFiltered => '現在の絞り込み';

  @override
  String get exportCsvNotice =>
      '今回読み取った記録のみ、アプリの言語と駅名の表示設定で書き出します。正式な領収書ではありません。ファイルは選択した場所に残ります。クラウドの保存先を選ぶと、サービス提供元にアップロードされる場合があります。';

  @override
  String get exportCsvSaved => 'CSVを保存しました。';

  @override
  String get exportCsvFailed => 'CSVを保存できませんでした。もう一度お試しください。';

  @override
  String get csvDate => '日付';

  @override
  String get csvType => '取引種別';

  @override
  String get csvBoarding => '乗車駅';

  @override
  String get csvAlighting => '降車駅';

  @override
  String get csvDescription => '摘要';

  @override
  String get csvAmount => '金額（円）';

  @override
  String get csvAmountStatus => '金額の状態';

  @override
  String get csvBalance => '利用後残高（円）';

  @override
  String get csvCalculated => '算出済み';

  @override
  String get privacyCsvTitle => '2-1. 任意のCSV書き出し';

  @override
  String get privacyCsvBody =>
      '「CSVに書き出す」を選んだ場合のみ、表示中のカードの全履歴または絞り込んだ履歴をファイルにします。日付、取引種別、駅名、摘要、金額、残高はアプリの言語と駅名の表示設定に従います。カードの元の記録、IDm、駅データベースのファイル、比較用の識別子は含めません。\n\nAndroidでは端末のファイル選択画面で保存先を指定します。アプリ内にCSVを保持せず、運営者へ自動送信しません。書き出したファイルは読み取り終了後も残ります。ご自身で管理・削除してください。クラウドのドキュメントサービスを選ぶと、そのサービスの条件に従ってアップロードされる場合があります。保存先を選ぶ前にキャンセルすれば保存されません。書き込みに失敗した場合は、選択先に空または不完全なファイルが残ることがあります。CSVは正式な領収書ではなく、カードに残っていない古い記録を復元することはできません。';
}
