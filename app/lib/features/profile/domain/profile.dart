import 'package:flutter/foundation.dart';

/// A user's profile, mirroring the `public.profiles` table.
///
/// Empty strings mean "not set"; the repository will map them to `null`
/// when it talks to the database.
@immutable
class Profile {
  const Profile({
    this.fullName = '',
    this.professionalTitle = '',
    this.bio = '',
    this.location = '',
    this.phone = '',
    this.whatsappNumber = '',
    this.contactEmail = '',
    this.avatarPath,
  });

  final String fullName;
  final String professionalTitle;
  final String bio;
  final String location;

  /// International format, e.g. `+260971234567`.
  final String phone;

  /// International format, e.g. `+260971234567`.
  final String whatsappNumber;

  /// The email shown on cards; may differ from the login email.
  final String contactEmail;

  /// Path inside the `avatars` storage bucket, not a full URL.
  final String? avatarPath;

  bool get hasContactDetails =>
      phone.isNotEmpty || whatsappNumber.isNotEmpty || contactEmail.isNotEmpty;

  /// Up to two initials for an avatar placeholder, e.g. "Chanda Mwila" -> "CM".
  ///
  /// Uses the first Unicode code point of each word so accented names never
  /// produce half a character.
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    return words
        .take(2)
        .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
        .join();
  }
}
