import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/app_colors.dart';
import 'app_localizations.dart';
import 'language_cubit.dart';

/// Opens a dialog to switch the app's overall language between English and Hindi.
Future<void> showLanguageDialog(BuildContext context) {
  final languageCubit = context.read<LanguageCubit>();
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => BlocProvider<LanguageCubit>.value(
      value: languageCubit,
      child: const LanguageSelectionDialog(),
    ),
  );
}

class LanguageSelectionDialog extends StatelessWidget {
  const LanguageSelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    return BlocBuilder<LanguageCubit, Locale>(
      builder: (context, currentLocale) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.indigo.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.translate,
                  color: AppColors.indigo,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.selectLanguage,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.chooseLanguage,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              _LanguageOptionTile(
                title: l10n.english,
                subtitle: 'English',
                languageCode: 'en',
                selected: currentLocale.languageCode == 'en',
                onTap: () {
                  context.read<LanguageCubit>().changeLanguage('en');
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 10),
              _LanguageOptionTile(
                title: l10n.hindi,
                subtitle: 'हिंदी',
                languageCode: 'hi',
                selected: currentLocale.languageCode == 'hi',
                onTap: () {
                  context.read<LanguageCubit>().changeLanguage('hi');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ],
        );
      },
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.title,
    required this.subtitle,
    required this.languageCode,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String languageCode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: selected
          ? AppColors.indigo.withValues(alpha: 0.1)
          : (isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.grey.shade100),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.indigo : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Text(
                languageCode == 'hi' ? 'अ' : 'A',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: selected
                      ? AppColors.indigo
                      : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: selected
                            ? AppColors.indigo
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.indigo,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
