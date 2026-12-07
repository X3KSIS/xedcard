import 'package:flutter/material.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/profile.dart';
import 'profile_avatar.dart';

/// A live preview of how the profile will look on a public card.
///
/// The buttons are for show only: they look like the real card but do
/// nothing when tapped.
class ProfilePreviewCard extends StatelessWidget {
  const ProfilePreviewCard({super.key, required this.profile});

  final Profile profile;

  static const double _bannerHeight = 96;
  static const double _avatarRadius = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final placeholderColor = scheme.onSurfaceVariant.withValues(alpha: 0.6);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: _bannerHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [scheme.primary, scheme.tertiary],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: -_avatarRadius,
                child: Center(
                  child: ProfileAvatar(
                    initials: profile.initials,
                    radius: _avatarRadius,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: _avatarRadius + 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              children: [
                Text(
                  profile.fullName.isEmpty
                      ? l10n.previewNamePlaceholder
                      : profile.fullName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: profile.fullName.isEmpty ? placeholderColor : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile.professionalTitle.isEmpty
                      ? l10n.previewTitlePlaceholder
                      : profile.professionalTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: profile.professionalTitle.isEmpty
                        ? placeholderColor
                        : scheme.primary,
                  ),
                ),
                if (profile.location.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          profile.location,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (profile.bio.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    profile.bio,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 20),
                _ContactActions(profile: profile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactActions extends StatelessWidget {
  const _ContactActions({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (!profile.hasContactDetails) {
      return Text(
        l10n.previewNoContacts,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final secondary = <Widget>[
      if (profile.phone.isNotEmpty)
        OutlinedButton.icon(
          onPressed: _previewOnly,
          icon: const Icon(Icons.call_outlined),
          label: Text(l10n.previewCall),
        ),
      if (profile.contactEmail.isNotEmpty)
        OutlinedButton.icon(
          onPressed: _previewOnly,
          icon: const Icon(Icons.mail_outline),
          label: Text(l10n.previewEmail),
        ),
    ];

    // IgnorePointer keeps the buttons looking enabled without reacting.
    return IgnorePointer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // WhatsApp is the most prominent action whenever it is available.
          if (profile.whatsappNumber.isNotEmpty)
            FilledButton.icon(
              onPressed: _previewOnly,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.chat_outlined),
              label: Text(l10n.previewWhatsapp),
            ),
          if (profile.whatsappNumber.isNotEmpty && secondary.isNotEmpty)
            const SizedBox(height: 8),
          if (secondary.isNotEmpty)
            Row(
              children: [
                for (var i = 0; i < secondary.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: secondary[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }

  static void _previewOnly() {}
}
