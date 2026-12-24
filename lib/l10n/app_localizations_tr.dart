// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Globsi';

  @override
  String get menuSectionLearn => 'Öğrenme Modları';

  @override
  String get menuSectionPractice => 'Pratik Modları';

  @override
  String get menuExplore => 'Keşfet';

  @override
  String get menuExploreSubtitle => 'Küreyi döndür, ülkeleri tanı';

  @override
  String get menuFlagsLearn => 'Bayrakları Öğren';

  @override
  String get menuFlagsLearnSubtitle => 'Liste ve kart çevirme';

  @override
  String get menuMapPractice => 'Harita Pratiği';

  @override
  String get menuMapPracticeSubtitle => 'Vurgulanan ülke hangisi?';

  @override
  String get menuFlagPractice => 'Bayrak Pratiği';

  @override
  String get menuFlagPracticeSubtitle => 'Bu bayrak hangi ülkenin?';

  @override
  String get settings => 'Ayarlar';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageSystem => 'Sistem dili';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem teması';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get comingSoon => 'Yakında';

  @override
  String get continentAfrica => 'Afrika';

  @override
  String get continentAsia => 'Asya';

  @override
  String get continentEurope => 'Avrupa';

  @override
  String get continentNorthAmerica => 'Kuzey Amerika';

  @override
  String get continentSouthAmerica => 'Güney Amerika';

  @override
  String get continentOceania => 'Okyanusya';

  @override
  String get statusObserver => 'BM gözlemci devlet';

  @override
  String get statusPartiallyRecognized => 'Kısmen tanınan devlet';

  @override
  String get infoCapital => 'Başkent';

  @override
  String get infoContinent => 'Kıta';

  @override
  String get infoPopulation => 'Nüfus';

  @override
  String infoPopulationValue(String number, String year) {
    return '$number ($year)';
  }

  @override
  String get infoArea => 'Yüzölçümü';

  @override
  String infoAreaValue(String number) {
    return '$number km²';
  }

  @override
  String infoCurrency(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Para birimi',
    );
    return '$_temp0';
  }

  @override
  String infoLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resmî dil',
    );
    return '$_temp0';
  }

  @override
  String get infoMore => 'Daha fazla bilgi';

  @override
  String get infoLess => 'Daha az bilgi';

  @override
  String get close => 'Kapat';

  @override
  String get zoomIn => 'Yakınlaştır';

  @override
  String get searchCountries => 'Ülke ara';

  @override
  String get searchClear => 'Temizle';

  @override
  String get searchNoResults => 'Eşleşen ülke yok.';

  @override
  String get zoomOut => 'Uzaklaştır';

  @override
  String get loadError => 'Veriler yüklenemedi.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get flagsTabList => 'Liste';

  @override
  String get flagsTabCards => 'Kartlar';

  @override
  String get filterAll => 'Tümü';

  @override
  String get shuffle => 'Karıştır';

  @override
  String get previous => 'Önceki';

  @override
  String get next => 'Sonraki';

  @override
  String cardPosition(int index, int total) {
    return '$index / $total';
  }

  @override
  String get tapToReveal => 'Ülkeyi görmek için dokun';

  @override
  String get showOnGlobe => 'Kürede göster';

  @override
  String get practiceContinents => 'Kıtalar';

  @override
  String get practiceDifficulty => 'Zorluk';

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyMedium => 'Orta';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get difficultyMixed => 'Karışık';

  @override
  String get practiceSimilar => 'Benzer şıklar';

  @override
  String get practiceSimilarHint =>
      'Yanlış şıklar benzer bayraklardan, komşulardan veya aynı kıtadan seçilir';

  @override
  String practicePoolCount(int count) {
    return '$count ülke bu filtrelere uyuyor';
  }

  @override
  String practiceShortened(int count) {
    return 'Tur $count soruya kısaltılacak.';
  }

  @override
  String practiceShortenedStarted(int count) {
    return 'Bu filtrelerle yalnızca $count soru var.';
  }

  @override
  String get practiceNoCountries => 'Bu filtrelere uyan ülke yok.';

  @override
  String get practiceStart => 'Başla';

  @override
  String get mapQuestion => 'Vurgulanan ülke hangisi?';

  @override
  String get flagQuestion => 'Bu bayrak hangi ülkenin?';

  @override
  String questionProgress(int index, int total) {
    return 'Soru $index / $total';
  }

  @override
  String scoreLabel(int score) {
    return 'Puan: $score';
  }

  @override
  String get answerCorrect => 'Doğru!';

  @override
  String answerWrong(String name) {
    return 'Yanlış. Doğru cevap: $name';
  }

  @override
  String get continueButton => 'Devam';

  @override
  String get seeResults => 'Sonuçları gör';

  @override
  String summaryScore(int score, int total) {
    return '$score / $total';
  }

  @override
  String get summaryGreat => 'Harika!';

  @override
  String get summaryGood => 'İyi iş!';

  @override
  String get summaryKeepGoing => 'Pratik yapmaya devam!';

  @override
  String get summaryMistakes => 'Yanlışların';

  @override
  String get summaryNoMistakes => 'Hiç yanlış yok!';

  @override
  String summaryYourAnswer(String name) {
    return 'Senin cevabın: $name';
  }

  @override
  String get playAgain => 'Tekrar oyna';

  @override
  String get mainMenu => 'Ana menü';

  @override
  String get changeFilters => 'Filtreleri değiştir';

  @override
  String get quitRoundTitle => 'Turdan çıkılsın mı?';

  @override
  String get quitRoundBody => 'Bu turdaki ilerlemen kaybolacak.';

  @override
  String get quitRoundConfirm => 'Çık';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get summaryNewBest => 'Yeni en iyi skor!';

  @override
  String get statsTitle => 'İstatistikler';

  @override
  String get statsEmpty =>
      'Henüz tamamlanmış tur yok. Bir pratik turunu bitirdiğinde istatistiklerin burada görünür.';

  @override
  String get statsRounds => 'Tamamlanan tur';

  @override
  String get statsAccuracy => 'Doğruluk';

  @override
  String statsAnswers(int correct, int total) {
    return '$total sorudan $correct doğru';
  }

  @override
  String get statsMostMissed => 'En çok karıştırılanlar';

  @override
  String statsMissedCount(int wrong, int correct) {
    return '$wrong yanlış, $correct doğru';
  }

  @override
  String get statsBestScores => 'En iyi skorlar';

  @override
  String get filterSimilarShort => 'benzer şıklar';

  @override
  String get filterRandomShort => 'rastgele şıklar';

  @override
  String get settingsGeneral => 'Genel';

  @override
  String get settingsSound => 'Ses efektleri';

  @override
  String get settingsSoundHint =>
      'Dokunma, doğru/yanlış ve açılış sesleri. Telefon sessizdeyse çalmaz.';

  @override
  String get settingsResetStats => 'İstatistikleri sıfırla';

  @override
  String get settingsResetStatsHint =>
      'Tüm doğru/yanlış sayıları ve en iyi skorlar silinir';

  @override
  String get resetStatsTitle => 'İstatistikler sıfırlansın mı?';

  @override
  String get resetStatsBody =>
      'Tüm pratik geçmişin silinecek. Bu işlem geri alınamaz.';

  @override
  String get resetStatsConfirm => 'Sıfırla';

  @override
  String get statsResetDone => 'İstatistikler sıfırlandı.';

  @override
  String get settingsPrivacy => 'Gizlilik seçenekleri';

  @override
  String get settingsPrivacyHint =>
      'Reklam ve veri onayı tercihlerini değiştir';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get aboutDescription =>
      'Küreyi keşfet, bayrakları öğren ve kendini harita ve bayrak pratiğiyle sına. Globsi internet olmadan çalışır; reklamlar için bağlantı kullanılır.';

  @override
  String get aboutDataSources =>
      'Harita verisi: Natural Earth (kamu malı). Bayraklar: flag-icons (MIT) ve Wikimedia Commons (kamu malı). Nüfus, yüzölçümü, para birimi, dil ve futbolcular: Wikidata (CC0). Ayrıntılar lisanslar sayfasında.';

  @override
  String get menuNeighborPractice => 'Sınır Komşuları';

  @override
  String get menuNeighborPracticeSubtitle => 'Bu ülkenin komşuları hangileri?';

  @override
  String get neighborQuestion => 'Kara sınırı komşularını seç';

  @override
  String neighborCountHint(int count) {
    return '$count kara komşusu var';
  }

  @override
  String get neighborConfirm => 'Onayla';

  @override
  String neighborResult(int found, int total, int wrong) {
    return '$found / $total komşu bulundu, $wrong yanlış seçim';
  }

  @override
  String neighborAccuracy(String percent) {
    return 'Doğruluk: $percent';
  }

  @override
  String get neighborLegendCorrect => 'Doğru';

  @override
  String get neighborLegendWrong => 'Yanlış';

  @override
  String get neighborLegendMissed => 'Kaçırılan';

  @override
  String neighborPerfectCount(int count) {
    return 'Tam isabet: $count';
  }

  @override
  String get neighborIslandsNote =>
      'Kara komşusu olmayan ada ülkeleri bu modda sorulmaz.';

  @override
  String summaryAverageAccuracy(String percent) {
    return 'Ortalama doğruluk: $percent';
  }

  @override
  String summaryNeighborDetail(int found, int total, int wrong) {
    return '$found / $total bulundu, $wrong yanlış';
  }

  @override
  String get menuParty => 'Ekip Modu';

  @override
  String get partyPlayersQuestion => 'Kaç kişi oynayacaksınız?';

  @override
  String partyPlayersRange(int min, int max) {
    return '$min–$max oyuncu';
  }

  @override
  String get partyDecrease => 'Azalt';

  @override
  String get partyIncrease => 'Artır';

  @override
  String get partyIncludeHard => 'Zor ülkeler de çıksın';

  @override
  String get partyHowTo => 'Nasıl oynanır?';

  @override
  String get partyRules =>
      'Bir kişi gizlice Ajan olur, diğerleri Subay. Subaylar aynı ülkeyi görür, Ajan görmez.\nEkrana gelen soruları herkes sırayla, ülkenin adını söylemeden cevaplar.\n3. sorudan sonra her sorunun ardından oylama yapılır ve Ajan olduğu düşünülen kişi elenir. Oylar eşitse ya da emin değilseniz pas geçebilirsiniz.\nAjan elenirse ülkeyi tahmin eder: bilirse Ajan, bilemezse Subaylar kazanır. Tek Subay kalırsa Ajan kazanır.';

  @override
  String get partyThreePlayersNote =>
      '3 kişide ilk yanlış elemede Ajan kazanır.';

  @override
  String get partyIntro =>
      'Telefonu kimse görmeyecek şekilde tutun. Sırayla her birinize bir rol verilecek.';

  @override
  String partyPlayer(int number) {
    return '$number. oyuncu';
  }

  @override
  String get partyRoleOfficer => 'Subaysın';

  @override
  String get partyRoleOfficerHint =>
      'Ajan hariç herkesin ülkesi bu. Soruları ülkeyi ele vermeden cevapla ve Ajanı bul.';

  @override
  String get partyRoleAgent => 'Ajansın';

  @override
  String get partyRoleAgentHint =>
      'Ülkeyi bilmiyorsun. Diğerlerinin cevaplarından tahmin et ve belli etme. Elenirsen ülkeyi doğru tahmin ederek yine kazanabilirsin.';

  @override
  String get partyStartGame => 'Oyuna Başla';

  @override
  String get partyPassPhone => 'Telefonu sıradaki oyuncuya ver';

  @override
  String partyQuestionTitle(int number) {
    return 'Soru $number';
  }

  @override
  String get partyAnswerHint => 'Herkes sırayla cevaplasın.';

  @override
  String partyRemaining(String players) {
    return 'Oyunda kalanlar: $players';
  }

  @override
  String get partyVoteTitle => 'Oylama zamanı';

  @override
  String get partyVoteHint =>
      'Ajan olduğunu düşündüğünüz kişiyi seçin. Oylar eşitse pas geçin.';

  @override
  String get partyPass => 'Pas / eşitlik';

  @override
  String partyEliminateConfirm(String player) {
    return '$player elensin mi?';
  }

  @override
  String get partyEliminate => 'Ele';

  @override
  String partyWasOfficer(String player) {
    return '$player bir Subaydı.';
  }

  @override
  String partyWasAgent(String player) {
    return '$player Ajandı!';
  }

  @override
  String get partyAgentGuessHint =>
      'Son şans: ülkeyi doğru tahmin edersen kazanırsın.';

  @override
  String get partyGuessButton => 'Ülkeyi seç';

  @override
  String get partyOfficersWin => 'Subaylar kazandı!';

  @override
  String get partyAgentWins => 'Ajan kazandı!';

  @override
  String get partyOneOfficerLeft => 'Tek Subay kaldı.';

  @override
  String partyAgentWas(String player) {
    return 'Ajan: $player';
  }

  @override
  String get partyCountryWas => 'Ülke';

  @override
  String partyAgentGuessed(String name) {
    return 'Ajanın tahmini: $name';
  }

  @override
  String get partyQuitTitle => 'Oyundan çıkılsın mı?';

  @override
  String get partyQuitBody => 'Oyun sona erecek.';

  @override
  String get partyRoleHidden => 'Rol gizlendi.';

  @override
  String get partyShowRole => 'Rolü göster';

  @override
  String get menuCapitalPractice => 'Başkent Pratiği';

  @override
  String get menuCapitalPracticeSubtitle => 'Bu ülkenin başkenti neresi?';

  @override
  String get capitalQuestion => 'Başkenti neresi?';

  @override
  String get menuFindPractice => 'Haritada Bul';

  @override
  String get menuFindPracticeSubtitle => 'Ülkeyi kürede bul';

  @override
  String get findQuestion => 'Bu ülkeyi kürede bul';

  @override
  String get findHint => 'Ülkeye dokun, sonra onayla';

  @override
  String get findPicked => 'Ülke seçildi. Onayla ya da başka bir ülkeye dokun';

  @override
  String get findHintContinent => 'Kıtayı göster';

  @override
  String findHintShown(String continent) {
    return 'İpucu: $continent (çerçeveli)';
  }

  @override
  String findWrong(String picked) {
    return 'Yanlış. Seçtiğin: $picked';
  }

  @override
  String get menuDaily => 'Günün Soruları';

  @override
  String get dailyIntro =>
      'Herkese aynı 10 soru: bayrak, harita ve başkent karışık. Her gün yenilenir.';

  @override
  String dailyStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük seri',
      zero: 'Henüz seri yok',
    );
    return '$_temp0';
  }

  @override
  String dailyDoneToday(int score, int total) {
    return 'Bugünkü skorun: $score/$total. Yarın yeni sorular!';
  }

  @override
  String dailyDayDone(String date, int score, int total) {
    return '$date: $score/$total';
  }

  @override
  String dailyDayOpen(String date) {
    return '$date: oynanmadı';
  }

  @override
  String get badgesTitle => 'Rozetler';

  @override
  String badgesEarned(int earned, int total) {
    return '$earned/$total kazanıldı';
  }

  @override
  String badgeNew(String name) {
    return 'Yeni rozet: $name';
  }

  @override
  String badgeProgress(int current, int target) {
    return '$current/$target';
  }

  @override
  String get badgeFirstRound => 'İlk tur';

  @override
  String get badgeFirstRoundDesc => 'Bir pratik turunu bitir';

  @override
  String badgeRounds(int count) {
    return '$count tur';
  }

  @override
  String badgeRoundsDesc(int count) {
    return '$count pratik turu bitir';
  }

  @override
  String badgeCorrect(int count) {
    return '$count doğru';
  }

  @override
  String badgeCorrectDesc(int count) {
    return 'Toplam $count doğru cevap ver';
  }

  @override
  String get badgePerfect => 'Kusursuz';

  @override
  String get badgePerfectDesc => 'Bir turu hatasız bitir';

  @override
  String badgeContinentFlags(String continent) {
    return '$continent bayrakları';
  }

  @override
  String badgeContinentFlagsDesc(String continent) {
    return '$continent ülkelerinin hepsinin bayrağını en az bir kez doğru bil';
  }

  @override
  String get badgeWorldFlags => 'Dünya bayrakları';

  @override
  String get badgeWorldFlagsDesc =>
      'Tüm ülkelerin bayrağını en az bir kez doğru bil';

  @override
  String get badgeMap => 'Harita kâşifi';

  @override
  String badgeMapDesc(int count) {
    return '$count farklı ülkeyi haritada doğru bil';
  }

  @override
  String get badgeCapitals => 'Başkent uzmanı';

  @override
  String badgeCapitalsDesc(int count) {
    return '$count farklı başkenti doğru bil';
  }

  @override
  String get badgeNeighbors => 'Sınır bekçisi';

  @override
  String badgeNeighborsDesc(int count) {
    return '$count farklı ülkenin komşularını eksiksiz bil';
  }

  @override
  String badgeStreak(int count) {
    return '$count günlük seri';
  }

  @override
  String badgeStreakDesc(int count) {
    return 'Günün sorularını $count gün üst üste tamamla';
  }

  @override
  String get modeFlagPick => 'Bayrak Seçme';

  @override
  String get modeOddNeighbor => 'Komşu Olmayan';

  @override
  String get questionType => 'Soru tipi';

  @override
  String get variantFlag => 'Bayrağı tanı';

  @override
  String get variantFlagPick => 'Bayrağı seç';

  @override
  String get variantNeighbors => 'Tüm komşular';

  @override
  String get variantOddNeighbor => 'Komşu olmayan';

  @override
  String get flagPickQuestion => 'Bu ülkenin bayrağı hangisi?';

  @override
  String get oddNeighborQuestion => 'Hangisi bu ülkenin komşusu değil?';

  @override
  String flagOption(int number) {
    return '$number. bayrak';
  }

  @override
  String flagPickWrong(String name) {
    return 'Yanlış. Seçtiğin bayrak: $name';
  }

  @override
  String get oddNeighborNote => 'En az üç kara komşusu olan ülkeler sorulur.';

  @override
  String get menuFootball => 'Futbol';

  @override
  String get menuFootballSubtitle => 'Hangi futbolcu bu ülkenin?';

  @override
  String get footballQuestion => 'Hangisi bu ülkenin milli takımında oynadı?';

  @override
  String get footballNote =>
      'Yalnızca futbolcu verisi olan ülkeler sorulur. Oyuncu bilgileri Wikidata\'dan.';

  @override
  String get globeSemantics => 'Dünya küresi';

  @override
  String get globeSemanticsHint => 'Ülke bulmak için arama düğmesini kullanın';

  @override
  String get menuTurkeyMap => 'Türkiye Haritası';

  @override
  String get menuTurkeyMapSubtitle => 'İller, plakalar ve bölgeler';

  @override
  String get turkeyRecenter => 'Türkiye\'yi ortala';

  @override
  String get turkeyExploreHint =>
      'Bir ile dokun: adı, plakası ve bölgesi görünür';

  @override
  String provinceDetails(int plate, String region) {
    return 'Plaka $plate · $region Bölgesi';
  }

  @override
  String get regionMarmara => 'Marmara';

  @override
  String get regionAegean => 'Ege';

  @override
  String get regionMediterranean => 'Akdeniz';

  @override
  String get regionCentralAnatolia => 'İç Anadolu';

  @override
  String get regionBlackSea => 'Karadeniz';

  @override
  String get regionEasternAnatolia => 'Doğu Anadolu';

  @override
  String get regionSoutheasternAnatolia => 'Güneydoğu Anadolu';

  @override
  String get menuExam => 'YKS/KPSS Coğrafya';

  @override
  String get menuExamSubtitle => 'İller, iklim, tarım, göller, dağlar';

  @override
  String get examIntro =>
      'Türkiye coğrafyasından 10 soru: haritada gösterilen yeri bil, haritada bul ya da şıklardan seç.';

  @override
  String get examTopics => 'Konular';

  @override
  String get examSelectAll => 'Tümünü seç';

  @override
  String get examSelectNone => 'Temizle';

  @override
  String get examPickTopic => 'En az bir konu seç';

  @override
  String get examFindHint => 'Haritada bir ile dokun, sonra onayla';

  @override
  String get examPicked => 'İl seçildi. Onayla ya da başka bir ile dokun';

  @override
  String examAnswerWas(String answer) {
    return 'Doğru cevap: $answer';
  }

  @override
  String get examChangeTopics => 'Konuları değiştir';

  @override
  String get menuDailyCard => '10 soru, herkese aynı';

  @override
  String menuDailyCardDone(int score, int total) {
    return 'Bugün $score/$total yaptın';
  }

  @override
  String get menuDailyCardHint => 'Bayrak, harita ve başkent karışık';

  @override
  String get menuDailyCardTomorrow => 'Yarın yeni sorular gelecek';

  @override
  String get menuTeamCard => 'Aranızdaki Ajan kim?';

  @override
  String get menuTeamCardHint => '3–12 kişi, tek telefon';

  @override
  String examTopicAccuracy(int percent) {
    return '%$percent doğru';
  }

  @override
  String get examTopicNew => 'Henüz sorulmadı';
}
