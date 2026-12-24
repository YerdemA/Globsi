// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Globsi';

  @override
  String get menuSectionLearn => 'Learning Modes';

  @override
  String get menuSectionPractice => 'Practice Modes';

  @override
  String get menuExplore => 'Explore';

  @override
  String get menuExploreSubtitle => 'Spin the globe, discover countries';

  @override
  String get menuFlagsLearn => 'Learn Flags';

  @override
  String get menuFlagsLearnSubtitle => 'List and flashcards';

  @override
  String get menuMapPractice => 'Map Practice';

  @override
  String get menuMapPracticeSubtitle => 'Which country is highlighted?';

  @override
  String get menuFlagPractice => 'Flag Practice';

  @override
  String get menuFlagPracticeSubtitle => 'Whose flag is this?';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get continentAfrica => 'Africa';

  @override
  String get continentAsia => 'Asia';

  @override
  String get continentEurope => 'Europe';

  @override
  String get continentNorthAmerica => 'North America';

  @override
  String get continentSouthAmerica => 'South America';

  @override
  String get continentOceania => 'Oceania';

  @override
  String get statusObserver => 'UN observer state';

  @override
  String get statusPartiallyRecognized => 'Partially recognized state';

  @override
  String get infoCapital => 'Capital';

  @override
  String get infoContinent => 'Continent';

  @override
  String get infoPopulation => 'Population';

  @override
  String infoPopulationValue(String number, String year) {
    return '$number ($year)';
  }

  @override
  String get infoArea => 'Area';

  @override
  String infoAreaValue(String number) {
    return '$number km²';
  }

  @override
  String infoCurrency(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Currencies',
      one: 'Currency',
    );
    return '$_temp0';
  }

  @override
  String infoLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Official languages',
      one: 'Official language',
    );
    return '$_temp0';
  }

  @override
  String get infoMore => 'More facts';

  @override
  String get infoLess => 'Fewer facts';

  @override
  String get close => 'Close';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get searchCountries => 'Search countries';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchNoResults => 'No matching countries.';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get loadError => 'Couldn\'t load the data.';

  @override
  String get retry => 'Retry';

  @override
  String get flagsTabList => 'List';

  @override
  String get flagsTabCards => 'Cards';

  @override
  String get filterAll => 'All';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String cardPosition(int index, int total) {
    return '$index / $total';
  }

  @override
  String get tapToReveal => 'Tap to reveal the country';

  @override
  String get showOnGlobe => 'Show on globe';

  @override
  String get practiceContinents => 'Continents';

  @override
  String get practiceDifficulty => 'Difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyMixed => 'Mixed';

  @override
  String get practiceSimilar => 'Similar choices';

  @override
  String get practiceSimilarHint =>
      'Wrong choices are similar flags, neighbours or from the same continent';

  @override
  String practicePoolCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count countries match these filters',
      one: '1 country matches these filters',
    );
    return '$_temp0';
  }

  @override
  String practiceShortened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The round will have only $count questions.',
      one: 'The round will have only 1 question.',
    );
    return '$_temp0';
  }

  @override
  String practiceShortenedStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count questions with these filters.',
      one: 'Only 1 question with these filters.',
    );
    return '$_temp0';
  }

  @override
  String get practiceNoCountries => 'No countries match these filters.';

  @override
  String get practiceStart => 'Start';

  @override
  String get mapQuestion => 'Which country is highlighted?';

  @override
  String get flagQuestion => 'Whose flag is this?';

  @override
  String questionProgress(int index, int total) {
    return 'Question $index of $total';
  }

  @override
  String scoreLabel(int score) {
    return 'Score: $score';
  }

  @override
  String get answerCorrect => 'Correct!';

  @override
  String answerWrong(String name) {
    return 'Wrong. The answer is $name.';
  }

  @override
  String get continueButton => 'Continue';

  @override
  String get seeResults => 'See results';

  @override
  String summaryScore(int score, int total) {
    return '$score / $total';
  }

  @override
  String get summaryGreat => 'Excellent!';

  @override
  String get summaryGood => 'Good job!';

  @override
  String get summaryKeepGoing => 'Keep practising!';

  @override
  String get summaryMistakes => 'Your mistakes';

  @override
  String get summaryNoMistakes => 'No mistakes!';

  @override
  String summaryYourAnswer(String name) {
    return 'Your answer: $name';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String get mainMenu => 'Main menu';

  @override
  String get changeFilters => 'Change filters';

  @override
  String get quitRoundTitle => 'Leave this round?';

  @override
  String get quitRoundBody => 'Your progress in this round will be lost.';

  @override
  String get quitRoundConfirm => 'Leave';

  @override
  String get cancel => 'Cancel';

  @override
  String get summaryNewBest => 'New best score!';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsEmpty =>
      'No rounds completed yet. Finish a practice round to see your stats here.';

  @override
  String get statsRounds => 'Rounds completed';

  @override
  String get statsAccuracy => 'Accuracy';

  @override
  String statsAnswers(int correct, int total) {
    return '$correct correct of $total';
  }

  @override
  String get statsMostMissed => 'Most confused';

  @override
  String statsMissedCount(int wrong, int correct) {
    return '$wrong wrong, $correct correct';
  }

  @override
  String get statsBestScores => 'Best scores';

  @override
  String get filterSimilarShort => 'similar choices';

  @override
  String get filterRandomShort => 'random choices';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsSound => 'Sound effects';

  @override
  String get settingsSoundHint =>
      'Taps, right/wrong answers and the opening. Silent when the phone is.';

  @override
  String get settingsResetStats => 'Reset statistics';

  @override
  String get settingsResetStatsHint =>
      'Deletes all answer counts and best scores';

  @override
  String get resetStatsTitle => 'Reset statistics?';

  @override
  String get resetStatsBody =>
      'Your whole practice history will be deleted. This can\'t be undone.';

  @override
  String get resetStatsConfirm => 'Reset';

  @override
  String get statsResetDone => 'Statistics reset.';

  @override
  String get settingsPrivacy => 'Privacy options';

  @override
  String get settingsPrivacyHint => 'Change your ad and data consent choices';

  @override
  String get settingsAbout => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get aboutDescription =>
      'Explore the globe, learn flags and test yourself with map and flag practice. Globsi works offline; ads use a connection.';

  @override
  String get aboutDataSources =>
      'Map data: Natural Earth (public domain). Flags: flag-icons (MIT) and Wikimedia Commons (public domain). Population, area, currency, languages and footballers: Wikidata (CC0). Details on the licenses page.';

  @override
  String get menuNeighborPractice => 'Neighbours';

  @override
  String get menuNeighborPracticeSubtitle =>
      'Which countries share its border?';

  @override
  String get neighborQuestion => 'Pick its land neighbours';

  @override
  String neighborCountHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It has $count land neighbours',
      one: 'It has 1 land neighbour',
    );
    return '$_temp0';
  }

  @override
  String get neighborConfirm => 'Confirm';

  @override
  String neighborResult(int found, int total, int wrong) {
    return 'Found $found of $total neighbours, $wrong wrong';
  }

  @override
  String neighborAccuracy(String percent) {
    return 'Accuracy: $percent';
  }

  @override
  String get neighborLegendCorrect => 'Correct';

  @override
  String get neighborLegendWrong => 'Wrong';

  @override
  String get neighborLegendMissed => 'Missed';

  @override
  String neighborPerfectCount(int count) {
    return 'Perfect: $count';
  }

  @override
  String get neighborIslandsNote =>
      'Island countries without land neighbours are not asked in this mode.';

  @override
  String summaryAverageAccuracy(String percent) {
    return 'Average accuracy: $percent';
  }

  @override
  String summaryNeighborDetail(int found, int total, int wrong) {
    return 'Found $found of $total, $wrong wrong';
  }

  @override
  String get menuParty => 'Team Mode';

  @override
  String get partyPlayersQuestion => 'How many players?';

  @override
  String partyPlayersRange(int min, int max) {
    return '$min–$max players';
  }

  @override
  String get partyDecrease => 'Fewer';

  @override
  String get partyIncrease => 'More';

  @override
  String get partyIncludeHard => 'Include hard countries';

  @override
  String get partyHowTo => 'How to play';

  @override
  String get partyRules =>
      'One player secretly becomes the agent, the others are officers. The officers see the same country; the agent doesn\'t.\nEveryone answers the questions on screen in turn, without naming the country.\nAfter the 3rd question, every question ends with a vote and the suspected agent is out. If the vote is tied or you are unsure, you can pass.\nA caught agent guesses the country: a right guess wins for the agent, a wrong one for the officers. If only one officer is left, the agent wins.';

  @override
  String get partyThreePlayersNote =>
      'With 3 players, the agent wins at the first wrong vote.';

  @override
  String get partyIntro =>
      'Hold the phone so nobody else can see it. Each of you will get a role in turn.';

  @override
  String partyPlayer(int number) {
    return 'Player $number';
  }

  @override
  String get partyRoleOfficer => 'You are an officer';

  @override
  String get partyRoleOfficerHint =>
      'This is everyone\'s country except the agent\'s. Answer without giving it away, and find the agent.';

  @override
  String get partyRoleAgent => 'You are the agent';

  @override
  String get partyRoleAgentHint =>
      'You don\'t know the country. Work it out from the others\' answers and don\'t give yourself away. If you are voted out, a right guess still wins.';

  @override
  String get partyStartGame => 'Start the game';

  @override
  String get partyPassPhone => 'Pass the phone to the next player';

  @override
  String partyQuestionTitle(int number) {
    return 'Question $number';
  }

  @override
  String get partyAnswerHint => 'Everyone answers in turn.';

  @override
  String partyRemaining(String players) {
    return 'Still playing: $players';
  }

  @override
  String get partyVoteTitle => 'Time to vote';

  @override
  String get partyVoteHint =>
      'Pick who you think is the agent. If the vote is tied, pass.';

  @override
  String get partyPass => 'Pass / tie';

  @override
  String partyEliminateConfirm(String player) {
    return 'Vote out $player?';
  }

  @override
  String get partyEliminate => 'Vote out';

  @override
  String partyWasOfficer(String player) {
    return '$player was an officer.';
  }

  @override
  String partyWasAgent(String player) {
    return '$player was the agent!';
  }

  @override
  String get partyAgentGuessHint =>
      'Last chance: guess the country right to win.';

  @override
  String get partyGuessButton => 'Pick the country';

  @override
  String get partyOfficersWin => 'The officers win!';

  @override
  String get partyAgentWins => 'The agent wins!';

  @override
  String get partyOneOfficerLeft => 'Only one officer is left.';

  @override
  String partyAgentWas(String player) {
    return 'The agent: $player';
  }

  @override
  String get partyCountryWas => 'The country';

  @override
  String partyAgentGuessed(String name) {
    return 'The agent\'s guess: $name';
  }

  @override
  String get partyQuitTitle => 'Leave the game?';

  @override
  String get partyQuitBody => 'The game will end.';

  @override
  String get partyRoleHidden => 'Role hidden.';

  @override
  String get partyShowRole => 'Show role';

  @override
  String get menuCapitalPractice => 'Capital Practice';

  @override
  String get menuCapitalPracticeSubtitle => 'What is this country\'s capital?';

  @override
  String get capitalQuestion => 'What is its capital?';

  @override
  String get menuFindPractice => 'Find on Map';

  @override
  String get menuFindPracticeSubtitle => 'Find the country on the globe';

  @override
  String get findQuestion => 'Find this country on the globe';

  @override
  String get findHint => 'Tap the country, then confirm';

  @override
  String get findPicked => 'Country picked. Confirm, or tap another one';

  @override
  String get findHintContinent => 'Show the continent';

  @override
  String findHintShown(String continent) {
    return 'Hint: $continent (outlined)';
  }

  @override
  String findWrong(String picked) {
    return 'Wrong. You picked $picked.';
  }

  @override
  String get menuDaily => 'Today\'s Questions';

  @override
  String get dailyIntro =>
      'The same 10 questions for everyone: flags, map and capitals mixed. New every day.';

  @override
  String dailyStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String dailyDoneToday(int score, int total) {
    return 'Today\'s score: $score/$total. New questions tomorrow!';
  }

  @override
  String dailyDayDone(String date, int score, int total) {
    return '$date: $score/$total';
  }

  @override
  String dailyDayOpen(String date) {
    return '$date: not played';
  }

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgesEarned(int earned, int total) {
    return '$earned of $total earned';
  }

  @override
  String badgeNew(String name) {
    return 'New badge: $name';
  }

  @override
  String badgeProgress(int current, int target) {
    return '$current/$target';
  }

  @override
  String get badgeFirstRound => 'First round';

  @override
  String get badgeFirstRoundDesc => 'Finish a practice round';

  @override
  String badgeRounds(int count) {
    return '$count rounds';
  }

  @override
  String badgeRoundsDesc(int count) {
    return 'Finish $count practice rounds';
  }

  @override
  String badgeCorrect(int count) {
    return '$count correct';
  }

  @override
  String badgeCorrectDesc(int count) {
    return 'Give $count correct answers in total';
  }

  @override
  String get badgePerfect => 'Flawless';

  @override
  String get badgePerfectDesc => 'Finish a round without a mistake';

  @override
  String badgeContinentFlags(String continent) {
    return '$continent flags';
  }

  @override
  String badgeContinentFlagsDesc(String continent) {
    return 'Get every flag of $continent right at least once';
  }

  @override
  String get badgeWorldFlags => 'World flags';

  @override
  String get badgeWorldFlagsDesc =>
      'Get every country\'s flag right at least once';

  @override
  String get badgeMap => 'Map explorer';

  @override
  String badgeMapDesc(int count) {
    return 'Get $count different countries right on the map';
  }

  @override
  String get badgeCapitals => 'Capital expert';

  @override
  String badgeCapitalsDesc(int count) {
    return 'Get $count different capitals right';
  }

  @override
  String get badgeNeighbors => 'Border guard';

  @override
  String badgeNeighborsDesc(int count) {
    return 'Name all neighbours of $count different countries';
  }

  @override
  String badgeStreak(int count) {
    return '$count-day streak';
  }

  @override
  String badgeStreakDesc(int count) {
    return 'Finish the daily questions $count days in a row';
  }

  @override
  String get modeFlagPick => 'Flag Picking';

  @override
  String get modeOddNeighbor => 'Not a Neighbour';

  @override
  String get questionType => 'Question type';

  @override
  String get variantFlag => 'Name the flag';

  @override
  String get variantFlagPick => 'Pick the flag';

  @override
  String get variantNeighbors => 'All neighbours';

  @override
  String get variantOddNeighbor => 'Odd one out';

  @override
  String get flagPickQuestion => 'Which is this country\'s flag?';

  @override
  String get oddNeighborQuestion => 'Which is not a neighbour of this country?';

  @override
  String flagOption(int number) {
    return 'Flag $number';
  }

  @override
  String flagPickWrong(String name) {
    return 'Wrong. You picked the flag of $name.';
  }

  @override
  String get oddNeighborNote =>
      'Only countries with at least three land neighbours are asked.';

  @override
  String get menuFootball => 'Football';

  @override
  String get menuFootballSubtitle => 'Which player is from this country?';

  @override
  String get footballQuestion =>
      'Who played for this country\'s national team?';

  @override
  String get footballNote =>
      'Only countries with player data are asked. Player data from Wikidata.';

  @override
  String get globeSemantics => 'World globe';

  @override
  String get globeSemanticsHint => 'Use the search button to find a country';

  @override
  String get menuTurkeyMap => 'Map of Türkiye';

  @override
  String get menuTurkeyMapSubtitle => 'Provinces, plate numbers and regions';

  @override
  String get turkeyRecenter => 'Center on Türkiye';

  @override
  String get turkeyExploreHint =>
      'Tap a province to see its name, plate number and region';

  @override
  String provinceDetails(int plate, String region) {
    return 'Plate $plate · $region Region';
  }

  @override
  String get regionMarmara => 'Marmara';

  @override
  String get regionAegean => 'Aegean';

  @override
  String get regionMediterranean => 'Mediterranean';

  @override
  String get regionCentralAnatolia => 'Central Anatolia';

  @override
  String get regionBlackSea => 'Black Sea';

  @override
  String get regionEasternAnatolia => 'Eastern Anatolia';

  @override
  String get regionSoutheasternAnatolia => 'Southeastern Anatolia';

  @override
  String get menuExam => 'Türkiye Geography Quiz';

  @override
  String get menuExamSubtitle => 'Provinces, climate, lakes';

  @override
  String get examIntro =>
      '10 questions on Türkiye\'s geography: name the place on the map, find it, or pick from the options.';

  @override
  String get examTopics => 'Topics';

  @override
  String get examSelectAll => 'Select all';

  @override
  String get examSelectNone => 'Clear';

  @override
  String get examPickTopic => 'Pick at least one topic';

  @override
  String get examFindHint => 'Tap a province on the map, then confirm';

  @override
  String get examPicked => 'Province picked. Confirm, or tap another one';

  @override
  String examAnswerWas(String answer) {
    return 'Answer: $answer';
  }

  @override
  String get examChangeTopics => 'Change topics';

  @override
  String get menuDailyCard => '10 questions, same for everyone';

  @override
  String menuDailyCardDone(int score, int total) {
    return 'You got $score/$total today';
  }

  @override
  String get menuDailyCardHint => 'Flags, maps and capitals mixed';

  @override
  String get menuDailyCardTomorrow => 'New questions tomorrow';

  @override
  String get menuTeamCard => 'Who is the Agent?';

  @override
  String get menuTeamCardHint => '3–12 players, one phone';

  @override
  String examTopicAccuracy(int percent) {
    return '$percent% right';
  }

  @override
  String get examTopicNew => 'Not asked yet';
}
