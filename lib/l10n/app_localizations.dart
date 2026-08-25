import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa')
  ];

  /// No description provided for @addedToPinned.
  ///
  /// In en, this message translates to:
  /// **'Added to pinned'**
  String get addedToPinned;

  /// No description provided for @alreadyPinned.
  ///
  /// In en, this message translates to:
  /// **'Already pinned'**
  String get alreadyPinned;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Gheymato'**
  String get appName;

  /// No description provided for @appearDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearDark;

  /// No description provided for @appearLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearLight;

  /// No description provided for @appearSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearSystem;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @emptyPinned.
  ///
  /// In en, this message translates to:
  /// **'Nothing pinned yet'**
  String get emptyPinned;

  /// No description provided for @motto.
  ///
  /// In en, this message translates to:
  /// **'check kardi?'**
  String get motto;

  /// No description provided for @noInternetMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get noInternetMessage;

  /// No description provided for @noInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetTitle;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingLiveDescription.
  ///
  /// In en, this message translates to:
  /// **'Gold, currency and crypto - check the latest rates in seconds.'**
  String get onboardingLiveDescription;

  /// No description provided for @onboardingLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live prices, always up to date'**
  String get onboardingLiveTitle;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Long-press any item to add it to Pinned and keep it one tap away.'**
  String get onboardingPinDescription;

  /// No description provided for @onboardingPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin what matters'**
  String get onboardingPinTitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingWidgetDescription.
  ///
  /// In en, this message translates to:
  /// **'Add the Gheymato widget to your home screen and see your pinned rates at a glance.'**
  String get onboardingWidgetDescription;

  /// No description provided for @onboardingWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Live prices on your home screen'**
  String get onboardingWidgetTitle;

  /// No description provided for @refreshFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something has gone wrong and we weren\'t able to refresh the data.'**
  String get refreshFailedMessage;

  /// No description provided for @refreshFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Refresh failed'**
  String get refreshFailedTitle;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removePinMessage.
  ///
  /// In en, this message translates to:
  /// **'This item will be removed from your pinned list.'**
  String get removePinMessage;

  /// No description provided for @removePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from pinned?'**
  String get removePinTitle;

  /// No description provided for @removedFromPinned.
  ///
  /// In en, this message translates to:
  /// **'Removed from pinned'**
  String get removedFromPinned;

  /// No description provided for @titleAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get titleAbout;

  /// No description provided for @titleAppear.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get titleAppear;

  /// No description provided for @titleCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get titleCrypto;

  /// No description provided for @titleCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get titleCurrency;

  /// No description provided for @titleDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get titleDarkMode;

  /// No description provided for @titleDefaultPage.
  ///
  /// In en, this message translates to:
  /// **'Default page'**
  String get titleDefaultPage;

  /// No description provided for @titleGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get titleGold;

  /// No description provided for @titleLang.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get titleLang;

  /// No description provided for @titleLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update'**
  String get titleLastUpdate;

  /// No description provided for @titleLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get titleLightMode;

  /// No description provided for @titlePinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get titlePinned;

  /// No description provided for @titleSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get titleSettings;

  /// No description provided for @titleVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get titleVersion;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fa': return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
