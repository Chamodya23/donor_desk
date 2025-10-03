import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../shared/widgets/theme_toggle_button.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import 'language_selection_screen.dart';
import '../../../profile/presentation/screens/terms_and_conditions_screen.dart';
import '../../../../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.settings), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Section
          _SettingsSection(
            title: localizations.appearance,
            children: [
              Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return ListTile(
                    leading: const Icon(Icons.palette),
                    title: Text(localizations.theme),
                    subtitle: Text(themeProvider.themeModeName),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => const ThemeSelectionDialog(),
                      );
                    },
                  );
                },
              ),
              const Divider(),
              Consumer<LanguageProvider>(
                builder: (context, languageProvider, child) {
                  return ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(localizations.language),
                    subtitle: Text(languageProvider.currentLanguageName),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => const LanguageSelectionScreen(),
                      );
                    },
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Quick Actions Section
          _SettingsSection(
            title: localizations.quickActions,
            children: [
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: Text(localizations.toggleTheme),
                subtitle: Text(localizations.toggleThemeDescription),
                trailing: const ThemeToggleButton(isCompact: true),
                onTap: () {
                  Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).toggleTheme();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(localizations.toggleLanguage),
                subtitle: Text(localizations.toggleLanguageDescription),
                trailing: const LanguageToggleButton(isCompact: true),
                onTap: () {
                  Provider.of<LanguageProvider>(
                    context,
                    listen: false,
                  ).toggleLanguage();
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // About Section
          _SettingsSection(
            title: localizations.about,
            children: [
              ListTile(
                leading: const Icon(Icons.info),
                title: Text(localizations.appVersion),
                subtitle: const Text('1.0.0'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description),
                title: Text(localizations.aboutApp),
                subtitle: Text(localizations.aboutAppDescription),
                onTap: () {
                  // TODO: Navigate to about page
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(localizations.termsAndConditions),
                subtitle: Text(localizations.termsAndConditionsDescription),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const TermsAndConditionsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Card(child: Column(children: children)),
      ],
    );
  }
}
