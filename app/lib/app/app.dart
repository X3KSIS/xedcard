import 'package:flutter/material.dart';

import '../features/profile/presentation/profile_screen.dart';
import '../l10n/gen/app_localizations.dart';
import 'theme.dart';

/// Root widget: theme, localisation and the first screen.
///
/// Routing (go_router) and auth are added in the next steps; for now the
/// app opens straight onto the profile editor.
class XedCardApp extends StatelessWidget {
  const XedCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ProfileScreen(),
    );
  }
}
