import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/notification_service.dart';
import '../../core/repository/local_repository.dart';
import '../../core/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/legal/legal_documents.dart';
import 'account_validators.dart';
import 'screen_change_password.dart';
import 'screen_delete_account.dart';
import 'screen_edit_profile.dart';
import 'screen_legal_document.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  bool _soundEffects = true;
  bool _isDailyReminderOn = false;
  String? _appVersion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initAppVersion();
    _loadUserDataAndSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncNotificationPermissionAndReminderState();
    }
  }

  Future<void> _syncNotificationPermissionAndReminderState() async {
    final bool hasPermission =
        await NotificationService().checkPermissionStatus();
    final prefs = await SharedPreferences.getInstance();
    final bool savedReminder = prefs.getBool('is_daily_reminder_on') ?? false;
    final bool effectiveReminder = hasPermission && savedReminder;
    if (!hasPermission && savedReminder) {
      await prefs.setBool('is_daily_reminder_on', false);
    }
    if (hasPermission) {
      await NotificationService().rescheduleRandomStudyReminders(
        globalLanguage.value,
      );
    }
    if (!mounted) return;
    if (_isDailyReminderOn != effectiveReminder) {
      setState(() {
        _isDailyReminderOn = effectiveReminder;
      });
    }
  }

  Future<void> _initAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = 'v${info.version}';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _appVersion = '-';
        });
      }
    }
  }

  Future<void> _loadUserDataAndSettings() async {
    final user = _supabase?.auth.currentUser;
    final prefs = await SharedPreferences.getInstance();
    final meta = user?.userMetadata ?? await LocalRepository.getUserProgress();
    final bool hasPermission =
        await NotificationService().checkPermissionStatus();

    final String resolvedName =
        (meta['display_name'] as String?)?.trim().isNotEmpty == true
            ? (meta['display_name'] as String).trim()
            : (prefs.getString('display_name') ??
                    prefs.getString('cache_display_name') ??
                    user?.email?.split('@')[0] ??
                    globalDisplayName.value)
                .trim();

    final String resolvedBio = meta.containsKey('bio') && meta['bio'] is String
        ? (meta['bio'] as String)
        : (prefs.getString('bio') ??
            prefs.getString('cache_bio') ??
            globalUserBio.value);

    if (resolvedName.isNotEmpty) {
      globalDisplayName.value = resolvedName;
    }
    globalUserBio.value = resolvedBio;

    final bool savedReminder = prefs.getBool('is_daily_reminder_on') ?? false;
    final bool effectiveReminder = hasPermission && savedReminder;
    if (!hasPermission && savedReminder) {
      await prefs.setBool('is_daily_reminder_on', false);
    }

    if (!mounted) return;
    setState(() {
      _soundEffects =
          meta['setting_sound'] ?? prefs.getBool('setting_sound') ?? true;
      _isDailyReminderOn = effectiveReminder;
    });
  }

  Future<void> _updatePreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
    if (value is String) await prefs.setString(key, value);

    await LocalRepository.queueAction(key, value);
  }

  void _openEditProfileScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EditProfileScreen(),
      ),
    );
  }

  void _openChangePasswordScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ChangePasswordScreen(),
      ),
    );
  }

  void _openDeleteAccountScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DeleteAccountScreen(),
      ),
    );
  }

  void _openLegalDocument(LegalDocumentType type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LegalDocumentScreen(documentType: type),
      ),
    );
  }

  PasswordChangeAvailability _resolvePasswordAvailability() {
    final user = _supabase?.auth.currentUser;
    final dynamic rawProviders = user?.appMetadata['providers'];
    final List<String>? appProviders = rawProviders is List
        ? rawProviders.map((e) => e.toString()).toList()
        : null;
    final List<String>? identityProviders =
        user?.identities?.map((i) => i.provider).toList();

    return AccountValidators.resolvePasswordAvailability(
      isDevSession: GameManager.isDevSession,
      hasUser: user != null,
      appMetadataProvider: user?.appMetadata['provider']?.toString(),
      appMetadataProviders: appProviders,
      identityProviders: identityProviders,
    );
  }

  String? _resolveChangePasswordDisabledSubtitle(
    PasswordChangeAvailability availability,
  ) {
    switch (availability) {
      case PasswordChangeAvailability.available:
        return null;
      case PasswordChangeAvailability.externalProviderGoogle:
        return AppLocalizations.settingsChangePasswordGoogleNote();
      case PasswordChangeAvailability.externalProviderOther:
      case PasswordChangeAvailability.signedOut:
        return AppLocalizations.settingsChangePasswordExternalNote();
      case PasswordChangeAvailability.devSession:
        return AppLocalizations.settingsChangePasswordDevNote();
    }
  }

  void _showTimePicker() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: globalReminderTime.value,
      builder: (context, child) {
        final isDark = globalDarkMode.value;
        final primaryColor =
            isDark ? AppColors.primaryDark : AppColors.primaryLight;
        final surfaceColor =
            isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
        final textColor =
            isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: primaryColor,
                    onPrimary: AppColors.onPrimaryDark,
                    surface: surfaceColor,
                    onSurface: textColor,
                  )
                : ColorScheme.light(
                    primary: primaryColor,
                    onPrimary: AppColors.onPrimaryLight,
                    surface: surfaceColor,
                    onSurface: textColor,
                  ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: primaryColor),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      globalReminderTime.value = picked;
      await _updatePreference('reminder_hour', picked.hour);
      await _updatePreference('reminder_minute', picked.minute);
      await NotificationService().scheduleDailyStudyReminder(
        globalLanguage.value,
      );
    }
  }

  void _showLanguageDialog() {
    final isDark = globalDarkMode.value;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          ),
          title: Text(
            AppLocalizations.settingsSelectLanguageTitle(),
            style: AppTextStyles.headlineMedium.copyWith(
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  "English",
                  style: AppTextStyles.titleMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: globalLanguage.value == 'en'
                    ? Icon(Icons.check_circle_rounded, color: primaryColor)
                    : null,
                onTap: () async {
                  await SettingsController.instance.setLanguage('en');
                  NotificationService().scheduleDailyStudyReminder('en');
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text(
                  "Bahasa Indonesia",
                  style: AppTextStyles.titleMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: globalLanguage.value == 'id'
                    ? Icon(Icons.check_circle_rounded, color: primaryColor)
                    : null,
                onTap: () async {
                  await SettingsController.instance.setLanguage('id');
                  NotificationService().scheduleDailyStudyReminder('id');
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subTextColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color borderColor =
                isDark ? AppColors.borderDark : AppColors.borderLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;

            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: bgColor,
                elevation: 0,
                centerTitle: true,
                leading: Semantics(
                  button: true,
                  label: AppLocalizations.settingsBackSemantics(),
                  child: IconButton(
                    icon: Icon(Icons.arrow_back_ios_rounded, color: textColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                title: Text(
                  AppLocalizations.settingsTitle(),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              body: SafeArea(
                bottom: true,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      // Header Profil (live-synced with globalDisplayName / Bio / Avatar)
                      ListenableBuilder(
                        listenable: Listenable.merge([
                          globalAvatarId,
                          globalDisplayName,
                          globalUserBio,
                        ]),
                        builder: (context, _) {
                          final String userName = globalDisplayName.value;
                          final String userBio = globalUserBio.value;
                          return Row(
                            children: [
                              UserAvatar(
                                avatarId: globalAvatarId.value,
                                displayName: userName,
                                size: 82,
                                isDark: isDark,
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      userName,
                                      style: AppTextStyles.titleLarge.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: textColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (userBio.trim().isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        userBio,
                                        style:
                                            AppTextStyles.bodyMedium.copyWith(
                                          color: subTextColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      Text(
                        AppLocalizations.settingsSectionPreferences(),
                        style: AppTextStyles.labelLarge.copyWith(
                          color: subTextColor,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _buildSettingsContainer(
                        children: [
                          _buildLanguageTile(
                            title: AppLocalizations.settingsLanguageTitle(),
                            textColor: textColor,
                            subTextColor: subTextColor,
                            primaryColor: primaryColor,
                          ),
                          Divider(height: 1, color: borderColor),
                          _buildSwitchTile(
                            title: AppLocalizations.settingsSoundEffectsTitle(),
                            icon: Icons.volume_up_rounded,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            primaryColor: primaryColor,
                            value: _soundEffects,
                            onChanged: (val) {
                              setState(() => _soundEffects = val);
                              _updatePreference('setting_sound', val);
                            },
                          ),
                          Divider(height: 1, color: borderColor),
                          _buildSwitchTile(
                            title: AppLocalizations.settingsDarkModeTitle(),
                            icon: Icons.dark_mode_rounded,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            primaryColor: primaryColor,
                            value: isDark,
                            onChanged: (val) async {
                              await SettingsController.instance.setTheme(val);
                            },
                          ),
                          Divider(height: 1, color: borderColor),
                          ValueListenableBuilder<bool>(
                            valueListenable: globalShowRomaji,
                            builder: (context, showRomaji, _) {
                              return _buildSwitchTile(
                                title: AppLocalizations.settingsShowRomajiTitle(),
                                subtitle: AppLocalizations
                                    .settingsShowRomajiSubtitle(),
                                semanticsLabel: AppLocalizations
                                    .settingsShowRomajiSemantics(showRomaji),
                                icon: Icons.translate_rounded,
                                textColor: textColor,
                                subTextColor: subTextColor,
                                primaryColor: primaryColor,
                                value: showRomaji,
                                onChanged: (val) async {
                                  await SettingsController.instance
                                      .setShowRomaji(val);
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      Text(
                        AppLocalizations.settingsSectionNotifications(),
                        style: AppTextStyles.labelLarge.copyWith(
                          color: subTextColor,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ValueListenableBuilder<bool>(
                        valueListenable:
                            NotificationService().isPermissionGranted,
                        builder: (context, isPermissionGranted, _) {
                          final bool effectiveReminderOn =
                              isPermissionGranted && _isDailyReminderOn;
                          return _buildSettingsContainer(
                            children: [
                              _buildSwitchTile(
                                title: AppLocalizations
                                    .settingsDailyReminderTitle(),
                                semanticsLabel: AppLocalizations
                                    .settingsDailyReminderSemantics(
                                  effectiveReminderOn,
                                ),
                                icon: Icons.notifications_active_rounded,
                                textColor: textColor,
                                subTextColor: subTextColor,
                                primaryColor: primaryColor,
                                value: effectiveReminderOn,
                                enabled: isPermissionGranted,
                                onChanged: isPermissionGranted
                                    ? (val) async {
                                        if (val) {
                                          final bool granted =
                                              await NotificationService()
                                                  .requestPermissions();
                                          if (!granted) {
                                            if (mounted) {
                                              setState(
                                                () =>
                                                    _isDailyReminderOn = false,
                                              );
                                            }
                                            if (context.mounted) {
                                              AppSnackbar.showWarning(
                                                context,
                                                AppLocalizations
                                                    .notificationPermissionDeniedGuide(),
                                              );
                                            }
                                            await _updatePreference(
                                              'is_daily_reminder_on',
                                              false,
                                            );
                                            await NotificationService()
                                                .cancelDailyStudyReminderOnly();
                                            return;
                                          }
                                          if (mounted) {
                                            setState(
                                              () => _isDailyReminderOn = true,
                                            );
                                          }
                                          await _updatePreference(
                                            'is_daily_reminder_on',
                                            true,
                                          );
                                          await NotificationService()
                                              .scheduleDailyStudyReminder(
                                            globalLanguage.value,
                                          );
                                        } else {
                                          if (mounted) {
                                            setState(
                                              () => _isDailyReminderOn = false,
                                            );
                                          }
                                          await _updatePreference(
                                            'is_daily_reminder_on',
                                            false,
                                          );
                                          await NotificationService()
                                              .cancelDailyStudyReminderOnly();
                                          await NotificationService()
                                              .rescheduleRandomStudyReminders(
                                            globalLanguage.value,
                                            force: true,
                                          );
                                        }
                                      }
                                    : null,
                              ),
                              if (effectiveReminderOn) ...[
                                Divider(height: 1, color: borderColor),
                                ValueListenableBuilder<TimeOfDay>(
                                  valueListenable: globalReminderTime,
                                  builder: (context, time, _) {
                                    return _buildLinkTile(
                                      title: AppLocalizations
                                          .settingsReminderTimeTitle(),
                                      icon: Icons.access_time_rounded,
                                      trailingText: time.format(context),
                                      textColor: textColor,
                                      subTextColor: subTextColor,
                                      onTap: _showTimePicker,
                                    );
                                  },
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      Text(
                        AppLocalizations.settingsSectionAccount(),
                        style: AppTextStyles.labelLarge.copyWith(
                          color: subTextColor,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _buildSettingsContainer(
                        children: [
                          ValueListenableBuilder<String>(
                            valueListenable: globalDisplayName,
                            builder: (context, displayName, _) {
                              return _buildLinkTile(
                                title:
                                    AppLocalizations.settingsEditProfileTitle(),
                                subtitle: displayName,
                                icon: Icons.person_outline_rounded,
                                textColor: textColor,
                                subTextColor: subTextColor,
                                onTap: _openEditProfileScreen,
                              );
                            },
                          ),
                          Divider(height: 1, color: borderColor),
                          Builder(
                            builder: (_) {
                              final availability =
                                  _resolvePasswordAvailability();
                              final bool canChangePassword = availability ==
                                  PasswordChangeAvailability.available;
                              return _buildLinkTile(
                                title: AppLocalizations
                                    .settingsChangePasswordTitle(),
                                subtitle:
                                    _resolveChangePasswordDisabledSubtitle(
                                  availability,
                                ),
                                icon: Icons.lock_outline_rounded,
                                textColor: textColor,
                                subTextColor: subTextColor,
                                enabled: canChangePassword,
                                onTap: canChangePassword
                                    ? _openChangePasswordScreen
                                    : null,
                              );
                            },
                          ),
                          Divider(height: 1, color: borderColor),
                          Builder(
                            builder: (_) {
                              final bool hasRealUser =
                                  !GameManager.isDevSession &&
                                      _supabase?.auth.currentUser != null;
                              final Color errorColor = isDark
                                  ? AppColors.errorDark
                                  : AppColors.errorLight;
                              final String subtitle = hasRealUser
                                  ? AppLocalizations
                                      .settingsDeleteAccountSubtitle()
                                  : (GameManager.isDevSession
                                      ? AppLocalizations
                                          .settingsDeleteAccountDevNote()
                                      : AppLocalizations
                                          .settingsDeleteAccountSignedOutNote());
                              return _buildLinkTile(
                                title: AppLocalizations
                                    .settingsDeleteAccountTitle(),
                                subtitle: subtitle,
                                icon: Icons.delete_forever_outlined,
                                textColor: hasRealUser ? errorColor : textColor,
                                iconColor: hasRealUser ? errorColor : null,
                                subTextColor: subTextColor,
                                enabled: hasRealUser,
                                onTap: hasRealUser
                                    ? _openDeleteAccountScreen
                                    : null,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      Text(
                        AppLocalizations.settingsSectionAbout(),
                        style: AppTextStyles.labelLarge.copyWith(
                          color: subTextColor,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _buildSettingsContainer(
                        children: [
                          _buildLinkTile(
                            title:
                                AppLocalizations.settingsPrivacyPolicyTitle(),
                            icon: Icons.privacy_tip_outlined,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            onTap: () => _openLegalDocument(
                              LegalDocumentType.privacyPolicy,
                            ),
                          ),
                          Divider(height: 1, color: borderColor),
                          _buildLinkTile(
                            title:
                                AppLocalizations.settingsTermsOfServiceTitle(),
                            icon: Icons.description_outlined,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            onTap: () => _openLegalDocument(
                              LegalDocumentType.termsOfService,
                            ),
                          ),
                          Divider(height: 1, color: borderColor),
                          _buildLinkTile(
                            title: AppLocalizations.settingsAboutAppTitle(),
                            icon: Icons.info_outline_rounded,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            onTap: () => AppDialogs.showAboutApp(context),
                          ),
                          Divider(height: 1, color: borderColor),
                          _buildLinkTile(
                            title: AppLocalizations.settingsVersionTitle(),
                            icon: Icons.verified_outlined,
                            trailingText: _appVersion ??
                                AppLocalizations.settingsLoadingVersion(),
                            textColor: textColor,
                            subTextColor: subTextColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
          },
        );
      },
    );
  }

  Widget _buildSettingsContainer({required List<Widget> children}) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: children),
    );
  }

  Widget _buildLanguageTile({
    required String title,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 4,
      ),
      leading: Icon(Icons.language_rounded, color: primaryColor, size: 24),
      title: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            globalLanguage.value == 'en' ? "English" : "Indonesia",
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: subTextColor,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.arrow_forward_ios_rounded, size: 16, color: subTextColor),
        ],
      ),
      onTap: _showLanguageDialog,
    );
  }

  Widget _buildSwitchTile({
    required String title,
    String? subtitle,
    String? semanticsLabel,
    required IconData icon,
    required bool value,
    required ValueChanged<bool>? onChanged,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    bool enabled = true,
  }) {
    final Color effectiveTextColor =
        enabled ? textColor : subTextColor.withValues(alpha: 0.7);
    final Color effectiveIconColor =
        enabled ? primaryColor : subTextColor.withValues(alpha: 0.55);

    final Widget tile = ListTile(
      enabled: enabled,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 4,
      ),
      leading: Icon(icon, color: effectiveIconColor, size: 24),
      title: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(
          fontWeight: FontWeight.w800,
          color: effectiveTextColor,
        ),
      ),
      subtitle: subtitle != null && subtitle.isNotEmpty
          ? Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                color: subTextColor,
              ),
            )
          : null,
      trailing: Switch(
        value: enabled ? value : false,
        onChanged: enabled ? onChanged : null,
        activeThumbColor: Colors.white,
        activeTrackColor: primaryColor,
        inactiveTrackColor: subTextColor.withValues(alpha: 0.3),
      ),
    );

    if (semanticsLabel != null && semanticsLabel.isNotEmpty) {
      return Semantics(
        toggled: enabled && value,
        enabled: enabled,
        label: semanticsLabel,
        child: tile,
      );
    }
    return tile;
  }

  Widget _buildLinkTile({
    required String title,
    String? subtitle,
    required IconData icon,
    String? trailingText,
    required Color textColor,
    required Color subTextColor,
    Color? iconColor,
    bool enabled = true,
    VoidCallback? onTap,
  }) {
    final Color effectiveTextColor =
        enabled ? textColor : subTextColor.withValues(alpha: 0.7);
    final Color effectiveIconColor = enabled
        ? (iconColor ?? subTextColor)
        : subTextColor.withValues(alpha: 0.55);

    return ListTile(
      enabled: enabled,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 4,
      ),
      leading: Icon(icon, color: effectiveIconColor, size: 24),
      title: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(
          fontWeight: FontWeight.w800,
          color: effectiveTextColor,
        ),
      ),
      subtitle: subtitle != null && subtitle.isNotEmpty
          ? Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                color: subTextColor,
              ),
            )
          : null,
      trailing: trailingText != null
          ? Text(
              trailingText,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: subTextColor,
              ),
            )
          : (enabled
              ? Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: subTextColor,
                )
              : null),
      onTap: enabled ? onTap : null,
    );
  }
}
