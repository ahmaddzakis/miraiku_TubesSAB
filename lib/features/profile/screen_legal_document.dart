import 'package:flutter/material.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../data/legal/legal_documents.dart';

/// Reusable offline legal document viewer for Privacy Policy and Terms of Service.
///
/// Features:
/// - Header with title, version badge, last-updated date, and offline indicator
/// - Interactive Table of Contents at top (tap to jump smoothly to any section)
/// - Numbered sections with comfortable reading width, line height, and WCAG AA contrast
class LegalDocumentScreen extends StatefulWidget {
  final LegalDocumentType documentType;

  const LegalDocumentScreen({
    super.key,
    required this.documentType,
  });

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {};

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  GlobalKey _keyForSection(String id) {
    return _sectionKeys.putIfAbsent(id, () => GlobalKey());
  }

  void _scrollToSection(String id) {
    final BuildContext? targetContext = _sectionKeys[id]?.currentContext;
    if (targetContext == null) return;

    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      targetContext,
      duration: reduceMotion ? Duration.zero : AppSpacing.animNormal,
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.animateTo(
        0,
        duration: AppSpacing.animNormal,
        curve: Curves.easeOutCubic,
      );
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
            final LegalDocument doc = LegalDocumentsRepository.getDocument(
              widget.documentType,
              lang,
            );

            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subTextColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;
            final Color borderColor =
                isDark ? AppColors.borderDark : AppColors.borderLight;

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
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: textColor,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    doc.title,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w900,
                    ),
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
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Document Metadata Header Card
                          _LegalHeaderCard(
                            document: doc,
                            isDark: isDark,
                            primaryColor: primaryColor,
                            textColor: textColor,
                            subTextColor: subTextColor,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // 2. Compact Interactive Table of Contents
                          if (doc.sections.isNotEmpty) ...[
                            _LegalTocCard(
                              sections: doc.sections,
                              isDark: isDark,
                              primaryColor: primaryColor,
                              textColor: textColor,
                              subTextColor: subTextColor,
                              borderColor: borderColor,
                              onSelectSection: _scrollToSection,
                            ),
                            const SizedBox(height: AppSpacing.xl),
                          ],

                          // 3. Numbered Sections
                          for (int i = 0; i < doc.sections.length; i++) ...[
                            _LegalSectionCard(
                              key: _keyForSection(doc.sections[i].id),
                              number: i + 1,
                              section: doc.sections[i],
                              isDark: isDark,
                              primaryColor: primaryColor,
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                            if (i < doc.sections.length - 1)
                              const SizedBox(height: AppSpacing.md),
                          ],

                          // 4. Back to Top Footer CTA
                          if (doc.sections.length > 3) ...[
                            const SizedBox(height: AppSpacing.xl),
                            Center(
                              child: AppButton(
                                label: AppLocalizations.legalBackToTopCta(),
                                icon: Icons.arrow_upward_rounded,
                                variant: AppButtonVariant.secondary,
                                expand: false,
                                height: AppSpacing.minTapTarget,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xl,
                                ),
                                onPressed: _scrollToTop,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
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
}

class _LegalHeaderCard extends StatelessWidget {
  final LegalDocument document;
  final bool isDark;
  final Color primaryColor;
  final Color textColor;
  final Color subTextColor;

  const _LegalHeaderCard({
    required this.document,
    required this.isDark,
    required this.primaryColor,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppBadge(
            label: AppLocalizations.legalVersionBadge(document.version),
            icon: Icons.verified_outlined,
            color: primaryColor,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            document.title,
            style: AppTextStyles.headlineMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: subTextColor,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  AppLocalizations.legalLastUpdatedLabel(document.lastUpdated),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: subTextColor,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (document.summary.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              document.summary,
              style: AppTextStyles.bodyMedium.copyWith(
                color: subTextColor,
                height: 1.65,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LegalTocCard extends StatelessWidget {
  final List<LegalSection> sections;
  final bool isDark;
  final Color primaryColor;
  final Color textColor;
  final Color subTextColor;
  final Color borderColor;
  final ValueChanged<String> onSelectSection;

  const _LegalTocCard({
    required this.sections,
    required this.isDark,
    required this.primaryColor,
    required this.textColor,
    required this.subTextColor,
    required this.borderColor,
    required this.onSelectSection,
  });

  @override
  Widget build(BuildContext context) {
    final Color chipBg = isDark
        ? AppColors.surfaceVariantDark
        : AppColors.surfaceVariantLight;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.format_list_numbered_rounded,
                size: 18,
                color: primaryColor,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                AppLocalizations.legalTocTitle(),
                style: AppTextStyles.labelLarge.copyWith(
                  color: primaryColor,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int index = 0; index < sections.length; index++) ...[
                Builder(
                  builder: (context) {
                    final LegalSection section = sections[index];
                    final int number = index + 1;
                    return Semantics(
                      button: true,
                      label: AppLocalizations.legalJumpToSectionSemantics(
                        number,
                        section.title,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          onTap: () => onSelectSection(section.id),
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(
                              minHeight: AppSpacing.minTapTarget,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: chipBg,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 26,
                                  child: Text(
                                    '$number.',
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: primaryColor,
                                      letterSpacing: 0,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    section.title,
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: textColor,
                                      letterSpacing: 0,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (index < sections.length - 1)
                  const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LegalSectionCard extends StatelessWidget {
  final int number;
  final LegalSection section;
  final bool isDark;
  final Color primaryColor;
  final Color textColor;
  final Color subTextColor;

  const _LegalSectionCard({
    super.key,
    required this.number,
    required this.section,
    required this.isDark,
    required this.primaryColor,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color numberBg = isDark
        ? AppColors.primaryContainerDark
        : AppColors.primaryContainerLight;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: numberBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  '$number',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: primaryColor,
                    letterSpacing: 0,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  section.title,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (section.paragraphs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            for (int i = 0; i < section.paragraphs.length; i++) ...[
              Text(
                section.paragraphs[i],
                style: AppTextStyles.bodyMedium.copyWith(
                  color: textColor,
                  height: 1.65,
                ),
              ),
              if (i < section.paragraphs.length - 1)
                const SizedBox(height: AppSpacing.sm),
            ],
          ],
          if (section.bullets.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            for (int i = 0; i < section.bullets.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      section.bullets[i],
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: subTextColor,
                        height: 1.65,
                      ),
                    ),
                  ),
                ],
              ),
              if (i < section.bullets.length - 1)
                const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ],
      ),
    );
  }
}
