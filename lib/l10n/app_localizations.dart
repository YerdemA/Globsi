import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Globsi'**
  String get appTitle;

  /// No description provided for @menuSectionLearn.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenme Modları'**
  String get menuSectionLearn;

  /// No description provided for @menuSectionPractice.
  ///
  /// In tr, this message translates to:
  /// **'Pratik Modları'**
  String get menuSectionPractice;

  /// No description provided for @menuExplore.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet'**
  String get menuExplore;

  /// No description provided for @menuExploreSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Küreyi döndür, ülkeleri tanı'**
  String get menuExploreSubtitle;

  /// No description provided for @menuFlagsLearn.
  ///
  /// In tr, this message translates to:
  /// **'Bayrakları Öğren'**
  String get menuFlagsLearn;

  /// No description provided for @menuFlagsLearnSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Liste ve kart çevirme'**
  String get menuFlagsLearnSubtitle;

  /// No description provided for @menuMapPractice.
  ///
  /// In tr, this message translates to:
  /// **'Harita Pratiği'**
  String get menuMapPractice;

  /// No description provided for @menuMapPracticeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Vurgulanan ülke hangisi?'**
  String get menuMapPracticeSubtitle;

  /// No description provided for @menuFlagPractice.
  ///
  /// In tr, this message translates to:
  /// **'Bayrak Pratiği'**
  String get menuFlagPractice;

  /// No description provided for @menuFlagPracticeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu bayrak hangi ülkenin?'**
  String get menuFlagPracticeSubtitle;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem dili'**
  String get languageSystem;

  /// No description provided for @settingsTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem teması'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @comingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get comingSoon;

  /// No description provided for @continentAfrica.
  ///
  /// In tr, this message translates to:
  /// **'Afrika'**
  String get continentAfrica;

  /// No description provided for @continentAsia.
  ///
  /// In tr, this message translates to:
  /// **'Asya'**
  String get continentAsia;

  /// No description provided for @continentEurope.
  ///
  /// In tr, this message translates to:
  /// **'Avrupa'**
  String get continentEurope;

  /// No description provided for @continentNorthAmerica.
  ///
  /// In tr, this message translates to:
  /// **'Kuzey Amerika'**
  String get continentNorthAmerica;

  /// No description provided for @continentSouthAmerica.
  ///
  /// In tr, this message translates to:
  /// **'Güney Amerika'**
  String get continentSouthAmerica;

  /// No description provided for @continentOceania.
  ///
  /// In tr, this message translates to:
  /// **'Okyanusya'**
  String get continentOceania;

  /// No description provided for @statusObserver.
  ///
  /// In tr, this message translates to:
  /// **'BM gözlemci devlet'**
  String get statusObserver;

  /// No description provided for @statusPartiallyRecognized.
  ///
  /// In tr, this message translates to:
  /// **'Kısmen tanınan devlet'**
  String get statusPartiallyRecognized;

  /// No description provided for @infoCapital.
  ///
  /// In tr, this message translates to:
  /// **'Başkent'**
  String get infoCapital;

  /// No description provided for @infoContinent.
  ///
  /// In tr, this message translates to:
  /// **'Kıta'**
  String get infoContinent;

  /// No description provided for @infoPopulation.
  ///
  /// In tr, this message translates to:
  /// **'Nüfus'**
  String get infoPopulation;

  /// No description provided for @infoPopulationValue.
  ///
  /// In tr, this message translates to:
  /// **'{number} ({year})'**
  String infoPopulationValue(String number, String year);

  /// No description provided for @infoArea.
  ///
  /// In tr, this message translates to:
  /// **'Yüzölçümü'**
  String get infoArea;

  /// No description provided for @infoAreaValue.
  ///
  /// In tr, this message translates to:
  /// **'{number} km²'**
  String infoAreaValue(String number);

  /// No description provided for @infoCurrency.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Para birimi}}'**
  String infoCurrency(int count);

  /// No description provided for @infoLanguages.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Resmî dil}}'**
  String infoLanguages(int count);

  /// No description provided for @infoMore.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla bilgi'**
  String get infoMore;

  /// No description provided for @infoLess.
  ///
  /// In tr, this message translates to:
  /// **'Daha az bilgi'**
  String get infoLess;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @zoomIn.
  ///
  /// In tr, this message translates to:
  /// **'Yakınlaştır'**
  String get zoomIn;

  /// No description provided for @searchCountries.
  ///
  /// In tr, this message translates to:
  /// **'Ülke ara'**
  String get searchCountries;

  /// No description provided for @searchClear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get searchClear;

  /// No description provided for @searchNoResults.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen ülke yok.'**
  String get searchNoResults;

  /// No description provided for @zoomOut.
  ///
  /// In tr, this message translates to:
  /// **'Uzaklaştır'**
  String get zoomOut;

  /// No description provided for @loadError.
  ///
  /// In tr, this message translates to:
  /// **'Veriler yüklenemedi.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// No description provided for @flagsTabList.
  ///
  /// In tr, this message translates to:
  /// **'Liste'**
  String get flagsTabList;

  /// No description provided for @flagsTabCards.
  ///
  /// In tr, this message translates to:
  /// **'Kartlar'**
  String get flagsTabCards;

  /// No description provided for @filterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get filterAll;

  /// No description provided for @shuffle.
  ///
  /// In tr, this message translates to:
  /// **'Karıştır'**
  String get shuffle;

  /// No description provided for @previous.
  ///
  /// In tr, this message translates to:
  /// **'Önceki'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki'**
  String get next;

  /// No description provided for @cardPosition.
  ///
  /// In tr, this message translates to:
  /// **'{index} / {total}'**
  String cardPosition(int index, int total);

  /// No description provided for @tapToReveal.
  ///
  /// In tr, this message translates to:
  /// **'Ülkeyi görmek için dokun'**
  String get tapToReveal;

  /// No description provided for @showOnGlobe.
  ///
  /// In tr, this message translates to:
  /// **'Kürede göster'**
  String get showOnGlobe;

  /// No description provided for @practiceContinents.
  ///
  /// In tr, this message translates to:
  /// **'Kıtalar'**
  String get practiceContinents;

  /// No description provided for @practiceDifficulty.
  ///
  /// In tr, this message translates to:
  /// **'Zorluk'**
  String get practiceDifficulty;

  /// No description provided for @difficultyEasy.
  ///
  /// In tr, this message translates to:
  /// **'Kolay'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In tr, this message translates to:
  /// **'Zor'**
  String get difficultyHard;

  /// No description provided for @difficultyMixed.
  ///
  /// In tr, this message translates to:
  /// **'Karışık'**
  String get difficultyMixed;

  /// No description provided for @practiceSimilar.
  ///
  /// In tr, this message translates to:
  /// **'Benzer şıklar'**
  String get practiceSimilar;

  /// No description provided for @practiceSimilarHint.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış şıklar benzer bayraklardan, komşulardan veya aynı kıtadan seçilir'**
  String get practiceSimilarHint;

  /// No description provided for @practicePoolCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} ülke bu filtrelere uyuyor'**
  String practicePoolCount(int count);

  /// No description provided for @practiceShortened.
  ///
  /// In tr, this message translates to:
  /// **'Tur {count} soruya kısaltılacak.'**
  String practiceShortened(int count);

  /// No description provided for @practiceShortenedStarted.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtrelerle yalnızca {count} soru var.'**
  String practiceShortenedStarted(int count);

  /// No description provided for @practiceNoCountries.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtrelere uyan ülke yok.'**
  String get practiceNoCountries;

  /// No description provided for @practiceStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get practiceStart;

  /// No description provided for @mapQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Vurgulanan ülke hangisi?'**
  String get mapQuestion;

  /// No description provided for @flagQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Bu bayrak hangi ülkenin?'**
  String get flagQuestion;

  /// No description provided for @questionProgress.
  ///
  /// In tr, this message translates to:
  /// **'Soru {index} / {total}'**
  String questionProgress(int index, int total);

  /// No description provided for @scoreLabel.
  ///
  /// In tr, this message translates to:
  /// **'Puan: {score}'**
  String scoreLabel(int score);

  /// No description provided for @answerCorrect.
  ///
  /// In tr, this message translates to:
  /// **'Doğru!'**
  String get answerCorrect;

  /// No description provided for @answerWrong.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış. Doğru cevap: {name}'**
  String answerWrong(String name);

  /// No description provided for @continueButton.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get continueButton;

  /// No description provided for @seeResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçları gör'**
  String get seeResults;

  /// No description provided for @summaryScore.
  ///
  /// In tr, this message translates to:
  /// **'{score} / {total}'**
  String summaryScore(int score, int total);

  /// No description provided for @summaryGreat.
  ///
  /// In tr, this message translates to:
  /// **'Harika!'**
  String get summaryGreat;

  /// No description provided for @summaryGood.
  ///
  /// In tr, this message translates to:
  /// **'İyi iş!'**
  String get summaryGood;

  /// No description provided for @summaryKeepGoing.
  ///
  /// In tr, this message translates to:
  /// **'Pratik yapmaya devam!'**
  String get summaryKeepGoing;

  /// No description provided for @summaryMistakes.
  ///
  /// In tr, this message translates to:
  /// **'Yanlışların'**
  String get summaryMistakes;

  /// No description provided for @summaryNoMistakes.
  ///
  /// In tr, this message translates to:
  /// **'Hiç yanlış yok!'**
  String get summaryNoMistakes;

  /// No description provided for @summaryYourAnswer.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevabın: {name}'**
  String summaryYourAnswer(String name);

  /// No description provided for @playAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar oyna'**
  String get playAgain;

  /// No description provided for @mainMenu.
  ///
  /// In tr, this message translates to:
  /// **'Ana menü'**
  String get mainMenu;

  /// No description provided for @changeFilters.
  ///
  /// In tr, this message translates to:
  /// **'Filtreleri değiştir'**
  String get changeFilters;

  /// No description provided for @quitRoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Turdan çıkılsın mı?'**
  String get quitRoundTitle;

  /// No description provided for @quitRoundBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu turdaki ilerlemen kaybolacak.'**
  String get quitRoundBody;

  /// No description provided for @quitRoundConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get quitRoundConfirm;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @summaryNewBest.
  ///
  /// In tr, this message translates to:
  /// **'Yeni en iyi skor!'**
  String get summaryNewBest;

  /// No description provided for @statsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler'**
  String get statsTitle;

  /// No description provided for @statsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz tamamlanmış tur yok. Bir pratik turunu bitirdiğinde istatistiklerin burada görünür.'**
  String get statsEmpty;

  /// No description provided for @statsRounds.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan tur'**
  String get statsRounds;

  /// No description provided for @statsAccuracy.
  ///
  /// In tr, this message translates to:
  /// **'Doğruluk'**
  String get statsAccuracy;

  /// No description provided for @statsAnswers.
  ///
  /// In tr, this message translates to:
  /// **'{total} sorudan {correct} doğru'**
  String statsAnswers(int correct, int total);

  /// No description provided for @statsMostMissed.
  ///
  /// In tr, this message translates to:
  /// **'En çok karıştırılanlar'**
  String get statsMostMissed;

  /// No description provided for @statsMissedCount.
  ///
  /// In tr, this message translates to:
  /// **'{wrong} yanlış, {correct} doğru'**
  String statsMissedCount(int wrong, int correct);

  /// No description provided for @statsBestScores.
  ///
  /// In tr, this message translates to:
  /// **'En iyi skorlar'**
  String get statsBestScores;

  /// No description provided for @filterSimilarShort.
  ///
  /// In tr, this message translates to:
  /// **'benzer şıklar'**
  String get filterSimilarShort;

  /// No description provided for @filterRandomShort.
  ///
  /// In tr, this message translates to:
  /// **'rastgele şıklar'**
  String get filterRandomShort;

  /// No description provided for @settingsGeneral.
  ///
  /// In tr, this message translates to:
  /// **'Genel'**
  String get settingsGeneral;

  /// No description provided for @settingsSound.
  ///
  /// In tr, this message translates to:
  /// **'Ses efektleri'**
  String get settingsSound;

  /// No description provided for @settingsSoundHint.
  ///
  /// In tr, this message translates to:
  /// **'Dokunma, doğru/yanlış ve açılış sesleri. Telefon sessizdeyse çalmaz.'**
  String get settingsSoundHint;

  /// No description provided for @settingsResetStats.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikleri sıfırla'**
  String get settingsResetStats;

  /// No description provided for @settingsResetStatsHint.
  ///
  /// In tr, this message translates to:
  /// **'Tüm doğru/yanlış sayıları ve en iyi skorlar silinir'**
  String get settingsResetStatsHint;

  /// No description provided for @resetStatsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler sıfırlansın mı?'**
  String get resetStatsTitle;

  /// No description provided for @resetStatsBody.
  ///
  /// In tr, this message translates to:
  /// **'Tüm pratik geçmişin silinecek. Bu işlem geri alınamaz.'**
  String get resetStatsBody;

  /// No description provided for @resetStatsConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get resetStatsConfirm;

  /// No description provided for @statsResetDone.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler sıfırlandı.'**
  String get statsResetDone;

  /// No description provided for @settingsPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik seçenekleri'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyHint.
  ///
  /// In tr, this message translates to:
  /// **'Reklam ve veri onayı tercihlerini değiştir'**
  String get settingsPrivacyHint;

  /// No description provided for @settingsAbout.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get settingsAbout;

  /// No description provided for @privacyPolicy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikası'**
  String get privacyPolicy;

  /// No description provided for @aboutDescription.
  ///
  /// In tr, this message translates to:
  /// **'Küreyi keşfet, bayrakları öğren ve kendini harita ve bayrak pratiğiyle sına. Globsi internet olmadan çalışır; reklamlar için bağlantı kullanılır.'**
  String get aboutDescription;

  /// No description provided for @aboutDataSources.
  ///
  /// In tr, this message translates to:
  /// **'Harita verisi: Natural Earth (kamu malı). Bayraklar: flag-icons (MIT) ve Wikimedia Commons (kamu malı). Nüfus, yüzölçümü, para birimi, dil ve futbolcular: Wikidata (CC0). Ayrıntılar lisanslar sayfasında.'**
  String get aboutDataSources;

  /// No description provided for @menuNeighborPractice.
  ///
  /// In tr, this message translates to:
  /// **'Sınır Komşuları'**
  String get menuNeighborPractice;

  /// No description provided for @menuNeighborPracticeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu ülkenin komşuları hangileri?'**
  String get menuNeighborPracticeSubtitle;

  /// No description provided for @neighborQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Kara sınırı komşularını seç'**
  String get neighborQuestion;

  /// No description provided for @neighborCountHint.
  ///
  /// In tr, this message translates to:
  /// **'{count} kara komşusu var'**
  String neighborCountHint(int count);

  /// No description provided for @neighborConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get neighborConfirm;

  /// No description provided for @neighborResult.
  ///
  /// In tr, this message translates to:
  /// **'{found} / {total} komşu bulundu, {wrong} yanlış seçim'**
  String neighborResult(int found, int total, int wrong);

  /// No description provided for @neighborAccuracy.
  ///
  /// In tr, this message translates to:
  /// **'Doğruluk: {percent}'**
  String neighborAccuracy(String percent);

  /// No description provided for @neighborLegendCorrect.
  ///
  /// In tr, this message translates to:
  /// **'Doğru'**
  String get neighborLegendCorrect;

  /// No description provided for @neighborLegendWrong.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış'**
  String get neighborLegendWrong;

  /// No description provided for @neighborLegendMissed.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırılan'**
  String get neighborLegendMissed;

  /// No description provided for @neighborPerfectCount.
  ///
  /// In tr, this message translates to:
  /// **'Tam isabet: {count}'**
  String neighborPerfectCount(int count);

  /// No description provided for @neighborIslandsNote.
  ///
  /// In tr, this message translates to:
  /// **'Kara komşusu olmayan ada ülkeleri bu modda sorulmaz.'**
  String get neighborIslandsNote;

  /// No description provided for @summaryAverageAccuracy.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama doğruluk: {percent}'**
  String summaryAverageAccuracy(String percent);

  /// No description provided for @summaryNeighborDetail.
  ///
  /// In tr, this message translates to:
  /// **'{found} / {total} bulundu, {wrong} yanlış'**
  String summaryNeighborDetail(int found, int total, int wrong);

  /// No description provided for @menuParty.
  ///
  /// In tr, this message translates to:
  /// **'Ekip Modu'**
  String get menuParty;

  /// No description provided for @partyPlayersQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Kaç kişi oynayacaksınız?'**
  String get partyPlayersQuestion;

  /// No description provided for @partyPlayersRange.
  ///
  /// In tr, this message translates to:
  /// **'{min}–{max} oyuncu'**
  String partyPlayersRange(int min, int max);

  /// No description provided for @partyDecrease.
  ///
  /// In tr, this message translates to:
  /// **'Azalt'**
  String get partyDecrease;

  /// No description provided for @partyIncrease.
  ///
  /// In tr, this message translates to:
  /// **'Artır'**
  String get partyIncrease;

  /// No description provided for @partyIncludeHard.
  ///
  /// In tr, this message translates to:
  /// **'Zor ülkeler de çıksın'**
  String get partyIncludeHard;

  /// No description provided for @partyHowTo.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl oynanır?'**
  String get partyHowTo;

  /// No description provided for @partyRules.
  ///
  /// In tr, this message translates to:
  /// **'Bir kişi gizlice Ajan olur, diğerleri Subay. Subaylar aynı ülkeyi görür, Ajan görmez.\nEkrana gelen soruları herkes sırayla, ülkenin adını söylemeden cevaplar.\n3. sorudan sonra her sorunun ardından oylama yapılır ve Ajan olduğu düşünülen kişi elenir. Oylar eşitse ya da emin değilseniz pas geçebilirsiniz.\nAjan elenirse ülkeyi tahmin eder: bilirse Ajan, bilemezse Subaylar kazanır. Tek Subay kalırsa Ajan kazanır.'**
  String get partyRules;

  /// No description provided for @partyThreePlayersNote.
  ///
  /// In tr, this message translates to:
  /// **'3 kişide ilk yanlış elemede Ajan kazanır.'**
  String get partyThreePlayersNote;

  /// No description provided for @partyIntro.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu kimse görmeyecek şekilde tutun. Sırayla her birinize bir rol verilecek.'**
  String get partyIntro;

  /// No description provided for @partyPlayer.
  ///
  /// In tr, this message translates to:
  /// **'{number}. oyuncu'**
  String partyPlayer(int number);

  /// No description provided for @partyRoleOfficer.
  ///
  /// In tr, this message translates to:
  /// **'Subaysın'**
  String get partyRoleOfficer;

  /// No description provided for @partyRoleOfficerHint.
  ///
  /// In tr, this message translates to:
  /// **'Ajan hariç herkesin ülkesi bu. Soruları ülkeyi ele vermeden cevapla ve Ajanı bul.'**
  String get partyRoleOfficerHint;

  /// No description provided for @partyRoleAgent.
  ///
  /// In tr, this message translates to:
  /// **'Ajansın'**
  String get partyRoleAgent;

  /// No description provided for @partyRoleAgentHint.
  ///
  /// In tr, this message translates to:
  /// **'Ülkeyi bilmiyorsun. Diğerlerinin cevaplarından tahmin et ve belli etme. Elenirsen ülkeyi doğru tahmin ederek yine kazanabilirsin.'**
  String get partyRoleAgentHint;

  /// No description provided for @partyStartGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyuna Başla'**
  String get partyStartGame;

  /// No description provided for @partyPassPhone.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu sıradaki oyuncuya ver'**
  String get partyPassPhone;

  /// No description provided for @partyQuestionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Soru {number}'**
  String partyQuestionTitle(int number);

  /// No description provided for @partyAnswerHint.
  ///
  /// In tr, this message translates to:
  /// **'Herkes sırayla cevaplasın.'**
  String get partyAnswerHint;

  /// No description provided for @partyRemaining.
  ///
  /// In tr, this message translates to:
  /// **'Oyunda kalanlar: {players}'**
  String partyRemaining(String players);

  /// No description provided for @partyVoteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oylama zamanı'**
  String get partyVoteTitle;

  /// No description provided for @partyVoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Ajan olduğunu düşündüğünüz kişiyi seçin. Oylar eşitse pas geçin.'**
  String get partyVoteHint;

  /// No description provided for @partyPass.
  ///
  /// In tr, this message translates to:
  /// **'Pas / eşitlik'**
  String get partyPass;

  /// No description provided for @partyEliminateConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{player} elensin mi?'**
  String partyEliminateConfirm(String player);

  /// No description provided for @partyEliminate.
  ///
  /// In tr, this message translates to:
  /// **'Ele'**
  String get partyEliminate;

  /// No description provided for @partyWasOfficer.
  ///
  /// In tr, this message translates to:
  /// **'{player} bir Subaydı.'**
  String partyWasOfficer(String player);

  /// No description provided for @partyWasAgent.
  ///
  /// In tr, this message translates to:
  /// **'{player} Ajandı!'**
  String partyWasAgent(String player);

  /// No description provided for @partyAgentGuessHint.
  ///
  /// In tr, this message translates to:
  /// **'Son şans: ülkeyi doğru tahmin edersen kazanırsın.'**
  String get partyAgentGuessHint;

  /// No description provided for @partyGuessButton.
  ///
  /// In tr, this message translates to:
  /// **'Ülkeyi seç'**
  String get partyGuessButton;

  /// No description provided for @partyOfficersWin.
  ///
  /// In tr, this message translates to:
  /// **'Subaylar kazandı!'**
  String get partyOfficersWin;

  /// No description provided for @partyAgentWins.
  ///
  /// In tr, this message translates to:
  /// **'Ajan kazandı!'**
  String get partyAgentWins;

  /// No description provided for @partyOneOfficerLeft.
  ///
  /// In tr, this message translates to:
  /// **'Tek Subay kaldı.'**
  String get partyOneOfficerLeft;

  /// No description provided for @partyAgentWas.
  ///
  /// In tr, this message translates to:
  /// **'Ajan: {player}'**
  String partyAgentWas(String player);

  /// No description provided for @partyCountryWas.
  ///
  /// In tr, this message translates to:
  /// **'Ülke'**
  String get partyCountryWas;

  /// No description provided for @partyAgentGuessed.
  ///
  /// In tr, this message translates to:
  /// **'Ajanın tahmini: {name}'**
  String partyAgentGuessed(String name);

  /// No description provided for @partyQuitTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyundan çıkılsın mı?'**
  String get partyQuitTitle;

  /// No description provided for @partyQuitBody.
  ///
  /// In tr, this message translates to:
  /// **'Oyun sona erecek.'**
  String get partyQuitBody;

  /// No description provided for @partyRoleHidden.
  ///
  /// In tr, this message translates to:
  /// **'Rol gizlendi.'**
  String get partyRoleHidden;

  /// No description provided for @partyShowRole.
  ///
  /// In tr, this message translates to:
  /// **'Rolü göster'**
  String get partyShowRole;

  /// No description provided for @menuCapitalPractice.
  ///
  /// In tr, this message translates to:
  /// **'Başkent Pratiği'**
  String get menuCapitalPractice;

  /// No description provided for @menuCapitalPracticeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu ülkenin başkenti neresi?'**
  String get menuCapitalPracticeSubtitle;

  /// No description provided for @capitalQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Başkenti neresi?'**
  String get capitalQuestion;

  /// No description provided for @menuFindPractice.
  ///
  /// In tr, this message translates to:
  /// **'Haritada Bul'**
  String get menuFindPractice;

  /// No description provided for @menuFindPracticeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Ülkeyi kürede bul'**
  String get menuFindPracticeSubtitle;

  /// No description provided for @findQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Bu ülkeyi kürede bul'**
  String get findQuestion;

  /// No description provided for @findHint.
  ///
  /// In tr, this message translates to:
  /// **'Ülkeye dokun, sonra onayla'**
  String get findHint;

  /// No description provided for @findPicked.
  ///
  /// In tr, this message translates to:
  /// **'Ülke seçildi. Onayla ya da başka bir ülkeye dokun'**
  String get findPicked;

  /// No description provided for @findHintContinent.
  ///
  /// In tr, this message translates to:
  /// **'Kıtayı göster'**
  String get findHintContinent;

  /// No description provided for @findHintShown.
  ///
  /// In tr, this message translates to:
  /// **'İpucu: {continent} (çerçeveli)'**
  String findHintShown(String continent);

  /// No description provided for @findWrong.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış. Seçtiğin: {picked}'**
  String findWrong(String picked);

  /// No description provided for @menuDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günün Soruları'**
  String get menuDaily;

  /// No description provided for @dailyIntro.
  ///
  /// In tr, this message translates to:
  /// **'Herkese aynı 10 soru: bayrak, harita ve başkent karışık. Her gün yenilenir.'**
  String get dailyIntro;

  /// No description provided for @dailyStreak.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Henüz seri yok} other{{count} günlük seri}}'**
  String dailyStreak(int count);

  /// No description provided for @dailyDoneToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü skorun: {score}/{total}. Yarın yeni sorular!'**
  String dailyDoneToday(int score, int total);

  /// No description provided for @dailyDayDone.
  ///
  /// In tr, this message translates to:
  /// **'{date}: {score}/{total}'**
  String dailyDayDone(String date, int score, int total);

  /// No description provided for @dailyDayOpen.
  ///
  /// In tr, this message translates to:
  /// **'{date}: oynanmadı'**
  String dailyDayOpen(String date);

  /// No description provided for @badgesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get badgesTitle;

  /// No description provided for @badgesEarned.
  ///
  /// In tr, this message translates to:
  /// **'{earned}/{total} kazanıldı'**
  String badgesEarned(int earned, int total);

  /// No description provided for @badgeNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni rozet: {name}'**
  String badgeNew(String name);

  /// No description provided for @badgeProgress.
  ///
  /// In tr, this message translates to:
  /// **'{current}/{target}'**
  String badgeProgress(int current, int target);

  /// No description provided for @badgeFirstRound.
  ///
  /// In tr, this message translates to:
  /// **'İlk tur'**
  String get badgeFirstRound;

  /// No description provided for @badgeFirstRoundDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bir pratik turunu bitir'**
  String get badgeFirstRoundDesc;

  /// No description provided for @badgeRounds.
  ///
  /// In tr, this message translates to:
  /// **'{count} tur'**
  String badgeRounds(int count);

  /// No description provided for @badgeRoundsDesc.
  ///
  /// In tr, this message translates to:
  /// **'{count} pratik turu bitir'**
  String badgeRoundsDesc(int count);

  /// No description provided for @badgeCorrect.
  ///
  /// In tr, this message translates to:
  /// **'{count} doğru'**
  String badgeCorrect(int count);

  /// No description provided for @badgeCorrectDesc.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {count} doğru cevap ver'**
  String badgeCorrectDesc(int count);

  /// No description provided for @badgePerfect.
  ///
  /// In tr, this message translates to:
  /// **'Kusursuz'**
  String get badgePerfect;

  /// No description provided for @badgePerfectDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bir turu hatasız bitir'**
  String get badgePerfectDesc;

  /// No description provided for @badgeContinentFlags.
  ///
  /// In tr, this message translates to:
  /// **'{continent} bayrakları'**
  String badgeContinentFlags(String continent);

  /// No description provided for @badgeContinentFlagsDesc.
  ///
  /// In tr, this message translates to:
  /// **'{continent} ülkelerinin hepsinin bayrağını en az bir kez doğru bil'**
  String badgeContinentFlagsDesc(String continent);

  /// No description provided for @badgeWorldFlags.
  ///
  /// In tr, this message translates to:
  /// **'Dünya bayrakları'**
  String get badgeWorldFlags;

  /// No description provided for @badgeWorldFlagsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Tüm ülkelerin bayrağını en az bir kez doğru bil'**
  String get badgeWorldFlagsDesc;

  /// No description provided for @badgeMap.
  ///
  /// In tr, this message translates to:
  /// **'Harita kâşifi'**
  String get badgeMap;

  /// No description provided for @badgeMapDesc.
  ///
  /// In tr, this message translates to:
  /// **'{count} farklı ülkeyi haritada doğru bil'**
  String badgeMapDesc(int count);

  /// No description provided for @badgeCapitals.
  ///
  /// In tr, this message translates to:
  /// **'Başkent uzmanı'**
  String get badgeCapitals;

  /// No description provided for @badgeCapitalsDesc.
  ///
  /// In tr, this message translates to:
  /// **'{count} farklı başkenti doğru bil'**
  String badgeCapitalsDesc(int count);

  /// No description provided for @badgeNeighbors.
  ///
  /// In tr, this message translates to:
  /// **'Sınır bekçisi'**
  String get badgeNeighbors;

  /// No description provided for @badgeNeighborsDesc.
  ///
  /// In tr, this message translates to:
  /// **'{count} farklı ülkenin komşularını eksiksiz bil'**
  String badgeNeighborsDesc(int count);

  /// No description provided for @badgeStreak.
  ///
  /// In tr, this message translates to:
  /// **'{count} günlük seri'**
  String badgeStreak(int count);

  /// No description provided for @badgeStreakDesc.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorularını {count} gün üst üste tamamla'**
  String badgeStreakDesc(int count);

  /// No description provided for @modeFlagPick.
  ///
  /// In tr, this message translates to:
  /// **'Bayrak Seçme'**
  String get modeFlagPick;

  /// No description provided for @modeOddNeighbor.
  ///
  /// In tr, this message translates to:
  /// **'Komşu Olmayan'**
  String get modeOddNeighbor;

  /// No description provided for @questionType.
  ///
  /// In tr, this message translates to:
  /// **'Soru tipi'**
  String get questionType;

  /// No description provided for @variantFlag.
  ///
  /// In tr, this message translates to:
  /// **'Bayrağı tanı'**
  String get variantFlag;

  /// No description provided for @variantFlagPick.
  ///
  /// In tr, this message translates to:
  /// **'Bayrağı seç'**
  String get variantFlagPick;

  /// No description provided for @variantNeighbors.
  ///
  /// In tr, this message translates to:
  /// **'Tüm komşular'**
  String get variantNeighbors;

  /// No description provided for @variantOddNeighbor.
  ///
  /// In tr, this message translates to:
  /// **'Komşu olmayan'**
  String get variantOddNeighbor;

  /// No description provided for @flagPickQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Bu ülkenin bayrağı hangisi?'**
  String get flagPickQuestion;

  /// No description provided for @oddNeighborQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Hangisi bu ülkenin komşusu değil?'**
  String get oddNeighborQuestion;

  /// No description provided for @flagOption.
  ///
  /// In tr, this message translates to:
  /// **'{number}. bayrak'**
  String flagOption(int number);

  /// No description provided for @flagPickWrong.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış. Seçtiğin bayrak: {name}'**
  String flagPickWrong(String name);

  /// No description provided for @oddNeighborNote.
  ///
  /// In tr, this message translates to:
  /// **'En az üç kara komşusu olan ülkeler sorulur.'**
  String get oddNeighborNote;

  /// No description provided for @menuFootball.
  ///
  /// In tr, this message translates to:
  /// **'Futbol'**
  String get menuFootball;

  /// No description provided for @menuFootballSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hangi futbolcu bu ülkenin?'**
  String get menuFootballSubtitle;

  /// No description provided for @footballQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Hangisi bu ülkenin milli takımında oynadı?'**
  String get footballQuestion;

  /// No description provided for @footballNote.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca futbolcu verisi olan ülkeler sorulur. Oyuncu bilgileri Wikidata\'dan.'**
  String get footballNote;

  /// No description provided for @globeSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Dünya küresi'**
  String get globeSemantics;

  /// No description provided for @globeSemanticsHint.
  ///
  /// In tr, this message translates to:
  /// **'Ülke bulmak için arama düğmesini kullanın'**
  String get globeSemanticsHint;

  /// No description provided for @menuTurkeyMap.
  ///
  /// In tr, this message translates to:
  /// **'Türkiye Haritası'**
  String get menuTurkeyMap;

  /// No description provided for @menuTurkeyMapSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'İller, plakalar ve bölgeler'**
  String get menuTurkeyMapSubtitle;

  /// No description provided for @turkeyRecenter.
  ///
  /// In tr, this message translates to:
  /// **'Türkiye\'yi ortala'**
  String get turkeyRecenter;

  /// No description provided for @turkeyExploreHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir ile dokun: adı, plakası ve bölgesi görünür'**
  String get turkeyExploreHint;

  /// No description provided for @provinceDetails.
  ///
  /// In tr, this message translates to:
  /// **'Plaka {plate} · {region} Bölgesi'**
  String provinceDetails(int plate, String region);

  /// No description provided for @regionMarmara.
  ///
  /// In tr, this message translates to:
  /// **'Marmara'**
  String get regionMarmara;

  /// No description provided for @regionAegean.
  ///
  /// In tr, this message translates to:
  /// **'Ege'**
  String get regionAegean;

  /// No description provided for @regionMediterranean.
  ///
  /// In tr, this message translates to:
  /// **'Akdeniz'**
  String get regionMediterranean;

  /// No description provided for @regionCentralAnatolia.
  ///
  /// In tr, this message translates to:
  /// **'İç Anadolu'**
  String get regionCentralAnatolia;

  /// No description provided for @regionBlackSea.
  ///
  /// In tr, this message translates to:
  /// **'Karadeniz'**
  String get regionBlackSea;

  /// No description provided for @regionEasternAnatolia.
  ///
  /// In tr, this message translates to:
  /// **'Doğu Anadolu'**
  String get regionEasternAnatolia;

  /// No description provided for @regionSoutheasternAnatolia.
  ///
  /// In tr, this message translates to:
  /// **'Güneydoğu Anadolu'**
  String get regionSoutheasternAnatolia;

  /// No description provided for @menuExam.
  ///
  /// In tr, this message translates to:
  /// **'YKS/KPSS Coğrafya'**
  String get menuExam;

  /// No description provided for @menuExamSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'İller, iklim, tarım, göller, dağlar'**
  String get menuExamSubtitle;

  /// No description provided for @examIntro.
  ///
  /// In tr, this message translates to:
  /// **'Türkiye coğrafyasından 10 soru: haritada gösterilen yeri bil, haritada bul ya da şıklardan seç.'**
  String get examIntro;

  /// No description provided for @examTopics.
  ///
  /// In tr, this message translates to:
  /// **'Konular'**
  String get examTopics;

  /// No description provided for @examSelectAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü seç'**
  String get examSelectAll;

  /// No description provided for @examSelectNone.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get examSelectNone;

  /// No description provided for @examPickTopic.
  ///
  /// In tr, this message translates to:
  /// **'En az bir konu seç'**
  String get examPickTopic;

  /// No description provided for @examFindHint.
  ///
  /// In tr, this message translates to:
  /// **'Haritada bir ile dokun, sonra onayla'**
  String get examFindHint;

  /// No description provided for @examPicked.
  ///
  /// In tr, this message translates to:
  /// **'İl seçildi. Onayla ya da başka bir ile dokun'**
  String get examPicked;

  /// No description provided for @examAnswerWas.
  ///
  /// In tr, this message translates to:
  /// **'Doğru cevap: {answer}'**
  String examAnswerWas(String answer);

  /// No description provided for @examChangeTopics.
  ///
  /// In tr, this message translates to:
  /// **'Konuları değiştir'**
  String get examChangeTopics;

  /// No description provided for @menuDailyCard.
  ///
  /// In tr, this message translates to:
  /// **'10 soru, herkese aynı'**
  String get menuDailyCard;

  /// No description provided for @menuDailyCardDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {score}/{total} yaptın'**
  String menuDailyCardDone(int score, int total);

  /// No description provided for @menuDailyCardHint.
  ///
  /// In tr, this message translates to:
  /// **'Bayrak, harita ve başkent karışık'**
  String get menuDailyCardHint;

  /// No description provided for @menuDailyCardTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın yeni sorular gelecek'**
  String get menuDailyCardTomorrow;

  /// No description provided for @menuTeamCard.
  ///
  /// In tr, this message translates to:
  /// **'Aranızdaki Ajan kim?'**
  String get menuTeamCard;

  /// No description provided for @menuTeamCardHint.
  ///
  /// In tr, this message translates to:
  /// **'3–12 kişi, tek telefon'**
  String get menuTeamCardHint;

  /// No description provided for @examTopicAccuracy.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} doğru'**
  String examTopicAccuracy(int percent);

  /// No description provided for @examTopicNew.
  ///
  /// In tr, this message translates to:
  /// **'Henüz sorulmadı'**
  String get examTopicNew;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
