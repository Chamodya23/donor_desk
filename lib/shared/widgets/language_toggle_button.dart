import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
import '../../l10n/app_localizations.dart';
import '../constants/app_colors.dart';

class LanguageToggleButton extends StatelessWidget {
  final bool showLabel;
  final bool isCompact;

  const LanguageToggleButton({
    super.key,
    this.showLabel = true,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return isCompact
            ? _buildCompactToggle(context, languageProvider)
            : _buildFullToggle(context, languageProvider);
      },
    );
  }

  Widget _buildCompactToggle(BuildContext context, LanguageProvider languageProvider) {
    return IconButton(
      onPressed: () => _showLanguageDialog(context, languageProvider),
      icon: Icon(
        Icons.language,
        color: AppColors.primaryGreen,
      ),
      tooltip: AppLocalizations.of(context)!.changeLanguage,
    );
  }

  Widget _buildFullToggle(BuildContext context, LanguageProvider languageProvider) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryGreen.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showLanguageDialog(context, languageProvider),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.language,
                  size: 18,
                  color: AppColors.primaryGreen,
                ),
                if (showLabel) ...[
                  const SizedBox(width: 8),
                  Text(
                    languageProvider.currentLanguageName,
                    style: const TextStyle(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            AppLocalizations.of(context)!.selectLanguage,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption(
                context,
                languageProvider,
                'en',
                'English',
                'English',
                Icons.flag,
              ),
              const SizedBox(height: 12),
              _buildLanguageOption(
                context,
                languageProvider,
                'si',
                'සිංහල',
                'Sinhala',
                Icons.flag,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    LanguageProvider languageProvider,
    String languageCode,
    String displayName,
    String tooltip,
    IconData icon,
  ) {
    final isSelected = languageProvider.currentLanguageCode == languageCode;
    
    return Container(
      decoration: BoxDecoration(
        color: isSelected 
            ? AppColors.primaryGreen.withOpacity(0.1)
            : Colors.transparent,
        border: Border.all(
          color: isSelected 
              ? AppColors.primaryGreen
              : AppColors.primaryGreen.withOpacity(0.3),
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            languageProvider.changeLanguage(languageCode);
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected 
                      ? AppColors.primaryGreen
                      : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected 
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected 
                          ? AppColors.primaryGreen
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.primaryGreen,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LanguageToggleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const LanguageToggleAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      backgroundColor: AppColors.primaryGreen,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        const LanguageToggleButton(isCompact: true),
        if (actions != null) ...actions!,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
