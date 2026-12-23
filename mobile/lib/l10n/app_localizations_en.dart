// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Drag';

  @override
  String get tabHome => 'Home';

  @override
  String get tabEntries => 'Entries';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabSettings => 'Settings';

  @override
  String get statTodayLabel => 'TODAY';

  @override
  String get statSpentTodayLabel => 'SPENT TODAY';

  @override
  String get healthWarning => 'Smoking is injurious to health.';

  @override
  String get ctaJustSmoked => 'I just smoked';

  @override
  String get logEarlier => 'Log earlier ›';

  @override
  String quickLogPriceLabel(String price) {
    return '$price per cigarette';
  }

  @override
  String get quickLogPriceDialogTitle => 'Price per cigarette';

  @override
  String get quickLogTriggerDialogTitle => 'Trigger for this log';

  @override
  String get quickLogTitle => 'Log a cigarette';

  @override
  String get quickLogTimeLabel => 'Time';

  @override
  String get quickLogEarlierToday => 'Earlier today';

  @override
  String get quickLogYesterday => 'Yesterday';

  @override
  String get quickLogPickDateTime => 'Pick date & time';

  @override
  String get quickLogTriggerLabel => 'Trigger';

  @override
  String get quickLogNoteLabel => 'Note';

  @override
  String get quickLogNoteHint => 'Add a note (optional)';

  @override
  String get quickLogCustomTagHint => 'Name your tag';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionUndo => 'Undo';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get snackLogged => 'Logged.';

  @override
  String get triggerStress => 'Stress';

  @override
  String get triggerBoredom => 'Boredom';

  @override
  String get triggerSocial => 'Social';

  @override
  String get triggerAfterMeal => 'After meal';

  @override
  String get triggerCoffee => 'Coffee';

  @override
  String get triggerAlcohol => 'Alcohol';

  @override
  String get triggerCustom => 'Custom';

  @override
  String get triggerNone => 'None';

  @override
  String get entriesEmpty => 'Nothing logged yet.';

  @override
  String get editEntryTitle => 'Edit entry';

  @override
  String get relativeToday => 'Today';

  @override
  String get relativeYesterday => 'Yesterday';

  @override
  String get rangeWeek => 'Week';

  @override
  String get rangeMonth => 'Month';

  @override
  String get rangeAllTime => 'All-time';

  @override
  String get statsCigarettesPerDay => 'CIGARETTES PER DAY';

  @override
  String get statsRangeTotal => 'RANGE TOTAL';

  @override
  String get statsRangeSpend => 'RANGE SPEND';

  @override
  String get statsByTrigger => 'BY TRIGGER';

  @override
  String get statsWeeklyRecap => 'WEEKLY RECAP';

  @override
  String get statsEmpty => 'No data for this range yet.';

  @override
  String statsRecapLogged(int count) {
    return '$count logged';
  }

  @override
  String get settingsSectionTracking => 'The maths';

  @override
  String get settingsSectionMascot => 'Your company';

  @override
  String get settingsSectionData => 'Your data';

  @override
  String get settingsPricePerCigarette => 'Per cigarette';

  @override
  String get settingsPricePerPack => 'Per pack';

  @override
  String get settingsPackPrice => 'Pack price';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsCigarettesPerPack => 'Cigarettes per pack';

  @override
  String get settingsCostSnapshotNote => 'Past entries keep their original cost. Changes apply to new logs only.';

  @override
  String get settingsRoastIntensity => 'Roast intensity';

  @override
  String get settingsExportCsv => 'Export data as CSV';

  @override
  String get settingsDeleteData => 'Delete all data';

  @override
  String get settingsNeutralTitle => 'Why this app is neutral';

  @override
  String get settingsNeutralBody => 'This app just tracks. It won\'t tell you to smoke more or less, praise you, or lecture you. It only reflects your own numbers and patterns back to you.';

  @override
  String get personalityNonchalant => 'Ash';

  @override
  String get personalityCaring => 'Ember';

  @override
  String get personalityExcited => 'Blaze';

  @override
  String get personalityIrritable => 'Cinder';

  @override
  String get personalityGentleman => 'Winston';

  @override
  String get bioNonchalant => 'Barely awake. Says the minimum.';

  @override
  String get bioCaring => 'Warm, a bit shy. Has a flower to water.';

  @override
  String get bioExcited => 'All energy. Forgets what it was for.';

  @override
  String get bioIrritable => 'Short fuse. Has a history with a can.';

  @override
  String get bioGentleman => 'Impeccable manners. Greets lamp posts.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String onboardingStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingWelcomeTitle => 'You smoke. Drag counts.';

  @override
  String get onboardingWelcomeBody => 'Drag is a smoke tracker. It remembers how many, when and what it cost, so you don\'t have to.';

  @override
  String get onboardingWelcomeLine => 'Good evening. I shall be brief.';

  @override
  String get onboardingFeaturesTitle => 'It\'s mostly one button';

  @override
  String get onboardingFeatureLog => 'Tap “I just smoked”. That\'s the job.';

  @override
  String get onboardingFeatureLate => 'Forgot one? Log it later. No questions asked.';

  @override
  String get onboardingFeatureTrigger => 'Tag the trigger: coffee, stress, that one friend.';

  @override
  String get onboardingFeatureStats => 'Stats does the maths. Set your price in Settings to keep it honest.';

  @override
  String get onboardingFeaturesLine => 'I\'ll explain! It\'s easy. It\'s, um.';

  @override
  String get onboardingNeutralTitle => 'No judgement. None.';

  @override
  String get onboardingNeutralBody => 'Drag only tracks. It won\'t tell you to smoke more, smoke less or quit. It won\'t clap, either. The number is just a number.';

  @override
  String get onboardingNeutralLine => 'Not my business. Never was.';

  @override
  String get onboardingPersonaTitle => 'Pick your company';

  @override
  String get onboardingPersonaBody => 'Five stick figures live in here. Your pick gets the Home screen and says something about every log. They tease you, never the habit. Swap any time in Settings.';

  @override
  String onboardingPersonaCta(String name) {
    return 'Go with $name';
  }

  @override
  String get roastMild => 'Mild';

  @override
  String get roastMedium => 'Medium';

  @override
  String get roastSavage => 'Savage';
}
