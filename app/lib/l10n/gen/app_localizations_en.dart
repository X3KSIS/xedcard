// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'XedCard';

  @override
  String get profileScreenTitle => 'Your profile';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaveNotConnected =>
      'Looks good! Saving will be connected in the next step.';

  @override
  String get profileFixErrors => 'Please fix the highlighted fields.';

  @override
  String get profilePhotoChange => 'Change photo';

  @override
  String get profilePhotoComingSoon => 'Photo upload is coming soon.';

  @override
  String get profileSectionAbout => 'About you';

  @override
  String get profileSectionContact => 'Contact details';

  @override
  String get profileSectionContactDescription =>
      'You choose which of these appear on each card.';

  @override
  String get profileFullNameLabel => 'Full name';

  @override
  String get profileFullNameHint => 'e.g. Chanda Mwila';

  @override
  String get profileTitleLabel => 'Professional title';

  @override
  String get profileTitleHint => 'e.g. Junior Accountant';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioHint =>
      'A short introduction: what you do and what you\'re looking for.';

  @override
  String get profileLocationLabel => 'Location';

  @override
  String get profileLocationHint => 'e.g. Lusaka, Zambia';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profilePhoneHelper =>
      'International format, e.g. +260 97 123 4567';

  @override
  String get profileWhatsappLabel => 'WhatsApp number';

  @override
  String get profileWhatsappSameAsPhone =>
      'My WhatsApp number is the same as my phone number';

  @override
  String get profileContactEmailLabel => 'Contact email';

  @override
  String get profileContactEmailHelper =>
      'Shown on your cards. It can differ from your login email.';

  @override
  String get errorRequired => 'This field is required.';

  @override
  String errorTooLong(int max) {
    return 'Must be $max characters or fewer.';
  }

  @override
  String get errorInvalidPhone =>
      'Enter a number in international format, e.g. +260971234567.';

  @override
  String get errorInvalidEmail => 'Enter a valid email address.';

  @override
  String get previewTitle => 'Card preview';

  @override
  String get previewNamePlaceholder => 'Your name';

  @override
  String get previewTitlePlaceholder => 'Your professional title';

  @override
  String get previewWhatsapp => 'Chat on WhatsApp';

  @override
  String get previewCall => 'Call';

  @override
  String get previewEmail => 'Email';

  @override
  String get previewNoContacts => 'Add contact details to show buttons here.';
}
