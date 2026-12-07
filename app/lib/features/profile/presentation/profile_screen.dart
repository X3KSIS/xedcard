import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../domain/profile.dart';
import '../domain/profile_validation.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/profile_preview_card.dart';

/// Profile editor with a live card preview.
///
/// UI only for now: the form holds its own state and is not yet connected
/// to a repository. On wide screens the preview sits beside the form; on
/// phones it sits above it.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const double _wideLayoutBreakpoint = 900;
  static const double _formMaxWidth = 640;
  static const double _previewWidth = 380;

  final _formKey = GlobalKey<FormState>();

  final _fullName = TextEditingController();
  final _title = TextEditingController();
  final _bio = TextEditingController();
  final _location = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();

  bool _whatsappSameAsPhone = true;

  List<TextEditingController> get _controllers =>
      [_fullName, _title, _bio, _location, _phone, _whatsapp, _email];

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers) {
      controller.addListener(_onFieldChanged);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Rebuilds so the preview follows every keystroke.
  void _onFieldChanged() => setState(() {});

  /// The profile as currently typed, used for the live preview.
  Profile get _draft {
    final phone = ProfileValidation.normalisePhone(_phone.text);
    return Profile(
      fullName: _fullName.text.trim(),
      professionalTitle: _title.text.trim(),
      bio: _bio.text.trim(),
      location: _location.text.trim(),
      phone: phone,
      whatsappNumber: _whatsappSameAsPhone
          ? phone
          : ProfileValidation.normalisePhone(_whatsapp.text),
      contactEmail: _email.text.trim(),
    );
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final isValid = _formKey.currentState!.validate();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isValid ? l10n.profileSaveNotConnected : l10n.profileFixErrors,
          ),
        ),
      );
  }

  void _changePhoto() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.profilePhotoComingSoon)));
  }

  /// Turns a validation result into a message for the form field.
  String? _message(ProfileFieldError? error, {int? maxLength}) {
    final l10n = AppLocalizations.of(context);
    return switch (error) {
      null => null,
      ProfileFieldError.required => l10n.errorRequired,
      ProfileFieldError.tooLong => l10n.errorTooLong(maxLength ?? 0),
      ProfileFieldError.invalidPhone => l10n.errorInvalidPhone,
      ProfileFieldError.invalidEmail => l10n.errorInvalidEmail,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileScreenTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(l10n.profileSave),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final form = _buildForm(context);
          final preview = _buildPreview(context);

          if (constraints.maxWidth >= _wideLayoutBreakpoint) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: _formMaxWidth),
                        child: form,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: _previewWidth + 48,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(0, 24, 48, 24),
                    child: preview,
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _formMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [preview, const SizedBox(height: 24), form],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.previewTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ProfilePreviewCard(profile: _draft),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ProfileAvatar(
              initials: _draft.initials,
              onEdit: _changePhoto,
              editTooltip: l10n.profilePhotoChange,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _changePhoto,
              child: Text(l10n.profilePhotoChange),
            ),
          ),
          const SizedBox(height: 16),
          _FormSection(
            title: l10n.profileSectionAbout,
            children: [
              TextFormField(
                controller: _fullName,
                decoration: InputDecoration(
                  labelText: l10n.profileFullNameLabel,
                  hintText: l10n.profileFullNameHint,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    ProfileValidation.maxNameLength,
                  ),
                ],
                validator: (value) => _message(
                  ProfileValidation.fullName(value ?? ''),
                  maxLength: ProfileValidation.maxNameLength,
                ),
              ),
              TextFormField(
                controller: _title,
                decoration: InputDecoration(
                  labelText: l10n.profileTitleLabel,
                  hintText: l10n.profileTitleHint,
                  prefixIcon: const Icon(Icons.work_outline),
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.jobTitle],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    ProfileValidation.maxTitleLength,
                  ),
                ],
                validator: (value) => _message(
                  ProfileValidation.optionalText(
                    value ?? '',
                    ProfileValidation.maxTitleLength,
                  ),
                  maxLength: ProfileValidation.maxTitleLength,
                ),
              ),
              TextFormField(
                controller: _location,
                decoration: InputDecoration(
                  labelText: l10n.profileLocationLabel,
                  hintText: l10n.profileLocationHint,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.addressCity],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    ProfileValidation.maxLocationLength,
                  ),
                ],
                validator: (value) => _message(
                  ProfileValidation.optionalText(
                    value ?? '',
                    ProfileValidation.maxLocationLength,
                  ),
                  maxLength: ProfileValidation.maxLocationLength,
                ),
              ),
              TextFormField(
                controller: _bio,
                decoration: InputDecoration(
                  labelText: l10n.profileBioLabel,
                  hintText: l10n.profileBioHint,
                  alignLabelWithHint: true,
                ),
                minLines: 3,
                maxLines: 6,
                maxLength: ProfileValidation.maxBioLength,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                validator: (value) => _message(
                  ProfileValidation.optionalText(
                    value ?? '',
                    ProfileValidation.maxBioLength,
                  ),
                  maxLength: ProfileValidation.maxBioLength,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _FormSection(
            title: l10n.profileSectionContact,
            description: l10n.profileSectionContactDescription,
            children: [
              TextFormField(
                controller: _phone,
                decoration: InputDecoration(
                  labelText: l10n.profilePhoneLabel,
                  helperText: l10n.profilePhoneHelper,
                  prefixIcon: const Icon(Icons.call_outlined),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: (value) =>
                    _message(ProfileValidation.phone(value ?? '')),
              ),
              CheckboxListTile(
                value: _whatsappSameAsPhone,
                onChanged: (value) =>
                    setState(() => _whatsappSameAsPhone = value ?? true),
                title: Text(l10n.profileWhatsappSameAsPhone),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              if (!_whatsappSameAsPhone)
                TextFormField(
                  controller: _whatsapp,
                  decoration: InputDecoration(
                    labelText: l10n.profileWhatsappLabel,
                    helperText: l10n.profilePhoneHelper,
                    prefixIcon: const Icon(Icons.chat_outlined),
                  ),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      _message(ProfileValidation.phone(value ?? '')),
                ),
              TextFormField(
                controller: _email,
                decoration: InputDecoration(
                  labelText: l10n.profileContactEmailLabel,
                  helperText: l10n.profileContactEmailHelper,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                validator: (value) => _message(
                  ProfileValidation.email(value ?? ''),
                  maxLength: ProfileValidation.maxEmailLength,
                ),
                onFieldSubmitted: (_) => _save(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A titled card grouping related form fields.
class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.children,
    this.description,
  });

  final String title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            if (description != null) ...[
              const SizedBox(height: 4),
              Text(
                description!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 20),
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
