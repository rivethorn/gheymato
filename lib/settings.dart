import 'package:gheymato/widgets/dropdown.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/l10n/app_localizations.dart';

class AppSettings {
  ThemeMode themeMode;
  Locale locale;

  /// Index of the tab that should be shown when the app opens
  /// (0 = Currency, 1 = Gold, 2 = Crypto, 3 = Pinned).
  int defaultPageIndex;

  bool isLoading = true;

  AppSettings({
    required this.themeMode,
    required this.locale,
    this.defaultPageIndex = 0,
  });

  // Helper method to make state updates easy and clean
  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool? isLoading,
    int? defaultPageIndex,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      defaultPageIndex: defaultPageIndex ?? this.defaultPageIndex,
    )..isLoading = isLoading ?? this.isLoading;
  }
}

class SettingsNotifier extends ValueNotifier<AppSettings> {
  SettingsNotifier()
    : super(AppSettings(themeMode: .system, locale: Locale('fa')));

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString('theme_mode') ?? 'system';
    final savedLocale = prefs.getString('language_code') ?? 'fa';
    final savedDefaultPage = prefs.getInt('default_page') ?? 0;

    ThemeMode mode = ThemeMode.system;
    if (savedTheme == 'dark') mode = .dark;
    if (savedTheme == 'light') mode = .light;

    value = AppSettings(
      themeMode: mode,
      locale: Locale(savedLocale),
      defaultPageIndex: savedDefaultPage,
    );
  }

  @override
  set value(AppSettings newSettings) {
    super.value = newSettings;
    _saveToDisk(newSettings);
  }

  Future<void> _saveToDisk(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('theme_mode', settings.themeMode.name);
    await prefs.setString('language_code', settings.locale.languageCode);
    await prefs.setInt('default_page', settings.defaultPageIndex);
  }
}

final SettingsNotifier settingsNotifier = SettingsNotifier();

enum Languages { english, farsi }

class SettingsModal extends StatelessWidget {
  const SettingsModal({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
        title: Text(
          AppLocalizations.of(context)!.titleSettings,
          style: TextStyle(
            fontWeight: .w800,
            fontSize: 20,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ValueListenableBuilder<AppSettings>(
        valueListenable: settingsNotifier,
        builder: (context, currentSettings, _) {
          final isDark = currentSettings.themeMode.isDark;
          final isSystem = currentSettings.themeMode.isSystem;
          return Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              spacing: 10.0,
              children: [
                GestureDetector(
                  onTap: () {
                    toggleTheme(currentSettings);
                  },
                  child: ListTile(
                    leading: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                            return RotationTransition(
                              turns: animation,
                              child: child,
                            );
                          },
                      child: Icon(
                        isSystem
                            ? Icons.smartphone
                            : isDark
                            ? Icons.dark_mode
                            : Icons.light_mode,
                        key: ValueKey<ThemeMode>(currentSettings.themeMode),
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      AppLocalizations.of(context)!.titleAppear,
                      style: TextStyle(color: theme.colorScheme.onSurface),
                    ),
                    trailing: SizedBox(
                      width: 150,
                      child: CustomDropdownButton(
                        value: currentSettings.themeMode,
                        items: [
                          DropdownMenuItem(
                            value: ThemeMode.system,
                            child: Text(
                              AppLocalizations.of(context)!.appearSystem,
                            ),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.light,
                            child: Text(
                              AppLocalizations.of(context)!.appearLight,
                            ),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.dark,
                            child: Text(
                              AppLocalizations.of(context)!.appearDark,
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          settingsNotifier.value = currentSettings.copyWith(
                            themeMode: value,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.language,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(AppLocalizations.of(context)!.titleLang),
                  trailing: SizedBox(
                    width: 150,
                    child: CustomDropdownButton(
                      value: currentSettings.locale.languageCode,
                      items: [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'fa', child: Text('فارسی')),
                      ],
                      onChanged: (value) {
                        settingsNotifier.value = currentSettings.copyWith(
                          locale: Locale(value),
                        );
                      },
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.home_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(AppLocalizations.of(context)!.titleDefaultPage),
                  trailing: SizedBox(
                    width: 150,
                    child: CustomDropdownButton<int>(
                      value: currentSettings.defaultPageIndex,
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text(
                            AppLocalizations.of(context)!.titleCurrency,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 1,
                          child: Text(AppLocalizations.of(context)!.titleGold),
                        ),
                        DropdownMenuItem(
                          value: 2,
                          child: Text(
                            AppLocalizations.of(context)!.titleCrypto,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 3,
                          child: Text(
                            AppLocalizations.of(context)!.titlePinned,
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        settingsNotifier.value = currentSettings.copyWith(
                          defaultPageIndex: value,
                        );
                      },
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.widgets_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(
                    'مدیریت ویجت',
                    style: TextStyle(fontFamily: 'Ravi'),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text(
                          'ویجت ها',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        content: const Text(
                          'برای اضافه کردن ویجت به صفحه اصلی، کارت مورد نظر خود را چند لحظه نگه دارید.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('بستن'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(),
                GestureDetector(
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: AppLocalizations.of(context)!.appName,
                      applicationVersion: "1.3.8-beta",
                      applicationIcon: Image.asset(
                        "assets/iconew.png",
                        scale: 14,
                      ),
                    );
                  },
                  child: ListTile(
                    leading: Icon(
                      LucideIcons.info,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      AppLocalizations.of(context)!.titleAbout,
                      style: TextStyle(color: theme.colorScheme.onSurface),
                    ),
                    // subtitle: Text(
                    //   "نسخه: 1.0.5-بتا",
                    //   style: TextStyle(
                    //     color: theme.colorScheme.onSurface.withOpacity(0.7),
                    //   ),
                    // ),
                  ),
                ),
                const Spacer(),
                // Column(
                //   children: [
                //     Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Text(
                //           "ساخته شده با ❤️ توسط",
                //           style: TextStyle(
                //             color: theme.colorScheme.onSurface.withOpacity(0.7),
                //             fontFamily: "Ravi",
                //           ),
                //         ),
                //         AdaptiveTheme.of(context).mode == AdaptiveThemeMode.dark
                //             ? Image.asset(
                //                 "assets/veezo-fatype-3.png",
                //                 width: 100.rw,
                //               )
                //             : Image.asset(
                //                 "assets/veezo-fatype-2.png",
                //                 width: 100.rw,
                //               ),
                //       ],
                //     ),
                //     Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Text(
                //           "RaadFar ",
                //           style: GoogleFonts.newsreader(
                //             fontSize: 14.rt,
                //             fontWeight: FontWeight.w800,
                //             color: CupertinoColors.systemGrey,
                //           ),
                //         ),
                //         Text(
                //           "Special thanks to",
                //           style: GoogleFonts.newsreader(
                //             fontSize: 13.rt,
                //             fontWeight: FontWeight.w500,
                //             color: CupertinoColors.systemGrey,
                //           ),
                //         ),
                //       ],
                //     ),
                //     15.verticalSpace,
                //   ],
                // ),
              ],
            ),
          );
        },
      ),
    );
  }
}

void toggleTheme(AppSettings current) {
  final isDark = current.themeMode == ThemeMode.dark;
  settingsNotifier.value = current.copyWith(themeMode: isDark ? .light : .dark);
}

// void toggleLang() {
//   final isFa = langNotifier.value == Locale('fa');
//   langNotifier.value
// }
