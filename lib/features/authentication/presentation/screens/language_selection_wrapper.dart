import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import 'language_selection_screen.dart';
import 'splash_screen_01.dart';

class LanguageSelectionWrapper extends StatefulWidget {
  const LanguageSelectionWrapper({super.key});

  @override
  State<LanguageSelectionWrapper> createState() =>
      _LanguageSelectionWrapperState();
}

class _LanguageSelectionWrapperState extends State<LanguageSelectionWrapper> {
  bool _isLoading = true;
  bool _hasSelectedLanguage = false;

  @override
  void initState() {
    super.initState();
    _checkLanguageSelection();
  }

  Future<void> _checkLanguageSelection() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );

    // Wait for the language provider to load the saved language
    await Future.delayed(const Duration(milliseconds: 100));

    // Check if user has previously selected a language
    final currentLanguage = languageProvider.currentLanguageCode;
    final hasSelectedLanguage = currentLanguage.isNotEmpty;

    if (mounted) {
      setState(() {
        _hasSelectedLanguage = hasSelectedLanguage;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasSelectedLanguage) {
      return const SplashScreen01();
    } else {
      return const LanguageSelectionScreen();
    }
  }
}
