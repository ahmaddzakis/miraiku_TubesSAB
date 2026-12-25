import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/models/avatar_item.dart';
import '../../core/notification_service.dart';
import '../../core/repository/avatar_repository.dart';
import '../../core/repository/local_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/user_avatar.dart';
import 'account_validators.dart';
import 'screen_avatar_gallery.dart';

/// Full-screen Edit Profile experience with:
/// - Collectible Mochi avatar selector (opens [AvatarGalleryScreen]) with themed initials fallback
/// - Real-time Display Name & Bio validation with clear rules
/// - Read-only Email display
/// - Offline-first persistence via SharedPreferences + [LocalRepository] & [AvatarRepository]
/// - Unsaved-changes guard dialog on back navigation
class EditProfileScreen extends StatefulWidget {
  /// Optional overrides primarily for widget testing.
  final String? initialDisplayName;
  final String? initialBio;
  final String? initialEmail;
  final String? initialAvatarId;
  final AvatarRepository? avatarRepositoryOverride;
  final Future<void> Function(String displayName, String bio)? onSaveOverride;
  final Future<AvatarSelectResult> Function(String? avatarId)?
      onSaveAvatarOverride;

  const EditProfileScreen({
    super.key,
    this.initialDisplayName,
    this.initialBio,
    this.initialEmail,
    this.initialAvatarId,
    this.avatarRepositoryOverride,
    this.onSaveOverride,
    this.onSaveAvatarOverride,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final FocusNode _nameFocusNode;
  late final FocusNode _bioFocusNode;

  late String _initialName;
  late String _initialBio;
  String? _initialAvatarId;
  String? _draftAvatarId;
  String _userEmail = '';

  DisplayNameError? _nameError;
  BioError? _bioError;
  bool _isSaving = false;
  bool _isAllowingPop = false;

  AvatarRepository get _avatarRepo =>
      widget.avatarRepositoryOverride ?? AvatarRepository.instance;

  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _initialName = AccountValidators.normalizeDisplayName(
      widget.initialDisplayName ?? globalDisplayName.value,
    );
    _initialBio = (widget.initialBio ?? globalUserBio.value).trim();
    _initialAvatarId = _normalizeAvatarId(
      widget.initialAvatarId ?? globalAvatarId.value,
    );
    _draftAvatarId = _initialAvatarId;
    _userEmail = widget.initialEmail ??
        _supabase?.auth.currentUser?.email ??
        '';

    _nameController = TextEditingController(text: _initialName);
    _bioController = TextEditingController(text: _initialBio);
    _nameFocusNode = FocusNode();
    _bioFocusNode = FocusNode();

    _nameError = AccountValidators.validateDisplayName(_nameController.text);
    _bioError = AccountValidators.validateBio(_bioController.text);
  }

  String? _normalizeAvatarId(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _nameFocusNode.dispose();
    _bioFocusNode.dispose();
    super.dispose();
  }

  String get _currentNormalizedName =>
      AccountValidators.normalizeDisplayName(_nameController.text);

  String get _currentTrimmedBio => _bioController.text.trim();

  bool get _hasProfileFieldsChanged =>
      _currentNormalizedName != _initialName ||
      _currentTrimmedBio != _initialBio;

  bool get _hasAvatarChanged => _draftAvatarId != _initialAvatarId;

  bool get _hasUnsavedChanges => _hasProfileFieldsChanged || _hasAvatarChanged;

  bool get _isFormValid => _nameError == null && _bioError == null;

  bool get _canSave => _hasUnsavedChanges && _isFormValid && !_isSaving;

  void _onNameChanged(String value) {
    setState(() {
      _nameError = AccountValidators.validateDisplayName(value);
    });
  }

  void _onBioChanged(String value) {
    setState(() {
      _bioError = AccountValidators.validateBio(value);
    });
  }

  String? _resolveNameErrorText(DisplayNameError? error) {
    switch (error) {
      case null:
        return null;
      case DisplayNameError.empty:
        return AppLocalizations.editProfileDisplayNameEmpty();
      case DisplayNameError.tooShort:
        return AppLocalizations.editProfileDisplayNameTooShort();
      case DisplayNameError.tooLong:
        return AppLocalizations.editProfileDisplayNameTooLong();
      case DisplayNameError.invalidCharacters:
        return AppLocalizations.editProfileDisplayNameInvalidChars();
      case DisplayNameError.noAlphanumeric:
        return AppLocalizations.editProfileDisplayNameNoAlphanumeric();
    }
  }

  String? _resolveBioErrorText(BioError? error) {
    switch (error) {
      case null:
        return null;
      case BioError.tooLong:
        return AppLocalizations.editProfileBioTooLong();
    }
  }

  Future<bool> _hasNetworkConnection() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  String _resolveAvatarErrorMessage(AvatarErrorCode? code) {
    switch (code) {
      case AvatarErrorCode.notOwned:
        return AppLocalizations.avatarErrorNotOwned();
      case AvatarErrorCode.offline:
        return AppLocalizations.avatarErrorOffline();
      case AvatarErrorCode.sessionExpired:
        return AppLocalizations.avatarErrorSessionExpired();
      case AvatarErrorCode.devSessionUnavailable:
        return AppLocalizations.avatarErrorDevSession();
      case AvatarErrorCode.network:
        return AppLocalizations.avatarErrorNetwork();
      default:
        return AppLocalizations.avatarErrorGeneric();
    }
  }

  Future<void> _openAvatarGallery() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => AvatarGalleryScreen(
          selectedAvatarId: _draftAvatarId,
          repository: widget.avatarRepositoryOverride,
        ),
      ),
    );

    if (!mounted || result == null) return;
    if (result['changed'] == true) {
      setState(() {
        _draftAvatarId = _normalizeAvatarId(result['avatarId'] as String?);
      });
    }
  }

  Future<void> _handleSave() async {
    final nameErr = AccountValidators.validateDisplayName(_nameController.text);
    final bioErr = AccountValidators.validateBio(_bioController.text);
    if (nameErr != null || bioErr != null) {
      setState(() {
        _nameError = nameErr;
        _bioError = bioErr;
      });
      return;
    }
    if (!_hasUnsavedChanges || _isSaving) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final String newName = _currentNormalizedName;
    final String newBio = _currentTrimmedBio;
    final String? newAvatarId = _draftAvatarId;
    final bool avatarChanged = _hasAvatarChanged;
    final bool fieldsChanged = _hasProfileFieldsChanged;
    bool avatarSyncedToServer = true;

    try {
      if (avatarChanged) {
        final AvatarSelectResult avatarResult =
            widget.onSaveAvatarOverride != null
                ? await widget.onSaveAvatarOverride!(newAvatarId)
                : await _avatarRepo.selectAvatar(newAvatarId);

        if (!avatarResult.isSuccess) {
          if (mounted) {
            AppSnackbar.showError(
              context,
              _resolveAvatarErrorMessage(avatarResult.errorCode),
            );
          }
          return;
        }
        avatarSyncedToServer = avatarResult.syncedToServer;
      }

      if (fieldsChanged) {
        if (widget.onSaveOverride != null) {
          await widget.onSaveOverride!(newName, newBio);
        } else {
          // 1. Offline-first: write immediately to local storage & reactive globals
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('display_name', newName);
          await prefs.setString('bio', newBio);

          globalDisplayName.value = newName;
          globalUserBio.value = newBio;

          // 2. Queue cloud sync using LocalRepository (never throws when offline)
          await LocalRepository.queueActionsBatch({
            'display_name': newName,
            'bio': newBio,
          });

          // 3. Refresh personalized notification text if reminder is enabled
          if (prefs.getBool('is_daily_reminder_on') == true) {
            unawaited(
              NotificationService()
                  .scheduleDailyStudyReminder(globalLanguage.value)
                  .catchError((_) {}),
            );
          }
        }
      }

      if (!mounted) return;

      final bool isOnline;
      if (widget.onSaveOverride != null ||
          widget.onSaveAvatarOverride != null ||
          GameManager.isDevSession) {
        isOnline = avatarSyncedToServer;
      } else {
        isOnline = avatarSyncedToServer && await _hasNetworkConnection();
      }

      if (!mounted) return;

      _initialName = newName;
      _initialBio = newBio;
      _initialAvatarId = newAvatarId;
      _isAllowingPop = true;

      AppSnackbar.showSuccess(
        context,
        isOnline
            ? AppLocalizations.editProfileSavedSuccess()
            : AppLocalizations.editProfileSavedOffline(),
      );

      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          AppLocalizations.editProfileSaveError(),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleAttemptPop() async {
    if (_isSaving) return;
    if (!_hasUnsavedChanges) {
      if (mounted) Navigator.pop(context);
      return;
    }

    final bool isDark = globalDarkMode.value;
    final Color errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final bool? shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor:
            isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: errorColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.edit_off_rounded,
                size: 40,
                color: errorColor,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.editProfileDiscardTitle(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium.copyWith(color: textColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.editProfileDiscardBody(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: subTextColor),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.editProfileKeepEditingCta(),
                    variant: AppButtonVariant.ghost,
                    height: 48,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    onPressed: () => Navigator.pop(dialogContext, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.editProfileDiscardCta(),
                    variant: AppButtonVariant.danger,
                    height: 48,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    onPressed: () => Navigator.pop(dialogContext, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (shouldDiscard == true && mounted) {
      setState(() => _isAllowingPop = true);
      Navigator.pop(context);
    }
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
            final Color surfaceColor =
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
            final Color fieldBg = isDark
                ? AppColors.surfaceVariantDark
                : AppColors.surfaceVariantLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subTextColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color borderColor =
                isDark ? AppColors.borderDark : AppColors.borderLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;
            final Color errorColor =
                isDark ? AppColors.errorDark : AppColors.errorLight;

            final String? nameErrorText = _resolveNameErrorText(_nameError);
            final String? bioErrorText = _resolveBioErrorText(_bioError);
            final String previewName = _currentNormalizedName.isNotEmpty
                ? _currentNormalizedName
                : _initialName;
            final String displayEmail = _userEmail.isNotEmpty
                ? _userEmail
                : AppLocalizations.editProfileEmailUnavailable();

            return PopScope(
              canPop: _isAllowingPop || (!_hasUnsavedChanges && !_isSaving),
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) return;
                _handleAttemptPop();
              },
              child: Scaffold(
                backgroundColor: bgColor,
                appBar: AppBar(
                  backgroundColor: bgColor,
                  elevation: 0,
                  centerTitle: true,
                  leading: Semantics(
                    button: true,
                    label: AppLocalizations.settingsBackSemantics(),
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: textColor,
                        size: 20,
                      ),
                      onPressed: _handleAttemptPop,
                    ),
                  ),
                  title: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppLocalizations.editProfileTitle(),
                      style: AppTextStyles.titleLarge.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                body: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // 1. Avatar Header Card
                                _EditProfileAvatarSection(
                                  draftAvatarId: _draftAvatarId,
                                  previewName: previewName,
                                  langCode: lang,
                                  isDark: isDark,
                                  isBusy: _isSaving,
                                  onOpenGallery: _openAvatarGallery,
                                ),
                                const SizedBox(height: AppSpacing.xl),

                                // 2. Editable Profile Fields Card
                                AppCard(
                                  child: AutofillGroup(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Display Name
                                        _FieldLabelRow(
                                          label: AppLocalizations
                                              .editProfileDisplayNameLabel(),
                                          counter:
                                              '${_currentNormalizedName.length}/${AccountValidators.maxDisplayNameLength}',
                                          textColor: textColor,
                                          subTextColor: subTextColor,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Semantics(
                                          textField: true,
                                          label: AppLocalizations
                                              .editProfileDisplayNameLabel(),
                                          child: TextField(
                                            controller: _nameController,
                                            focusNode: _nameFocusNode,
                                            enabled: !_isSaving,
                                            autofillHints: const [
                                              AutofillHints.name,
                                            ],
                                            textCapitalization:
                                                TextCapitalization.words,
                                            textInputAction:
                                                TextInputAction.next,
                                            maxLength: AccountValidators
                                                .maxDisplayNameLength,
                                            onChanged: _onNameChanged,
                                            onSubmitted: (_) =>
                                                _bioFocusNode.requestFocus(),
                                            style: AppTextStyles.bodyLarge
                                                .copyWith(
                                              color: textColor,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            decoration: _buildInputDecoration(
                                              hintText: AppLocalizations
                                                  .editProfileDisplayNameHint(),
                                              helperText: nameErrorText == null
                                                  ? AppLocalizations
                                                      .editProfileDisplayNameHelper()
                                                  : null,
                                              errorText: nameErrorText,
                                              prefixIcon: Icons.person_rounded,
                                              fieldBg: fieldBg,
                                              borderColor: borderColor,
                                              primaryColor: primaryColor,
                                              errorColor: errorColor,
                                              subTextColor: subTextColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),

                                        // Bio (Optional)
                                        _FieldLabelRow(
                                          label: AppLocalizations
                                              .editProfileBioLabel(),
                                          counter:
                                              '${_currentTrimmedBio.length}/${AccountValidators.maxBioLength}',
                                          textColor: textColor,
                                          subTextColor: subTextColor,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Semantics(
                                          textField: true,
                                          label: AppLocalizations
                                              .editProfileBioLabel(),
                                          child: TextField(
                                            controller: _bioController,
                                            focusNode: _bioFocusNode,
                                            enabled: !_isSaving,
                                            textCapitalization:
                                                TextCapitalization.sentences,
                                            textInputAction:
                                                TextInputAction.done,
                                            maxLines: 2,
                                            minLines: 1,
                                            maxLength: AccountValidators
                                                .maxBioLength,
                                            onChanged: _onBioChanged,
                                            onSubmitted: (_) {
                                              if (_canSave) _handleSave();
                                            },
                                            style: AppTextStyles.bodyLarge
                                                .copyWith(
                                              color: textColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            decoration: _buildInputDecoration(
                                              hintText: AppLocalizations
                                                  .editProfileBioHint(),
                                              errorText: bioErrorText,
                                              prefixIcon:
                                                  Icons.notes_rounded,
                                              fieldBg: fieldBg,
                                              borderColor: borderColor,
                                              primaryColor: primaryColor,
                                              errorColor: errorColor,
                                              subTextColor: subTextColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),

                                        // Read-only Email
                                        Text(
                                          AppLocalizations
                                              .editProfileEmailLabel(),
                                          style: AppTextStyles.labelLarge
                                              .copyWith(
                                            color: textColor,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Semantics(
                                          readOnly: true,
                                          label:
                                              '${AppLocalizations.editProfileEmailLabel()}: $displayEmail. ${AppLocalizations.editProfileEmailReadOnlyNote()}',
                                          child: Container(
                                            width: double.infinity,
                                            constraints: const BoxConstraints(
                                              minHeight:
                                                  AppSpacing.minTapTarget,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.md,
                                              vertical: AppSpacing.sm,
                                            ),
                                            decoration: BoxDecoration(
                                              color: fieldBg.withValues(
                                                alpha: 0.65,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppSpacing.radiusMd,
                                              ),
                                              border: Border.all(
                                                color: borderColor,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.email_outlined,
                                                  size: 20,
                                                  color: subTextColor,
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    displayEmail,
                                                    style: AppTextStyles
                                                        .bodyMedium
                                                        .copyWith(
                                                      color: subTextColor,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.xs,
                                                ),
                                                Icon(
                                                  Icons.lock_outline_rounded,
                                                  size: 16,
                                                  color: subTextColor,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          AppLocalizations
                                              .editProfileEmailReadOnlyNote(),
                                          style: AppTextStyles.labelMedium
                                              .copyWith(
                                            color: subTextColor,
                                            letterSpacing: 0,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                              ],
                            ),
                          ),
                        ),

                        // 3. Pinned Bottom Save Bar
                        Container(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.md,
                            AppSpacing.xl,
                            MediaQuery.of(context).padding.bottom +
                                AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            border: Border(
                              top: BorderSide(color: borderColor),
                            ),
                            boxShadow: AppShadows.navBar(isDark),
                          ),
                          child: AppButton(
                            label: AppLocalizations.editProfileSaveCta(),
                            isLoading: _isSaving,
                            onPressed: _canSave ? _handleSave : null,
                          ),
                        ),
                      ],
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

  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    required Color fieldBg,
    required Color borderColor,
    required Color primaryColor,
    required Color errorColor,
    required Color subTextColor,
    String? helperText,
    String? errorText,
  }) {
    return InputDecoration(
      counterText: '',
      hintText: hintText,
      hintStyle: AppTextStyles.bodyMedium.copyWith(
        color: subTextColor.withValues(alpha: 0.75),
      ),
      helperText: helperText,
      helperMaxLines: 2,
      helperStyle: AppTextStyles.labelMedium.copyWith(
        color: subTextColor,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
      ),
      errorText: errorText,
      errorMaxLines: 2,
      errorStyle: AppTextStyles.labelMedium.copyWith(
        color: errorColor,
        letterSpacing: 0,
        fontWeight: FontWeight.w700,
      ),
      filled: true,
      fillColor: fieldBg,
      prefixIcon: Icon(prefixIcon, color: subTextColor, size: 20),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: errorColor, width: 2),
      ),
    );
  }
}

class _EditProfileAvatarSection extends StatelessWidget {
  final String? draftAvatarId;
  final String previewName;
  final String langCode;
  final bool isDark;
  final bool isBusy;
  final VoidCallback onOpenGallery;

  const _EditProfileAvatarSection({
    required this.draftAvatarId,
    required this.previewName,
    required this.langCode,
    required this.isDark,
    required this.isBusy,
    required this.onOpenGallery,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final AvatarItem? selectedItem = AvatarCatalog.findById(draftAvatarId);

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          Semantics(
            button: true,
            label:
                '${AppLocalizations.editProfileAvatarSemantics(previewName)}. ${AppLocalizations.editProfileChangeAvatarCta()}',
            child: InkWell(
              onTap: isBusy ? null : onOpenGallery,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  UserAvatar(
                    avatarId: draftAvatarId,
                    displayName: previewName,
                    size: 96,
                    isDark: isDark,
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: surfaceColor, width: 2.5),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: AppLocalizations.editProfileChangeAvatarCta(),
            icon: Icons.face_retouching_natural_rounded,
            variant: AppButtonVariant.secondary,
            expand: false,
            height: AppSpacing.minTapTarget,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
            ),
            onPressed: isBusy ? null : onOpenGallery,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            selectedItem != null
                ? selectedItem.localizedName(langCode)
                : AppLocalizations.editProfileAvatarSubtitle(),
            textAlign: TextAlign.center,
            style: AppTextStyles.labelMedium.copyWith(
              color: subTextColor,
              letterSpacing: 0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabelRow extends StatelessWidget {
  final String label;
  final String counter;
  final Color textColor;
  final Color subTextColor;

  const _FieldLabelRow({
    required this.label,
    required this.counter,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.labelLarge.copyWith(
              color: textColor,
              letterSpacing: 0.4,
            ),
          ),
        ),
        Text(
          counter,
          style: AppTextStyles.labelMedium.copyWith(
            color: subTextColor,
            letterSpacing: 0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
