import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'XedCard'**
  String get appTitle;

  /// No description provided for @profileScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileScreenTitle;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @profileSaveNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Looks good! Saving will be connected in the next step.'**
  String get profileSaveNotConnected;

  /// No description provided for @profileFixErrors.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get profileFixErrors;

  /// No description provided for @profilePhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profilePhotoChange;

  /// No description provided for @profilePhotoComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Photo upload is coming soon.'**
  String get profilePhotoComingSoon;

  /// No description provided for @profileSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get profileSectionAbout;

  /// No description provided for @profileSectionContact.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get profileSectionContact;

  /// No description provided for @profileSectionContactDescription.
  ///
  /// In en, this message translates to:
  /// **'You choose which of these appear on each card.'**
  String get profileSectionContactDescription;

  /// No description provided for @profileFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileFullNameLabel;

  /// No description provided for @profileFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Chanda Mwila'**
  String get profileFullNameHint;

  /// No description provided for @profileTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Professional title'**
  String get profileTitleLabel;

  /// No description provided for @profileTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Junior Accountant'**
  String get profileTitleHint;

  /// No description provided for @profileBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get profileBioLabel;

  /// No description provided for @profileBioHint.
  ///
  /// In en, this message translates to:
  /// **'A short introduction: what you do and what you\'re looking for.'**
  String get profileBioHint;

  /// No description provided for @profileLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get profileLocationLabel;

  /// No description provided for @profileLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lusaka, Zambia'**
  String get profileLocationHint;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhoneLabel;

  /// No description provided for @profilePhoneHelper.
  ///
  /// In en, this message translates to:
  /// **'International format, e.g. +260 97 123 4567'**
  String get profilePhoneHelper;

  /// No description provided for @profileWhatsappLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get profileWhatsappLabel;

  /// No description provided for @profileWhatsappSameAsPhone.
  ///
  /// In en, this message translates to:
  /// **'My WhatsApp number is the same as my phone number'**
  String get profileWhatsappSameAsPhone;

  /// No description provided for @profileContactEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact email'**
  String get profileContactEmailLabel;

  /// No description provided for @profileContactEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown on your cards. It can differ from your login email.'**
  String get profileContactEmailHelper;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get errorRequired;

  /// No description provided for @errorTooLong.
  ///
  /// In en, this message translates to:
  /// **'Must be {max} characters or fewer.'**
  String errorTooLong(int max);

  /// No description provided for @errorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a number in international format, e.g. +260971234567.'**
  String get errorInvalidPhone;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Card preview'**
  String get previewTitle;

  /// No description provided for @previewNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get previewNamePlaceholder;

  /// No description provided for @previewTitlePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your professional title'**
  String get previewTitlePlaceholder;

  /// No description provided for @previewWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Chat on WhatsApp'**
  String get previewWhatsapp;

  /// No description provided for @previewCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get previewCall;

  /// No description provided for @previewEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get previewEmail;

  /// No description provided for @previewNoContacts.
  ///
  /// In en, this message translates to:
  /// **'Add contact details to show buttons here.'**
  String get previewNoContacts;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
