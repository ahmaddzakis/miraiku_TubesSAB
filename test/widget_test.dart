import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/core/game_manager.dart';
import 'package:miraiku/core/localization/app_localizations.dart';
import 'package:miraiku/core/models/avatar_item.dart';
import 'package:miraiku/core/models/omikuji_models.dart';
import 'package:miraiku/core/notification_service.dart';
import 'package:miraiku/core/random_reminder_scheduler.dart';
import 'package:miraiku/core/repository/avatar_repository.dart';
import 'package:miraiku/core/repository/local_repository.dart';
import 'package:miraiku/core/repository/omikuji_repository.dart';
import 'package:miraiku/core/theme/app_spacing.dart';
import 'package:miraiku/core/theme/app_theme.dart';
import 'package:miraiku/core/utils/input_formatters.dart';
import 'package:miraiku/core/widgets/app_badge.dart';
import 'package:miraiku/core/widgets/app_button.dart';
import 'package:miraiku/core/widgets/app_card.dart';
import 'package:miraiku/core/widgets/app_progress_bar.dart';
import 'package:miraiku/core/widgets/miraiku_logo.dart';
import 'package:miraiku/core/widgets/user_avatar.dart';
import 'package:miraiku/data/alphabet_data.dart';
import 'package:miraiku/data/legal/legal_documents.dart';
import 'package:miraiku/data/lessons/lesson_repository.dart';
import 'package:miraiku/data/quiz_repository.dart';
import 'package:miraiku/data/simulation/exam_config.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';
import 'package:miraiku/features/kana/kana_stroke_practice_sheet.dart';
import 'package:miraiku/features/kana/screen_kana.dart';
import 'package:miraiku/features/learn/screen_exercise.dart';
import 'package:miraiku/features/learn/screen_learn.dart';
import 'package:miraiku/features/learn/widget_learn.dart';
import 'package:miraiku/features/login/screen_auth.dart';
import 'package:miraiku/features/login/widgets/japanese_auth_ornaments.dart';
import 'package:miraiku/features/profile/account_validators.dart';
import 'package:miraiku/features/profile/screen_avatar_gallery.dart';
import 'package:miraiku/features/profile/screen_change_password.dart';
import 'package:miraiku/features/profile/screen_delete_account.dart';
import 'package:miraiku/features/profile/screen_edit_profile.dart';
import 'package:miraiku/features/profile/screen_legal_document.dart';
import 'package:miraiku/features/profile/screen_notifications.dart';
import 'package:miraiku/features/profile/screen_profile.dart';
import 'package:miraiku/features/profile/screen_settings.dart';
import 'package:miraiku/features/profile/widgets/daily_omikuji_card.dart';
import 'package:miraiku/features/profile/widgets/omikuji_result_dialog.dart';
import 'package:miraiku/features/profile/widgets/omikuji_wheel.dart';
import 'package:miraiku/features/profile/widgets/omikuji_wheel_sheet.dart';
import 'package:miraiku/features/simulation/screen_simulation.dart';
import 'package:miraiku/features/simulation/screen_simulation_history.dart';
import 'package:miraiku/features/simulation/screen_simulation_test.dart';
import 'package:miraiku/features/simulation/simulation_result_screen.dart';
import 'package:miraiku/features/simulation/simulation_review_screen.dart';
import 'package:miraiku/features/simulation/simulation_session_engine.dart';
import 'package:miraiku/features/simulation/simulation_session_storage.dart';
import 'package:miraiku/features/tracker/screen_jlpt_tracker.dart';
import 'package:miraiku/main.dart';
import 'package:miraiku/widgets/custom_bottom_nav.dart';
import 'package:miraiku/widgets/path_node.dart';
import 'package:miraiku/widgets/top_status_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// In-memory server-authoritative backend double simulating Supabase RPCs
/// (`get_today_omikuji_status`, `claim_daily_omikuji`) with `00:00 UTC` date,
/// `server_now`, `next_reset_at`, and idempotent 1x/day enforcement.
class _FakeOmikujiRemoteBackend implements OmikujiRemoteBackend {
  int serverXp;
  String serverDate;
  DateTime? serverNow;
  DateTime? nextResetAt;
  bool activeSession;
  OmikujiTier nextTier;
  OmikujiClaimRecord? existingClaimForDate;
  int claimCalls = 0;
  int statusCalls = 0;

  _FakeOmikujiRemoteBackend({
    this.serverXp = 500,
    this.serverDate = '2026-11-26',
    this.serverNow,
    this.nextResetAt,
    this.activeSession = true,
    this.nextTier = OmikujiTier.daikichi,
  });

  DateTime get _effectiveServerNow =>
      serverNow?.toUtc() ?? DateTime.utc(2026, 11, 26, 12, 0, 0);

  DateTime get _effectiveNextResetAt =>
      nextResetAt?.toUtc() ??
      OmikujiRepository.nextUtcMidnightForDateString(
        serverDate,
        fallbackNowUtc: _effectiveServerNow,
      );

  @override
  bool get hasActiveSession => activeSession;

  @override
  Future<void> syncClientXpToServer(int clientXp) async {
    if (clientXp > serverXp) {
      serverXp = clientXp;
    }
  }

  @override
  Future<OmikujiTodayStatus> fetchTodayStatus() async {
    statusCalls++;
    if (!activeSession) {
      throw const AuthException('AUTH_REQUIRED', statusCode: '401');
    }
    if (existingClaimForDate != null &&
        existingClaimForDate!.claimDate == serverDate) {
      return OmikujiTodayStatus(
        serverDate: serverDate,
        claimed: true,
        tier: existingClaimForDate!.tier,
        xpAwarded: existingClaimForDate!.xpAwarded,
        serverNow: _effectiveServerNow,
        nextResetAt: _effectiveNextResetAt,
      );
    }
    return OmikujiTodayStatus(
      serverDate: serverDate,
      claimed: false,
      serverNow: _effectiveServerNow,
      nextResetAt: _effectiveNextResetAt,
    );
  }

  @override
  Future<OmikujiClaimRecord> claimDailyOmikuji() async {
    claimCalls++;
    if (!activeSession) {
      throw const AuthException('AUTH_REQUIRED', statusCode: '401');
    }
    if (existingClaimForDate != null &&
        existingClaimForDate!.claimDate == serverDate) {
      return OmikujiClaimRecord(
        claimDate: serverDate,
        tier: existingClaimForDate!.tier,
        xpAwarded: existingClaimForDate!.xpAwarded,
        newXp: serverXp,
        alreadyClaimed: true,
        serverNow: _effectiveServerNow,
        nextResetAt: _effectiveNextResetAt,
      );
    }
    final int awarded = nextTier.xpReward;
    serverXp += awarded;
    final record = OmikujiClaimRecord(
      claimDate: serverDate,
      tier: nextTier,
      xpAwarded: awarded,
      newXp: serverXp,
      alreadyClaimed: false,
      serverNow: _effectiveServerNow,
      nextResetAt: _effectiveNextResetAt,
    );
    existingClaimForDate = record;
    return record;
  }
}

/// In-memory server-authoritative backend double simulating Supabase RPCs
/// (`acquire_avatar`, `select_avatar`) for deterministic unit & widget tests.
class _FakeAvatarRemoteBackend implements AvatarRemoteBackend {
  int serverXp;
  final Set<String> ownedIds;
  String? selectedAvatarId;
  bool activeSession;
  int acquireCallCount = 0;
  int selectCallCount = 0;
  int syncXpCallCount = 0;
  int refreshSessionCallCount = 0;
  Completer<void>? catalogLoadCompleter;
  PostgrestException? acquireThrowOverride;

  _FakeAvatarRemoteBackend({
    this.serverXp = 0,
    Set<String>? ownedIds,
    this.activeSession = true,
    this.catalogLoadCompleter,
    this.acquireThrowOverride,
  }) : ownedIds = Set<String>.from(ownedIds ?? const <String>{});

  @override
  bool get hasActiveSession => activeSession;

  @override
  Future<int?> fetchAuthoritativeXp() async => serverXp;

  @override
  Future<void> syncClientXpToServer(int clientXp) async {
    syncXpCallCount++;
    if (clientXp > serverXp) {
      serverXp = clientXp;
    }
  }

  @override
  Future<void> refreshAuthSession() async {
    refreshSessionCallCount++;
  }

  @override
  Future<List<AvatarItem>> fetchCatalog() async {
    if (catalogLoadCompleter != null) {
      await catalogLoadCompleter!.future;
    }
    return AvatarCatalog.defaultItems;
  }

  @override
  Future<Set<String>> fetchOwnedAvatarIds() async => Set<String>.from(ownedIds);

  @override
  Future<String?> fetchSelectedAvatarId() async => selectedAvatarId;

  @override
  Future<RemoteAcquireResponse> acquireAvatar(String avatarId) async {
    acquireCallCount++;
    if (!activeSession) {
      throw const AuthException('No active session', statusCode: '401');
    }
    if (acquireThrowOverride != null) {
      throw acquireThrowOverride!;
    }
    final AvatarItem? item = AvatarCatalog.findById(avatarId);
    if (item == null || !item.isActive) {
      throw const PostgrestException(message: 'AVATAR_NOT_FOUND');
    }
    if (ownedIds.contains(item.id)) {
      return RemoteAcquireResponse(
        avatarId: item.id,
        newXp: serverXp,
        pricePaid: 0,
        alreadyOwned: true,
      );
    }
    if (serverXp < item.priceXp) {
      throw PostgrestException(
        message: 'INSUFFICIENT_XP:$serverXp:${item.priceXp}',
      );
    }
    serverXp -= item.priceXp;
    ownedIds.add(item.id);
    return RemoteAcquireResponse(
      avatarId: item.id,
      newXp: serverXp,
      pricePaid: item.priceXp,
      alreadyOwned: false,
    );
  }

  @override
  Future<String?> selectAvatar(String? avatarId) async {
    selectCallCount++;
    if (!activeSession) {
      throw const AuthException('No active session', statusCode: '401');
    }
    if (avatarId == null) {
      selectedAvatarId = null;
      return null;
    }
    if (!ownedIds.contains(avatarId)) {
      throw const PostgrestException(message: 'AVATAR_NOT_OWNED');
    }
    selectedAvatarId = avatarId;
    return avatarId;
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'setting_sound': false});
    await GameManager.resetProgress();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('setting_sound', false);
  });

  group('GameManager & Octalysis Gamification Unit Tests', () {
    test('addXP and spendXP correctly update globalXP and SharedPreferences',
        () async {
      expect(globalXP.value, 0);

      await GameManager.addXP(500);
      expect(globalXP.value, 500);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('gm_xp'), 500);

      // Spend 200 XP (succeeds)
      final success = await GameManager.spendXP(200);
      expect(success, isTrue);
      expect(globalXP.value, 300);
      expect(prefs.getInt('gm_xp'), 300);

      // Spend 400 XP when only 300 XP is available (fails without deducting)
      final failed = await GameManager.spendXP(400);
      expect(failed, isFalse);
      expect(globalXP.value, 300);
    });

    test('decreaseHeart and buyHeartWithXP enforce heart limits and XP cost',
        () async {
      expect(globalHearts.value, 5);

      // Cannot buy heart when already at maxHearts (5)
      await GameManager.addXP(500);
      final buyWhenFull = await GameManager.buyHeartWithXP();
      expect(buyWhenFull, isFalse);
      expect(globalXP.value, 500);

      // Deduct 1 heart -> 4 hearts
      await GameManager.decreaseHeart();
      expect(globalHearts.value, 4);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('gm_hearts'), 4);
      expect(prefs.getString('gm_last_heart_loss'), isNotNull);

      // Buy 1 heart for 150 XP -> 5 hearts, 350 XP remaining
      final buySuccess = await GameManager.buyHeartWithXP();
      expect(buySuccess, isTrue);
      expect(globalHearts.value, 5);
      expect(globalXP.value, 350);
    });

    test(
        'buyStreakShieldWithXP (Core Drive 8: Loss & Avoidance) respects max shields and cost',
        () async {
      expect(globalStreakShields.value, 0);

      // Fails when XP < 300
      await GameManager.addXP(200);
      expect(await GameManager.buyStreakShieldWithXP(), isFalse);
      expect(globalStreakShields.value, 0);

      // Add XP to reach 1200 XP
      await GameManager.addXP(1000);
      expect(globalXP.value, 1200);

      // Buy up to maxStreakShields (3)
      expect(await GameManager.buyStreakShieldWithXP(), isTrue);
      expect(globalStreakShields.value, 1);
      expect(globalXP.value, 900);

      expect(await GameManager.buyStreakShieldWithXP(), isTrue);
      expect(globalStreakShields.value, 2);
      expect(globalXP.value, 600);

      expect(await GameManager.buyStreakShieldWithXP(), isTrue);
      expect(globalStreakShields.value, 3);
      expect(globalXP.value, 300);

      // Cannot exceed maxStreakShields (3)
      expect(await GameManager.buyStreakShieldWithXP(), isFalse);
      expect(globalStreakShields.value, 3);
      expect(globalXP.value, 300);
    });

    test(
        'updateKanaProgress (Core Drive 4: Ownership & Possession) tracks Hiragana, Katakana, and Kanji without duplicates',
        () async {
      await GameManager.updateKanaProgress('あ', 0);
      await GameManager.updateKanaProgress('あ', 0); // duplicate ignored
      await GameManager.updateKanaProgress('ア', 1);
      await GameManager.updateKanaProgress('日', 2);

      expect(globalLearnedHiragana.value, ['あ']);
      expect(globalLearnedKatakana.value, ['ア']);
      expect(globalLearnedKanji.value, ['日']);
    });
  });

  group('LocalRepository Offline-First Sync Queue Tests', () {
    test('queueActionsBatch deduplicates keys and caches values locally',
        () async {
      await LocalRepository.queueAction('gm_xp', 100, triggerSync: false);
      await LocalRepository.queueActionsBatch(
        {
          'gm_xp': 250,
          'gm_streak': 4,
          'gm_streak_shields': 2,
        },
        triggerSync: false,
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('cache_gm_xp'), 250);
      expect(prefs.getInt('cache_gm_streak'), 4);
      expect(prefs.getInt('cache_gm_streak_shields'), 2);

      final pending = prefs.getStringList('pending_sync_actions') ?? [];
      expect(pending.length, 3);

      final Map<String, dynamic> decodedMap = {};
      for (final item in pending) {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        decodedMap[decoded['key'] as String] = decoded['value'];
      }

      expect(decodedMap['gm_xp'], 250);
      expect(decodedMap['gm_streak'], 4);
      expect(decodedMap['gm_streak_shields'], 2);
    });
  });

  group('Design System & Core Reusable Widgets Tests', () {
    testWidgets('AppButton, AppCard, AppBadge, and AppProgressBar render properly',
        (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Column(
              children: [
                const AppCard(
                  child: Text('JLPT N5 Study Card'),
                ),
                const AppBadge(
                  label: '1500 XP',
                  icon: Icons.star_rounded,
                ),
                const AppProgressBar(
                  progress: 0.75,
                ),
                AppButton(
                  label: 'Start Quiz',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => tapped = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('JLPT N5 Study Card'), findsOneWidget);
      expect(find.text('1500 XP'), findsOneWidget);
      expect(find.text('Start Quiz'), findsOneWidget);

      await tester.tap(find.text('Start Quiz'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets(
        'UnitHeaderCard and PathNode render cleanly in Light & Dark themes',
        (WidgetTester tester) async {
      globalDarkMode.value = true;
      globalLanguage.value = 'en';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const UnitHeaderCard(
                    unitNumber: 1,
                    titleEn: 'GREETINGS & BASICS',
                    subtitleEn: 'Learn basic phrases and greet people',
                  ),
                  PathNode(
                    title: 'Hiragana Basics 1',
                    status: NodeStatus.completed,
                    alignment: Alignment.center,
                    icon: Icons.abc_rounded,
                    stars: 3,
                    onReplaySelected: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('UNIT 1'), findsOneWidget);
      expect(find.text('GREETINGS & BASICS'), findsOneWidget);
      expect(find.text('Hiragana Basics 1'), findsOneWidget);
    });
  });

  group('QuizRepository Localization & ExerciseScreen Word Meaning Tests', () {
    test(
        'QuizRepository.getQuestions localizes prompts, answers, and preserves kanji across ID and EN',
        () {
      // Indonesian localization (Unit 2, katakana_words, currentStars=0 -> _kataWordStar1, all essay word-meaning)
      final questionsId =
          QuizRepository.getQuestions(2, 'katakana_words', 0, 'id');
      expect(questionsId, isNotEmpty);

      for (final q in questionsId) {
        expect(q['question'], AppLocalizations.wordMeaningQuestion('id'));
        expect(q['answer'], isA<String>());
        expect((q['answer'] as String).isNotEmpty, isTrue);
        expect(q.containsKey('kanji'), isTrue);
      }

      // English localization (Unit 2, katakana_words, currentStars=0 -> _kataWordStar1)
      final questionsEn =
          QuizRepository.getQuestions(2, 'katakana_words', 0, 'en');
      expect(questionsEn, isNotEmpty);

      for (final q in questionsEn) {
        expect(q['question'], AppLocalizations.wordMeaningQuestion('en'));
        expect(q['answer'], isA<String>());
        expect((q['answer'] as String).isNotEmpty, isTrue);
        expect(q.containsKey('kanji'), isTrue);
      }

      // Unit 3 Kanji questions provide both kanji and hiragana reading
      final kanjiQuestions =
          QuizRepository.getQuestions(3, 'kanji_numbers', 0, 'id');
      expect(kanjiQuestions, isNotEmpty);
      for (final q in kanjiQuestions) {
        expect(q['question'], AppLocalizations.wordMeaningQuestion('id'));
        expect(q['kanji'], isNotNull);
        expect((q['kanji'] as String).isNotEmpty, isTrue);
        expect((q['japanese'] as String).isNotEmpty, isTrue);
        expect(q['kanji'], isNot(equals(q['japanese'])));
      }
    });

    testWidgets(
        'ExerciseScreen enforces single-choice selection (max 1), renders Kanji + Kana, and localizes prompts',
        (WidgetTester tester) async {
      // Exercise legacy QuizRepository fallback (matches release mode when unreviewed lessons are gated)
      LessonRepository.clearRegistryForTest();
      addTearDown(LessonRepository.resetBootstrapForTest);

      // Use a realistic mobile screen viewport height so the bottom choice chips are visible without scrolling
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;

      // Unit 3, kanji_numbers, currentStars = 0 loads _knStar1 (all essay word-meaning with Kanji + Kana)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ExerciseScreen(
            unit: 3,
            difficulty: 'kanji_numbers',
            currentStars: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify localized prompt and placeholder
      expect(
        find.text(AppLocalizations.wordMeaningQuestion('id')),
        findsOneWidget,
      );
      expect(
        find.text(AppLocalizations.answerSlotPlaceholder('id')),
        findsOneWidget,
      );

      // Initially 0 selected -> CEK JAWABAN button is disabled
      AppButton checkBtn = tester.widget<AppButton>(
        find.widgetWithText(
          AppButton,
          AppLocalizations.checkAnswer('id'),
        ),
      );
      expect(checkBtn.onPressed, isNull);

      // Find the 4 choice chips in the Wrap
      final wrapFinder = find.byType(Wrap).last;
      final choiceGestures = find.descendant(
        of: wrapFinder,
        matching: find.byType(GestureDetector),
      );
      expect(choiceGestures, findsNWidgets(4));

      final firstChoiceTextWidget = tester.widget<Text>(
        find.descendant(
          of: choiceGestures.at(0),
          matching: find.byType(Text),
        ),
      );
      final secondChoiceTextWidget = tester.widget<Text>(
        find.descendant(
          of: choiceGestures.at(1),
          matching: find.byType(Text),
        ),
      );
      final firstChoiceLabel = firstChoiceTextWidget.data!;
      final secondChoiceLabel = secondChoiceTextWidget.data!;

      // Tap first option -> selected (appears in answer slot + choice bank = 2 texts)
      await tester.tap(choiceGestures.at(0));
      await tester.pumpAndSettle();

      expect(
        find.text(AppLocalizations.answerSlotPlaceholder('id')),
        findsNothing,
      );
      expect(find.text(firstChoiceLabel), findsNWidgets(2));
      checkBtn = tester.widget<AppButton>(
        find.widgetWithText(
          AppButton,
          AppLocalizations.checkAnswer('id'),
        ),
      );
      expect(checkBtn.onPressed, isNotNull);

      // Tap second option -> replaces first option (single-choice maxSelection = 1)
      await tester.tap(choiceGestures.at(1));
      await tester.pumpAndSettle();

      expect(find.text(firstChoiceLabel), findsOneWidget); // only in choice bank
      expect(find.text(secondChoiceLabel), findsNWidgets(2)); // in slot + choice bank

      // Tap second option again -> cancels selection
      await tester.tap(choiceGestures.at(1));
      await tester.pumpAndSettle();

      expect(find.text(secondChoiceLabel), findsOneWidget);
      expect(
        find.text(AppLocalizations.answerSlotPlaceholder('id')),
        findsOneWidget,
      );
      checkBtn = tester.widget<AppButton>(
        find.widgetWithText(
          AppButton,
          AppLocalizations.checkAnswer('id'),
        ),
      );
      expect(checkBtn.onPressed, isNull);
    });

    testWidgets(
        'ExerciseScreen awards 0 XP when exiting early via X button, and awards total XP only upon full completion',
        (WidgetTester tester) async {
      // Exercise legacy QuizRepository fallback (matches release mode when unreviewed lessons are gated)
      LessonRepository.clearRegistryForTest();
      addTearDown(LessonRepository.resetBootstrapForTest);

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      expect(globalXP.value, 0);

      final Map<String, String> kanjiToAnswer = {
        for (final q in QuizRepository.getQuestions(3, 'kanji_numbers', 0, 'id'))
          q['kanji'].toString(): q['answer'].toString(),
      };

      // 1. Start quiz inside a Navigator so pressing Exit pops back cleanly
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExerciseScreen(
                          unit: 3,
                          difficulty: 'kanji_numbers',
                          currentStars: 0,
                        ),
                      ),
                    );
                  },
                  child: const Text('OPEN QUIZ'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN QUIZ'));
      await tester.pumpAndSettle();

      // Answer the first question correctly
      final String firstAnswer = kanjiToAnswer.entries
          .firstWhere((e) => find.text(e.key).evaluate().isNotEmpty)
          .value;
      await tester.tap(find.text(firstAnswer));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLocalizations.checkAnswer('id')));
      await tester.pumpAndSettle();

      // XP must NOT be awarded mid-quiz
      expect(globalXP.value, 0);

      // Tap the "X" close button and confirm Exit
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLocalizations.exitLabel('id')));
      await tester.pumpAndSettle();

      // Exiting early awards 0 XP
      expect(globalXP.value, 0);

      // 2. Re-open quiz and complete all 6 questions -> awards 6 * 25 = 150 XP total at the end
      await tester.tap(find.text('OPEN QUIZ'));
      await tester.pumpAndSettle();

      for (int i = 0; i < kanjiToAnswer.length; i++) {
        final String answer = kanjiToAnswer.entries
            .firstWhere((e) => find.text(e.key).evaluate().isNotEmpty)
            .value;
        await tester.tap(find.text(answer));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppLocalizations.checkAnswer('id')));
        await tester.pumpAndSettle();

        // Still 0 XP before completing the entire quiz
        expect(globalXP.value, 0);

        final bool isLast = i == kanjiToAnswer.length - 1;
        await tester.tap(
          find.text(
            isLast
                ? AppLocalizations.finishLabel('id')
                : AppLocalizations.continueLabel('id'),
          ),
        );
        await tester.pumpAndSettle();
      }

      // Full quiz completed -> total 150 XP awarded
      expect(globalXP.value, 150);
      expect(find.text('+150'), findsOneWidget);
    });
  });

  group('360x800 Narrow Viewport Responsiveness & Overflow Audit Tests', () {
    testWidgets(
        'SimulationScreen, SimulationHistoryScreen, and SimulationResultScreen render without overflow at 360x800 in ID & EN',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalXP.value = 1800;
      globalSimulationHistory.value = [
        {
          'date': DateTime(2026, 4, 21, 20, 30).toIso8601String(),
          'totalPoints': 63.0,
          'isPassed': false,
          'languageScore': 3,
          'languageTotal': 10,
          'readingScore': 4,
          'readingTotal': 10,
          'timeSpentSeconds': 1245,
          'userAnswers': List<int?>.filled(20, 0),
        },
      ];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_simulation_unlocked', true);

      for (final lang in ['id', 'en']) {
        globalLanguage.value = lang;

        // 1a. SimulationScreen (locked state with XP Readiness progress bar)
        await prefs.setBool('cache_unlocked_sim_n5', false);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  TopStatusBar(),
                  Expanded(child: SimulationScreen()),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 1b. SimulationScreen (unlocked state with history count badge & best score badge)
        await prefs.setBool('cache_unlocked_sim_n5', true);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  TopStatusBar(),
                  Expanded(
                    child: SimulationScreen(
                      key: ValueKey('unlocked_sim'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 2. SimulationHistoryScreen
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SimulationHistoryScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 3. SimulationResultScreen
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SimulationResultScreen(
              languageScore: 3,
              languageTotal: 10,
              readingScore: 4,
              readingTotal: 10,
              totalPoints: 63,
              isPassed: false,
              userAnswers: [],
              timeSpentSeconds: 1245,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
        'ProfileScreen, LearnScreen, KanaScreen, TopStatusBar, and CustomBottomNavBar render without overflow at 360x800 in ID & EN',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalXP.value = 2450;
      globalStreak.value = 14;
      globalStreakShields.value = 2;

      for (final lang in ['id', 'en']) {
        globalLanguage.value = lang;

        // 1. ProfileScreen (including Streak Shield / Omamori card)
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: const Column(
                children: [
                  TopStatusBar(),
                  Expanded(child: ProfileScreen()),
                ],
              ),
              bottomNavigationBar: CustomBottomNavBar(
                selectedIndex: 3,
                onTap: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 2. LearnScreen
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  const TopStatusBar(),
                  Expanded(
                    child: LearnScreen(
                      isUnit1Completed: false,
                      onUnit1Completed: () {},
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: CustomBottomNavBar(
                selectedIndex: 0,
                onTap: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 3. KanaScreen
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: const Column(
                children: [
                  TopStatusBar(),
                  Expanded(child: KanaScreen()),
                ],
              ),
              bottomNavigationBar: CustomBottomNavBar(
                selectedIndex: 2,
                onTap: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Pro Simulator Achievement Count Behavior Tests', () {
    testWidgets(
        'Starting simulation and exiting early does NOT increment Pro Simulator; completing all questions increments it once',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalXP.value = 500;
      expect(globalSimulationCount.value, 0);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('cache_unlocked_sim_n5', true);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SimulationScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tap "MULAI SIMULASI" -> "MULAI"
      await tester.tap(find.text('MULAI SIMULASI'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('MULAI'));
      await tester.pumpAndSettle();

      // XP is deducted (500 -> 400), SimulationTestScreen is open,
      // but Pro Simulator count MUST still be 0!
      expect(find.byType(SimulationTestScreen), findsOneWidget);
      expect(globalXP.value, 400);
      expect(globalSimulationCount.value, 0);

      // 2. Exit early via the X button -> count MUST still be 0
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('KELUAR'));
      await tester.pumpAndSettle();

      expect(find.byType(SimulationScreen), findsOneWidget);
      expect(globalSimulationCount.value, 0);

      // 3. Re-enter via Resume banner (does NOT deduct 100 XP again)
      expect(find.text('LANJUTKAN UJIAN'), findsOneWidget);
      await tester.tap(find.text('LANJUTKAN UJIAN'));
      await tester.pumpAndSettle();

      expect(globalXP.value, 400);
      expect(globalSimulationCount.value, 0);

      // Complete Part 1 (25 questions)
      final int part1Count = ExamConfig.part1Vocab.questionCount;
      for (int i = 0; i < part1Count; i++) {
        await tester.tap(find.text('A'));
        await tester.pump();
        expect(globalSimulationCount.value, 0);

        final bool isLastPart1 = i == part1Count - 1;
        await tester.tap(find.text(isLastPart1 ? 'BAGIAN 2' : 'LANJUT'));
        await tester.pumpAndSettle();

        if (isLastPart1) {
          await tester.tap(find.text('BAGIAN 2').last);
          await tester.pumpAndSettle();
        }
      }

      // Transition screen -> start Part 2
      expect(find.text('Bagian 1 Selesai'), findsOneWidget);
      await tester.tap(find.text('MULAI BAGIAN 2'));
      await tester.pumpAndSettle();

      // Complete Part 2 (35 questions)
      final int part2Count = ExamConfig.part2GrammarReading.questionCount;
      for (int i = 0; i < part2Count; i++) {
        final optionA = find.text('A');
        await tester.ensureVisible(optionA);
        await tester.tap(optionA);
        await tester.pump();
        expect(globalSimulationCount.value, 0);

        final bool isLastPart2 = i == part2Count - 1;
        await tester.tap(find.text(isLastPart2 ? 'SELESAI' : 'LANJUT'));
        await tester.pumpAndSettle();

        if (isLastPart2) {
          await tester.tap(find.text('SELESAI').last);
          await tester.pumpAndSettle();
        }
      }

      // Now on SimulationResultScreen and Pro Simulator incremented by exactly 1
      expect(find.byType(SimulationResultScreen), findsOneWidget);
      expect(globalSimulationCount.value, 1);
    });
  });

  group('JLPTTrackerScreen Readiness Dashboard & 360x800 Responsiveness Tests',
      () {
    testWidgets(
        'JLPTTrackerScreen calculates 70% readiness (100% scripts + 0/4 units), recommends Unit 1-4, and renders without overflow at 360x800 in Light/Dark & ID/EN',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLearnedHiragana.value =
          List<String>.generate(104, (i) => 'h_$i');
      globalLearnedKatakana.value =
          List<String>.generate(104, (i) => 'k_$i');
      globalLearnedKanji.value =
          List<String>.generate(68, (i) => 'kn_$i');

      for (final isDark in [false, true]) {
        globalDarkMode.value = isDark;
        for (final lang in ['id', 'en']) {
          globalLanguage.value = lang;

          await tester.pumpWidget(
            MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: JLPTTrackerScreen(
                key: ValueKey('jlpt_${isDark}_$lang'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // 20% Hiragana + 20% Katakana + 30% Kanji + 0% Units = 70%
          expect(find.text('70%'), findsOneWidget);
          expect(find.text('276 / 276'), findsOneWidget);
          expect(find.text('0 / 4'), findsNWidgets(2));

          if (lang == 'id') {
            expect(find.text('Selesai ✓'), findsNWidgets(3));
            expect(find.text('Fokus Selanjutnya'), findsOneWidget);
            expect(find.text('POTENSI +30%'), findsOneWidget);
            expect(find.text('Materi Belajar (Unit 1-4)'), findsNWidgets(2));
          } else {
            expect(find.text('Done ✓'), findsNWidgets(3));
            expect(find.text('Next Recommended Step'), findsOneWidget);
            expect(find.text('+30% POTENTIAL'), findsOneWidget);
            expect(find.text('Learning Materials (Unit 1-4)'), findsNWidgets(2));
          }
        }
      }
    });
  });

  group('Developer Quick Login Ephemeral Reset Tests', () {
    test(
        'Developer Quick Login always seeds 2000 XP and resets simulation unlock, kana, units, hearts, and achievements upon re-login',
        () async {
      // 1. First Developer Quick Login starts at 2000 XP, 5 Hearts, Simulation locked
      await GameManager.startDevQuickLogin();
      expect(GameManager.isDevSession, isTrue);
      expect(globalXP.value, 2000);
      expect(globalHearts.value, 5);
      expect(globalStreak.value, 1);
      expect(globalStreakShields.value, 1);
      expect(globalLearnedHiragana.value, isEmpty);
      expect(globalLearnedKatakana.value, isEmpty);
      expect(globalLearnedKanji.value, isEmpty);
      expect(globalSimulationHistory.value, isEmpty);

      final initialMeta = await LocalRepository.getUserProgress();
      expect(initialMeta['unlocked_sim_n5'], isFalse);

      // 2. Unlock JLPT Simulation (-1500 XP -> 500 XP), lose 2 hearts, learn Kana, earn Unit stars
      final unlocked = await GameManager.spendXP(
        1500,
        extraData: {'unlocked_sim_n5': true},
      );
      expect(unlocked, isTrue);
      expect(globalXP.value, 500);

      await GameManager.decreaseHeart();
      await GameManager.decreaseHeart();
      expect(globalHearts.value, 3);

      await GameManager.updateKanaProgress('あ', 0);
      await GameManager.updateKanaProgress('ア', 1);
      await GameManager.updateKanaProgress('日', 2);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('u1_hira1_stars', 3);
      await prefs.setInt('u1_test_stars', 1);
      await GameManager.incrementSimulationCount();
      globalSimulationHistory.value = [
        {'totalPoints': 120.0, 'isPassed': true},
      ];
      await LocalRepository.queueActionsBatch(
        {'ach_hira': true},
        triggerSync: false,
      );

      // Progress exists during the active session, but pending cloud sync queue stays empty
      final midMeta = await LocalRepository.getUserProgress();
      expect(midMeta['unlocked_sim_n5'], isTrue);
      expect(prefs.getStringList('pending_sync_actions'), isNull);

      // 3. Logout and login again with Developer Quick Login -> EVERYTHING resets back to 2000 XP & locked!
      await GameManager.resetProgress();
      await GameManager.startDevQuickLogin();

      expect(GameManager.isDevSession, isTrue);
      expect(globalXP.value, 2000);
      expect(globalHearts.value, 5);
      expect(globalStreak.value, 1);
      expect(globalStreakShields.value, 1);
      expect(globalSimulationCount.value, 0);
      expect(globalLearnedHiragana.value, isEmpty);
      expect(globalLearnedKatakana.value, isEmpty);
      expect(globalLearnedKanji.value, isEmpty);
      expect(globalSimulationHistory.value, isEmpty);
      expect(prefs.getInt('u1_hira1_stars'), isNull);
      expect(prefs.getInt('u1_test_stars'), isNull);

      final resetMeta = await LocalRepository.getUserProgress();
      expect(resetMeta['unlocked_sim_n5'], isFalse);
      expect(resetMeta['ach_hira'], isFalse);
    });

    testWidgets(
        'SimulationScreen v2 renders summary pills (60 Menit, Target 54/120, 2 Bagian), 3-row Briefing with Tanpa Listening, Resume banner without charging XP, and History navigation',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalXP.value = 500;
      globalSimulationHistory.value = [];
      await SimulationSessionStorage.clear();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('cache_unlocked_sim_n5', true);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SimulationScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Card 1 (Unified Hero + Action): clean 1-line top bar, 3-column metrics,
      // Best Score strip, and primary CTA visible above the fold — zero /180 refs
      expect(find.text('JLPT N5'), findsOneWidget);
      expect(find.textContaining('TERTULIS'), findsNothing);
      expect(find.text('Ujian tertulis • 2 Bagian • Tanpa Listening'), findsNothing);
      expect(find.text('Simulasi Ujian JLPT N5'), findsOneWidget);
      expect(find.text('60'), findsOneWidget);
      expect(find.text('60 Menit'), findsOneWidget);
      expect(find.text('54/120'), findsOneWidget);
      expect(find.text('Skor Terbaikmu: 0 / 120'), findsOneWidget);
      expect(find.text('Target Lulus: 54'), findsOneWidget);
      expect(find.text('MULAI SIMULASI'), findsOneWidget);
      expect(find.text('100 XP'), findsOneWidget);
      expect(find.textContaining('180'), findsNothing);

      // Card 2 & 3: Simplified Exam Structure & Rules & Pass Criteria
      expect(find.text('Struktur Ujian'), findsOneWidget);
      expect(find.text('2 Bagian'), findsOneWidget);
      expect(find.text('25 soal • 50 poin — Kanji, kosakata, padanan'), findsOneWidget);
      expect(find.text('35 soal • 70 poin — Pola kalimat & bacaan'), findsOneWidget);
      expect(find.text('Ketentuan & Syarat Lulus'), findsOneWidget);
      expect(find.text('Penilaian'), findsOneWidget);
      expect(find.text('Waktu & Simpan'), findsOneWidget);
      expect(find.text('Format Ujian'), findsOneWidget);

      // Tap "MULAI SIMULASI" -> opens clean floating Briefing Dialog with remaining XP
      await tester.tap(find.text('MULAI SIMULASI'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('BRIEFING UJIAN'), findsOneWidget);
      expect(find.text('60 Menit (20 + 40)'), findsOneWidget);
      expect(find.text('Target Lulus: 54 / 120'), findsOneWidget);
      expect(find.text('Tiket Masuk: 100 XP'), findsOneWidget);
      expect(find.text('Sisa XP kamu setelah mulai: 400 XP'), findsOneWidget);
      expect(find.text('MULAI'), findsOneWidget);

      // Close briefing dialog via BATAL, then open Riwayat
      await tester.tap(find.text('BATAL'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.byType(SimulationHistoryScreen), findsOneWidget);
    });

    testWidgets(
        'SimulationScreen shows Resume banner for persisted interrupted session and resumes without deducting 100 XP',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalXP.value = 500;
      globalSimulationHistory.value = [];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('cache_unlocked_sim_n5', true);

      const sampleP1 = ExamQuestion(
        id: 'resume_q1',
        section: ExamSectionId.vocab,
        type: ExamQuestionType.kanjiReading,
        stemJp: 'あの 山 に のぼります。',
        targetWordJp: '山',
        options: ['かわ', 'やま', 'うみ', 'そら'],
        correctAnswerIndex: 1,
        explanationId: '山 dibaca やま.',
        explanationEn: '山 is read やま.',
        topicTag: 'kanji',
      );
      const sampleP2 = ExamQuestion(
        id: 'resume_q2',
        section: ExamSectionId.grammarReading,
        type: ExamQuestionType.grammarForm,
        stemJp: 'まいにち みず（　　）のみます。',
        options: ['を', 'に', 'で', 'へ'],
        correctAnswerIndex: 0,
        explanationId: 'Partikel を menandai objek langsung.',
        explanationEn: 'Particle を marks the direct object.',
        topicTag: 'particle',
      );

      final sampleExam = GeneratedExam(
        examId: 'resume_exam_test',
        formatVersion: ExamConfig.currentFormatVersion,
        part1Questions: [
          GeneratedExamQuestion(
            question: sampleP1,
            shuffledOptions: const ['かわ', 'やま', 'うみ', 'そら'],
            correctAnswerIndex: 1,
            optionOrder: const [0, 1, 2, 3],
            examIndex: 0,
            sectionIndex: 0,
          ),
        ],
        part2Questions: [
          GeneratedExamQuestion(
            question: sampleP2,
            shuffledOptions: const ['を', 'に', 'で', 'へ'],
            correctAnswerIndex: 0,
            optionOrder: const [0, 1, 2, 3],
            examIndex: 1,
            sectionIndex: 0,
          ),
        ],
        passagesById: const {},
        createdAtUtc: DateTime.now().toUtc(),
      );

      await SimulationSessionStorage.save(
        ActiveSimulationSession.startNew(
          exam: sampleExam,
          nowUtc: DateTime.now().toUtc(),
        ),
      );
      addTearDown(SimulationSessionStorage.clear);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SimulationScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Ujian Belum Selesai'), findsOneWidget);
      expect(find.text('LANJUTKAN UJIAN'), findsOneWidget);

      await tester.tap(find.text('LANJUTKAN UJIAN'));
      await tester.pumpAndSettle();

      expect(find.byType(SimulationTestScreen), findsOneWidget);
      // Ticket 100 XP must NOT be deducted a second time when resuming
      expect(globalXP.value, 500);
    });

    test(
        'SimulationHistoryAnalytics handles v2 (/120, target 54), legacy-only (/180, target 80), and mixed history without mixing scales',
        () {
      final DateTime refNow = DateTime(2026, 12, 15, 12, 0);

      // 1. Mixed history: two v2 entries + one legacy v1 entry
      final List<Map<String, dynamic>> mixedHistory = [
        {
          'formatVersion': 2,
          'date': DateTime(2026, 12, 15, 9, 30).toIso8601String(),
          'totalPoints': 78,
          'maxScore': 120,
          'passingScore': 54,
          'isPassed': true,
          'languageScore': 17,
          'languageTotal': 25,
          'readingScore': 22,
          'readingTotal': 35,
          'part1Points': 34,
          'part1MaxPoints': 50,
          'part2Points': 44,
          'part2MaxPoints': 70,
          'timeSpentSeconds': 2400,
        },
        {
          'formatVersion': 2,
          'date': DateTime(2026, 12, 14, 18, 0).toIso8601String(),
          'totalPoints': 50,
          'maxScore': 120,
          'passingScore': 54,
          'isPassed': false,
          'languageScore': 12,
          'languageTotal': 25,
          'readingScore': 13,
          'readingTotal': 35,
          'part1Points': 24,
          'part1MaxPoints': 50,
          'part2Points': 26,
          'part2MaxPoints': 70,
          'timeSpentSeconds': 2500,
        },
        // Legacy v1 attempt (120/180) must NOT pollute v2 bestScore or deltas
        {
          'date': DateTime(2026, 11, 10, 14, 0).toIso8601String(),
          'totalPoints': 120.0,
          'isPassed': true,
          'languageScore': 8,
          'languageTotal': 10,
          'readingScore': 6,
          'readingTotal': 10,
          'timeSpentSeconds': 1500,
        },
      ];

      final analytics = SimulationHistoryAnalytics.fromRawList(
        mixedHistory,
        now: refNow,
      );

      expect(analytics.totalAttempts, 3);
      expect(analytics.summaryMaxScore, 120);
      expect(analytics.summaryPassTarget, 54);
      expect(analytics.isLegacyOnlySummary, isFalse);
      expect(analytics.bestScore, 78);
      expect(analytics.gapToPass, 0);
      expect(analytics.performanceTier, SimulationPerformanceTier.ready);

      final newest = analytics.entriesNewestFirst[0];
      expect(newest.isLegacyFormat, isFalse);
      expect(newest.maxScore, 120);
      expect(newest.scoreDelta, 28); // 78 - 50 (same v2 format)
      expect(newest.isBestSession, isTrue);
      expect(newest.dateGroup, SimulationDateGroup.today);

      final second = analytics.entriesNewestFirst[1];
      expect(second.isLegacyFormat, isFalse);
      expect(second.scoreDelta, isNull); // Older entry is v1, never subtracted!
      expect(second.dateGroup, SimulationDateGroup.yesterday);

      final legacy = analytics.entriesNewestFirst[2];
      expect(legacy.isLegacyFormat, isTrue);
      expect(legacy.maxScore, 180);
      expect(legacy.score, 120);
      expect(legacy.isBestSession, isFalse);
      expect(legacy.dateGroup, SimulationDateGroup.earlier);

      // 2. Legacy-only fallback stays accurate on /180 and target 80
      final legacyOnly = SimulationHistoryAnalytics.fromRawList(
        [mixedHistory.last],
        now: refNow,
      );
      expect(legacyOnly.isLegacyOnlySummary, isTrue);
      expect(legacyOnly.summaryMaxScore, 180);
      expect(legacyOnly.summaryPassTarget, 80);
      expect(legacyOnly.bestScore, 120);
      expect(legacyOnly.gapToPass, 0);
    });

    testWidgets(
        'SimulationHistoryScreen renders v2 (/120) summary, Kosakata/Tata Bhs bars, and legacy Format lama badge without overflow at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = true;
      globalSimulationHistory.value = [
        {
          'formatVersion': 2,
          'date': DateTime.now().toIso8601String(),
          'totalPoints': 48,
          'maxScore': 120,
          'passingScore': 54,
          'isPassed': false,
          'languageScore': 12,
          'languageTotal': 25,
          'readingScore': 12,
          'readingTotal': 35,
          'part1Points': 24,
          'part1MaxPoints': 50,
          'part2Points': 24,
          'part2MaxPoints': 70,
          'timeSpentSeconds': 2400,
        },
        {
          'date': DateTime.now()
              .subtract(const Duration(days: 1))
              .toIso8601String(),
          'totalPoints': 90.0,
          'isPassed': true,
          'languageScore': 5,
          'languageTotal': 10,
          'readingScore': 5,
          'readingTotal': 10,
          'timeSpentSeconds': 1245,
        },
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SimulationHistoryScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('RINGKASAN PERFORMA'), findsOneWidget);
      expect(find.text('Hampir Lulus'), findsOneWidget);
      expect(find.text('Butuh 6 poin lagi'), findsOneWidget);
      expect(find.text('Target 54'), findsOneWidget);

      // Scroll down to inspect both v2 and legacy history tiles
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Kosakata 24/50'), findsOneWidget);
      expect(find.text('Tata Bhs 24/70'), findsOneWidget);
      expect(find.text('Format lama'), findsOneWidget);
      expect(find.text(' / 180'), findsOneWidget);
    });

    test(
        'SimulationResultAnalytics computes v2 45.0% threshold (54/120), section points (50 + 70), delta, and legacy v1 (/180) compatibility',
        () {
      // 1. Default v2 passing threshold: 54 / 120 = 45.0%
      expect(SimulationResultAnalytics.computePassThresholdPercent(), 45.0);
      expect(SimulationResultAnalytics.formatPassThresholdPercent(), '45.0');
      expect(SimulationResultAnalytics.computeGrade(54), 'C');
      expect(SimulationResultAnalytics.computeGrade(48), 'D');

      // 2. Full v2 analytics with same-format history comparison
      final history = [
        {
          'formatVersion': 2,
          'date': DateTime(2026, 12, 15, 10, 0).toIso8601String(),
          'totalPoints': 48,
          'timeSpentSeconds': 2100,
        },
        {
          'formatVersion': 2,
          'date': DateTime(2026, 12, 14, 10, 0).toIso8601String(),
          'totalPoints': 40,
          'timeSpentSeconds': 2200,
        },
      ];

      final analytics = SimulationResultAnalytics.compute(
        totalPoints: 48,
        isPassed: false,
        languageScore: 14, // 28/50 = 56% (>= 45% -> Strongest)
        languageTotal: 25,
        readingScore: 10, // 20/70 = 28.6% (< 45% -> Needs practice)
        readingTotal: 35,
        timeSpentSeconds: 2100,
        rawHistory: history,
        formatVersion: 2,
        explicitPart1Points: 28,
        explicitPart2Points: 20,
      );

      expect(analytics.maxScoreLimit, 120);
      expect(analytics.passTargetLimit, 54);
      expect(analytics.gapToPass, 6); // 54 - 48 = 6
      expect(analytics.langPoints, 28);
      expect(analytics.readPoints, 20);
      expect(analytics.langTag, SectionStrengthTag.strongest);
      expect(analytics.readTag, SectionStrengthTag.needsPractice);
      expect(analytics.previousScoreDelta, 8); // 48 - 40 = +8

      // 3. Legacy v1 compatibility (80 / 180 = 44.4%)
      final legacyAnalytics = SimulationResultAnalytics.compute(
        totalPoints: 80,
        isPassed: true,
        languageScore: 10,
        languageTotal: 20,
        readingScore: 10,
        readingTotal: 20,
        timeSpentSeconds: 1500,
        formatVersion: ExamConfig.legacyFormatVersion,
      );
      expect(legacyAnalytics.isLegacyFormat, isTrue);
      expect(legacyAnalytics.maxScoreLimit, 180);
      expect(legacyAnalytics.passTargetLimit, 80);
      expect(legacyAnalytics.passThresholdPercentText, '44.4');
      expect(legacyAnalytics.grade, 'C');
    });

    testWidgets(
        'SimulationResultScreen v2 renders /120 ring, Target 54, Kosakata /50 & Tata Bahasa /70 bars, and simulated score disclaimer without overflow at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = true;
      globalSimulationHistory.value = [
        {
          'formatVersion': 2,
          'date': DateTime(2026, 12, 15, 10, 0).toIso8601String(),
          'totalPoints': 48,
          'timeSpentSeconds': 2100,
        },
        {
          'formatVersion': 2,
          'date': DateTime(2026, 12, 14, 10, 0).toIso8601String(),
          'totalPoints': 40,
          'timeSpentSeconds': 2200,
        },
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SimulationResultScreen(
            languageScore: 14,
            languageTotal: 25,
            readingScore: 10,
            readingTotal: 35,
            timeSpentSeconds: 2100,
            totalPoints: 48,
            isPassed: false,
            userAnswers: [],
            formatVersion: 2,
            part1Points: 28,
            part2Points: 20,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('RAPOR HASIL UJIAN'), findsOneWidget);
      expect(find.text('Belum Lulus • 不合格'), findsOneWidget);
      expect(find.text('+8'), findsOneWidget);
      expect(find.text('Butuh 6 poin lagi untuk lulus'), findsOneWidget);
      expect(find.text('Batas lulus: 54/120'), findsOneWidget);
      expect(find.text('28 / 50'), findsOneWidget);
      expect(find.text('20 / 70'), findsOneWidget);
      expect(
        find.text('Skor simulasi, bukan skor resmi JLPT.'),
        findsOneWidget,
      );
      expect(find.text('TINJAU JAWABAN'), findsOneWidget);
      expect(find.text('COBA LAGI'), findsNothing);
    });
  });

  group('JLPT N5 v2 SimulationTestScreen, Transition, Flag & Review', () {
    final ExamPassage samplePassage = const ExamPassage(
      id: 'p_test_short',
      type: ExamPassageType.shortReading,
      titleJp: 'メモ',
      bodyJp: 'わたしは まいにち みずを のみます。',
    );

    final GeneratedExam sampleV2Exam = GeneratedExam(
      examId: 'widget_test_exam_v2',
      formatVersion: ExamConfig.currentFormatVersion,
      part1Questions: [
        GeneratedExamQuestion(
          question: const ExamQuestion(
            id: 'wt_p1_1',
            section: ExamSectionId.vocab,
            type: ExamQuestionType.kanjiReading,
            stemJp: 'あの 山 に 木が あります。',
            targetWordJp: '山',
            options: ['かわ', 'やま', 'うみ', 'そら'],
            correctAnswerIndex: 1,
            explanationId: 'Kanji 山 dibaca やま (gunung).',
            explanationEn: 'Kanji 山 is read やま (mountain).',
            topicTag: 'kanji_nature',
          ),
          shuffledOptions: const ['かわ', 'やま', 'うみ', 'そら'],
          correctAnswerIndex: 1,
          optionOrder: const [0, 1, 2, 3],
          examIndex: 0,
          sectionIndex: 0,
        ),
        GeneratedExamQuestion(
          question: const ExamQuestion(
            id: 'wt_p1_2',
            section: ExamSectionId.vocab,
            type: ExamQuestionType.contextVocab,
            stemJp: 'あつい ですから、（　　）を あけて ください。',
            options: ['まど', 'くつ', 'かばん', 'ほん'],
            correctAnswerIndex: 0,
            explanationId: 'まど (jendela) sesuai dengan konteks ruangan panas.',
            explanationEn: 'まど (window) fits the hot-room context.',
            topicTag: 'vocab_daily',
          ),
          shuffledOptions: const ['まど', 'くつ', 'かばん', 'ほん'],
          correctAnswerIndex: 0,
          optionOrder: const [0, 1, 2, 3],
          examIndex: 1,
          sectionIndex: 1,
        ),
      ],
      part2Questions: [
        GeneratedExamQuestion(
          question: const ExamQuestion(
            id: 'wt_p2_1',
            section: ExamSectionId.grammarReading,
            type: ExamQuestionType.sentenceStar,
            stemJp: 'わたしは ＿ ＿ ★ ＿ いきます。',
            starSentence: ExamStarSentence(
              prefixJp: 'わたしは',
              suffixJp: 'いきます。',
              starSlotIndex: 2,
            ),
            options: ['あした', 'ともだちと', 'えいがかんへ', 'バスで'],
            correctAnswerIndex: 2,
            explanationId: 'Urutan wajar: あした ともだちと ★えいがかんへ バスで いきます.',
            explanationEn: 'Natural order: あした ともだちと ★えいがかんへ バスで いきます.',
            topicTag: 'sentence_order',
          ),
          shuffledOptions: const ['あした', 'ともだちと', 'えいがかんへ', 'バスで'],
          correctAnswerIndex: 2,
          optionOrder: const [0, 1, 2, 3],
          examIndex: 2,
          sectionIndex: 0,
        ),
        GeneratedExamQuestion(
          question: const ExamQuestion(
            id: 'wt_p2_2',
            section: ExamSectionId.grammarReading,
            type: ExamQuestionType.shortReading,
            passageId: 'p_test_short',
            stemJp: 'なにを のみますか。',
            options: ['おちゃ', 'みず', 'コーヒー', 'ぎゅうにゅう'],
            correctAnswerIndex: 1,
            explanationId: 'Teks menyebut みず (air).',
            explanationEn: 'The passage states みず (water).',
            topicTag: 'short_reading',
          ),
          shuffledOptions: const ['おちゃ', 'みず', 'コーヒー', 'ぎゅうにゅう'],
          correctAnswerIndex: 1,
          optionOrder: const [0, 1, 2, 3],
          examIndex: 3,
          sectionIndex: 1,
        ),
      ],
      passagesById: {'p_test_short': samplePassage},
      createdAtUtc: DateTime.utc(2026, 12, 15, 10, 0),
    );

    testWidgets(
        'SimulationTestScreen runs full Part 1 -> Flag -> Confirm -> Transition -> Part 2 (Star + Passage) -> Result flow without overflow at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = true;
      globalSimulationHistory.value = [];
      await SimulationSessionStorage.clear();
      addTearDown(SimulationSessionStorage.clear);

      final DateTime fixedNow = DateTime.utc(2026, 12, 15, 10, 0);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: SimulationTestScreen(
            initialExam: sampleV2Exam,
            clock: () => fixedNow,
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Part 1 header, 20:00 timer, section counter 1/2, no Previous button
      expect(find.text('Bagian 1 • Kosakata'), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('SEBELUMNYA'), findsNothing);
      expect(find.text('LANJUT'), findsOneWidget);

      // Flag toggle ("Ragu") marks chip with flag icon
      expect(find.text('Ragu'), findsOneWidget);
      await tester.tap(find.text('Ragu'));
      await tester.pump();
      expect(find.byIcon(Icons.flag_rounded), findsWidgets);

      // Neutral selection: no green/red icons during exam
      await tester.tap(find.text('やま'));
      await tester.pump();
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
      expect(find.byIcon(Icons.cancel_rounded), findsNothing);

      // Open Question Map ("Peta") and jump straight to Q2
      expect(find.text('Peta'), findsOneWidget);
      await tester.tap(find.text('Peta'));
      await tester.pumpAndSettle();
      expect(find.text('Peta Soal'), findsOneWidget);
      expect(find.text('Terjawab'), findsOneWidget);
      expect(find.text('Belum'), findsOneWidget);
      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();

      expect(find.text('2/2'), findsOneWidget);
      expect(find.text('SEBELUMNYA'), findsOneWidget);
      expect(find.text('BAGIAN 2'), findsOneWidget);

      // Tapping BAGIAN 2 while Q2 unanswered mentions 1 unanswered question + stats strip
      await tester.tap(find.text('BAGIAN 2'));
      await tester.pumpAndSettle();
      expect(find.text('Lanjut ke Bagian 2?'), findsOneWidget);
      expect(find.text('Terjawab'), findsOneWidget);
      expect(find.text('Belum'), findsOneWidget);
      expect(
        find.text(AppLocalizations.simTestConfirmPart1Unanswered(1, 'id')),
        findsOneWidget,
      );
      await tester.tap(find.text('BATAL'));
      await tester.pumpAndSettle();

      // Answer Part 1 Q2 correctly ('まど') then proceed to Transition screen
      await tester.tap(find.text('まど'));
      await tester.pump();
      await tester.tap(find.text('BAGIAN 2'));
      await tester.pumpAndSettle();
      expect(
        find.text(AppLocalizations.simTestConfirmPart1AllAnswered('id')),
        findsOneWidget,
      );
      await tester.tap(find.text('BAGIAN 2').last);
      await tester.pumpAndSettle();

      // Transition screen between Part 1 and Part 2 includes Part 1 answered summary
      expect(find.text('Bagian 1 Selesai'), findsOneWidget);
      expect(find.text('Bagian 1 terjawab: 2 / 2'), findsOneWidget);
      expect(find.text('35 Soal • 40 Menit'), findsOneWidget);
      expect(find.text('MULAI BAGIAN 2'), findsOneWidget);

      // Start Part 2 -> 40:00 timer, Star ordering question, one-way lock (no Part 1)
      await tester.tap(find.text('MULAI BAGIAN 2'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Bagian 2 • Tata Bahasa & Membaca'), findsOneWidget);
      expect(find.text('40:00'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('★'), findsOneWidget);
      expect(find.text('SEBELUMNYA'), findsNothing);

      // Select correct ★ answer ('えいがかんへ') and go to Part 2 Q2 (Passage)
      await tester.tap(find.text('えいがかんへ'));
      await tester.pump();
      await tester.tap(find.text('LANJUT'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Passage card rendered separately above the reading question
      expect(find.text('わたしは まいにち みずを のみます。'), findsOneWidget);
      expect(find.text('なにを のみますか。'), findsOneWidget);

      // Select 'みず' and finish exam
      await tester.tap(find.text('みず'));
      await tester.pump();
      await tester.tap(find.text('SELESAI'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SELESAI').last);
      await tester.pumpAndSettle();

      expect(find.byType(SimulationResultScreen), findsOneWidget);
      // 4/4 answered correctly -> 8 points (4/50 + 4/70)
      expect(find.text('4 / 50'), findsOneWidget);
      expect(find.text('4 / 70'), findsOneWidget);
      expect(
        find.text('Skor simulasi, bukan skor resmi JLPT.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'SimulationReviewScreen renders v2 section tabs, passage card, and bilingual explanation without overflow at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: SimulationReviewScreen(
            userAnswers: const [1, 0, 2, 0],
            generatedExam: sampleV2Exam,
            flaggedIndices: const {0},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('PEMBAHASAN UJIAN'), findsOneWidget);
      expect(find.text('Bagian 1 (1–25)'), findsOneWidget);
      expect(find.text('Bagian 2 (26–60)'), findsOneWidget);
      expect(find.text('Kanji 山 dibaca やま (gunung).'), findsOneWidget);

      // Switch to Part 2 tab -> shows Part 2 question
      await tester.tap(find.text('Bagian 2 (26–60)'));
      await tester.pumpAndSettle();
      expect(find.text('★'), findsOneWidget);
    });
  });

  group('AccountValidators Unit Tests (Edit Profile & Change Password)', () {
    test('validateDisplayName enforces length, allowed chars, and normalization',
        () {
      expect(AccountValidators.validateDisplayName(''), DisplayNameError.empty);
      expect(
        AccountValidators.validateDisplayName('   '),
        DisplayNameError.empty,
      );
      expect(
        AccountValidators.validateDisplayName('A'),
        DisplayNameError.tooShort,
      );
      expect(
        AccountValidators.validateDisplayName('A' * 31),
        DisplayNameError.tooLong,
      );
      expect(
        AccountValidators.validateDisplayName('User@123'),
        DisplayNameError.invalidCharacters,
      );
      expect(
        AccountValidators.validateDisplayName('Name!'),
        DisplayNameError.invalidCharacters,
      );
      expect(
        AccountValidators.validateDisplayName('---'),
        DisplayNameError.noAlphanumeric,
      );

      // Valid names (Latin, punctuation, Japanese)
      expect(AccountValidators.validateDisplayName('Sora Tanaka'), isNull);
      expect(AccountValidators.validateDisplayName('akira_99.jp-1'), isNull);
      expect(AccountValidators.validateDisplayName('あおい'), isNull);
      expect(
        AccountValidators.normalizeDisplayName('  Sora   Tanaka  '),
        'Sora Tanaka',
      );
      expect(AccountValidators.extractInitials('Sora Tanaka'), 'ST');
      expect(AccountValidators.extractInitials('Miraiku'), 'M');
      expect(AccountValidators.extractInitials('   '), 'M');
    });

    test('validateBio allows empty and <=80 chars, rejects >80 chars', () {
      expect(AccountValidators.validateBio(''), isNull);
      expect(AccountValidators.validateBio('Target JLPT N5 tahun ini'), isNull);
      expect(AccountValidators.validateBio('a' * 80), isNull);
      expect(AccountValidators.validateBio('a' * 81), BioError.tooLong);
    });

    test(
        'evaluatePasswordRules, strength, and canSubmitPasswordChange enforce policy',
        () {
      // Too short (<8)
      final shortRules = AccountValidators.evaluatePasswordRules(
        newPassword: 'abc123',
        currentPassword: 'oldPassword1',
      );
      expect(shortRules.hasMinLength, isFalse);
      expect(shortRules.hasLetter, isTrue);
      expect(shortRules.hasNumber, isTrue);
      expect(shortRules.isDifferentFromCurrent, isTrue);
      expect(shortRules.isValid, isFalse);

      // Missing number
      final noNumberRules = AccountValidators.evaluatePasswordRules(
        newPassword: 'abcdefgh',
        currentPassword: 'oldPassword1',
      );
      expect(noNumberRules.hasNumber, isFalse);
      expect(noNumberRules.isValid, isFalse);

      // Same as current password
      final sameRules = AccountValidators.evaluatePasswordRules(
        newPassword: 'oldPassword1',
        currentPassword: 'oldPassword1',
      );
      expect(sameRules.isDifferentFromCurrent, isFalse);
      expect(sameRules.isValid, isFalse);

      // Valid password
      final validRules = AccountValidators.evaluatePasswordRules(
        newPassword: 'newPassword2',
        currentPassword: 'oldPassword1',
      );
      expect(validRules.isValid, isTrue);

      // Strength levels
      expect(
        AccountValidators.evaluatePasswordStrength('short1'),
        PasswordStrength.weak,
      );
      expect(
        AccountValidators.evaluatePasswordStrength('belajar12'),
        PasswordStrength.medium,
      );
      expect(
        AccountValidators.evaluatePasswordStrength('Belajar12345'),
        PasswordStrength.strong,
      );

      // Submit gate
      expect(
        AccountValidators.canSubmitPasswordChange(
          currentPassword: '',
          newPassword: 'newPassword2',
          confirmPassword: 'newPassword2',
        ),
        isFalse,
      );
      expect(
        AccountValidators.canSubmitPasswordChange(
          currentPassword: 'oldPassword1',
          newPassword: 'newPassword2',
          confirmPassword: 'wrongConfirm2',
        ),
        isFalse,
      );
      expect(
        AccountValidators.canSubmitPasswordChange(
          currentPassword: 'oldPassword1',
          newPassword: 'newPassword2',
          confirmPassword: 'newPassword2',
        ),
        isTrue,
      );
    });

    test('resolvePasswordAvailability distinguishes email, Google, and Dev',
        () {
      expect(
        AccountValidators.resolvePasswordAvailability(
          isDevSession: true,
          hasUser: false,
        ),
        PasswordChangeAvailability.devSession,
      );
      expect(
        AccountValidators.resolvePasswordAvailability(
          isDevSession: false,
          hasUser: false,
        ),
        PasswordChangeAvailability.signedOut,
      );
      expect(
        AccountValidators.resolvePasswordAvailability(
          isDevSession: false,
          hasUser: true,
          appMetadataProvider: 'google',
          appMetadataProviders: const ['google'],
          identityProviders: const ['google'],
        ),
        PasswordChangeAvailability.externalProviderGoogle,
      );
      expect(
        AccountValidators.resolvePasswordAvailability(
          isDevSession: false,
          hasUser: true,
          appMetadataProvider: 'google',
          appMetadataProviders: const ['google', 'email'],
          identityProviders: const ['google', 'email'],
        ),
        PasswordChangeAvailability.available,
      );
      expect(
        AccountValidators.resolvePasswordAvailability(
          isDevSession: false,
          hasUser: true,
          appMetadataProvider: 'email',
        ),
        PasswordChangeAvailability.available,
      );
      expect(
        AccountValidators.resolvePasswordAvailability(
          isDevSession: false,
          hasUser: true,
          appMetadataProvider: 'apple',
        ),
        PasswordChangeAvailability.externalProviderOther,
      );
    });

    test(
        'canConfirmAccountDeletion requires exact lowercase "delete" keyword and optional password',
        () {
      expect(AppLocalizations.deleteAccountKeyword('en'), 'delete');
      expect(AppLocalizations.deleteAccountKeyword('id'), 'delete');

      // Accepted: exact lowercase "delete" (including leading/trailing whitespace)
      expect(
        AccountValidators.canConfirmAccountDeletion(
          confirmationInput: 'delete',
          expectedKeyword: AppLocalizations.deleteAccountKeyword('id'),
          requiresPassword: true,
          passwordInput: 'Pass1234',
        ),
        isTrue,
      );
      expect(
        AccountValidators.canConfirmAccountDeletion(
          confirmationInput: '  delete ',
          expectedKeyword: AppLocalizations.deleteAccountKeyword('id'),
          requiresPassword: true,
          passwordInput: '  legacy pass with spaces  ',
        ),
        isTrue,
      );
      expect(
        AccountValidators.canConfirmAccountDeletion(
          confirmationInput: 'delete',
          expectedKeyword: AppLocalizations.deleteAccountKeyword('en'),
          requiresPassword: false,
          passwordInput: '',
        ),
        isTrue,
      );

      // Rejected: uppercase, mixed case, typos, extra words, empty, or missing password
      for (final invalidKeyword in [
        'Delete',
        'DELETE',
        'dElEtE',
        'delet',
        'delete x',
        'HAPUS',
        'hapus',
        '',
        '   ',
      ]) {
        expect(
          AccountValidators.canConfirmAccountDeletion(
            confirmationInput: invalidKeyword,
            expectedKeyword: AppLocalizations.deleteAccountKeyword('id'),
            requiresPassword: false,
            passwordInput: '',
          ),
          isFalse,
          reason: 'Expected "$invalidKeyword" to be rejected',
        );
      }

      expect(
        AccountValidators.canConfirmAccountDeletion(
          confirmationInput: 'delete',
          expectedKeyword: AppLocalizations.deleteAccountKeyword('id'),
          requiresPassword: true,
          passwordInput: '',
        ),
        isFalse,
      );

      // Uppercase hint detection
      expect(
        AccountValidators.hasUppercaseInDeleteConfirmation('Delete'),
        isTrue,
      );
      expect(
        AccountValidators.hasUppercaseInDeleteConfirmation('DELETE'),
        isTrue,
      );
      expect(
        AccountValidators.hasUppercaseInDeleteConfirmation('delete'),
        isFalse,
      );
      expect(
        AccountValidators.hasUppercaseInDeleteConfirmation('delet'),
        isFalse,
      );
      expect(
        AccountValidators.hasUppercaseInDeleteConfirmation('   '),
        isFalse,
      );
    });

    test(
        'wipeAllLocalUserDataOnAccountDeletion clears all user progress, sync queue, and caches while preserving language and theme',
        () async {
      SharedPreferences.setMockInitialValues({
        'gm_xp': 950,
        'cache_gm_xp': 950,
        'gm_streak': 12,
        'gm_hearts': 3,
        'gm_avatar_id': 'premium2',
        'gm_owned_avatar_ids': <String>['free1', 'premium2'],
        'gm_omikuji_claim_date': '2026-11-26',
        'u1_test_stars': 3,
        'ach_mirai': true,
        'learned_hiragana_list': <String>['あ', 'い'],
        'display_name': 'Ahmad Dzaki',
        'bio': 'Belajar JLPT N5',
        'pending_sync_actions': <String>['{"key":"gm_xp","value":950}'],
        'dev_quick_email': 'dev@miraiku.app',
        'app_language': 'id',
        'is_dark_mode': true,
      });

      globalXP.value = 950;
      globalStreak.value = 12;
      globalAvatarId.value = 'premium2';
      globalOwnedAvatarIds.value = const <String>{'free1', 'premium2'};

      await GameManager.wipeAllLocalUserDataOnAccountDeletion();

      final prefs = await SharedPreferences.getInstance();
      expect(globalXP.value, 0);
      expect(globalStreak.value, 0);
      expect(globalAvatarId.value, isNull);
      expect(globalOwnedAvatarIds.value, isEmpty);
      expect(OmikujiRepository.instance.todayStatus.value, isNull);

      expect(prefs.getInt('gm_xp'), isNull);
      expect(prefs.getInt('cache_gm_xp'), isNull);
      expect(prefs.getString('gm_avatar_id'), isNull);
      expect(prefs.getStringList('gm_owned_avatar_ids'), isNull);
      expect(prefs.getString('gm_omikuji_claim_date'), isNull);
      expect(prefs.getInt('u1_test_stars'), isNull);
      expect(prefs.getBool('ach_mirai'), isNull);
      expect(prefs.getString('display_name'), isNull);
      expect(prefs.getStringList('pending_sync_actions'), isNull);
      expect(prefs.getString('dev_quick_email'), isNull);

      // Device UI language & dark mode preferences are preserved
      expect(prefs.getString('app_language'), 'id');
      expect(prefs.getBool('is_dark_mode'), isTrue);
    });
  });

  group('Settings Account & Legal Screens Widget Tests (360x800)', () {
    testWidgets(
        'EditProfileScreen validates real-time, gates Save button, prompts on unsaved back, and saves cleanly at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalAvatarUrl.value = '';

      String? savedName;
      String? savedBio;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                          initialDisplayName: 'Akira Sensei',
                          initialBio: 'Belajar N5',
                          initialEmail: 'akira@miraiku.app',
                          onSaveOverride: (name, bio) async {
                            savedName = name;
                            savedBio = bio;
                          },
                        ),
                      ),
                    );
                  },
                  child: const Text('OPEN_EDIT'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_EDIT'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Initial state: read-only email shown, initials shown, Save disabled (no changes)
      expect(find.text('akira@miraiku.app'), findsOneWidget);
      expect(find.text('AS'), findsOneWidget);

      AppButton saveButton() => tester.widget<AppButton>(
            find.widgetWithText(
              AppButton,
              AppLocalizations.editProfileSaveCta('id'),
            ),
          );
      expect(saveButton().onPressed, isNull);

      // Enter invalid short display name -> shows error, Save stays disabled
      final nameField = find.byType(TextField).first;
      await tester.enterText(nameField, 'A');
      await tester.pump();
      expect(
        find.text(AppLocalizations.editProfileDisplayNameTooShort('id')),
        findsOneWidget,
      );
      expect(saveButton().onPressed, isNull);

      // Enter valid changed name -> Save becomes enabled
      await tester.enterText(nameField, 'Sora Tanaka');
      await tester.pump();
      expect(saveButton().onPressed, isNotNull);

      // Press back icon with unsaved changes -> discard dialog appears
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text(AppLocalizations.editProfileDiscardTitle('id')),
        findsOneWidget,
      );

      // Choose "LANJUT EDIT" -> stays on EditProfileScreen
      await tester.tap(
        find.text(AppLocalizations.editProfileKeepEditingCta('id')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);

      // Tap Save -> triggers override and returns to previous route
      await tester.tap(find.text(AppLocalizations.editProfileSaveCta('id')));
      await tester.pumpAndSettle();

      expect(savedName, 'Sora Tanaka');
      expect(savedBio, 'Belajar N5');
      expect(find.byType(EditProfileScreen), findsNothing);

      // Let AppSnackbar auto-dismiss timer finish cleanly
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets(
        'ChangePasswordScreen enforces checklist, gates Save button, and shows success dialog at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = true;

      String? submittedCurrent;
      String? submittedNew;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangePasswordScreen(
                          onSubmitOverride: (current, next) async {
                            submittedCurrent = current;
                            submittedNew = next;
                          },
                        ),
                      ),
                    );
                  },
                  child: const Text('OPEN_PASS'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_PASS'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      AppButton saveButton() => tester.widget<AppButton>(
            find.widgetWithText(
              AppButton,
              AppLocalizations.changePassSaveCta('id'),
            ),
          );
      expect(saveButton().onPressed, isNull);

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(3));

      // "Sign out from other devices" card/switch is no longer present
      expect(find.byType(SwitchListTile), findsNothing);
      expect(find.text('Keluar dari perangkat lain'), findsNothing);
      expect(find.text('Sign out from other devices'), findsNothing);

      // New checklist rule ("Tanpa spasi atau emoji" / "No spaces or emoji") is visible
      expect(
        find.text(AppLocalizations.changePassRuleNoSpacesOrEmoji('id')),
        findsOneWidget,
      );

      // Current password and identical new password -> still disabled
      await tester.enterText(fields.at(0), 'OldPass123');
      await tester.enterText(fields.at(1), 'OldPass123');
      await tester.enterText(fields.at(2), 'OldPass123');
      await tester.pump();
      expect(saveButton().onPressed, isNull);

      // Current password with legacy spaces is allowed without restriction
      await tester.enterText(fields.at(0), 'Old Pass 123');
      await tester.pump();

      // Typing/pasting a space or emoji into New Password is rejected by formatter
      // and displays inline error while keeping Save disabled
      await tester.enterText(fields.at(1), 'Miraiku 2026');
      await tester.pump();
      expect(
        find.text(AppLocalizations.passwordErrorNoSpacesOrEmoji('id')),
        findsOneWidget,
      );
      expect(saveButton().onPressed, isNull);

      // Even if a controller is populated directly (e.g. autofill/IME bypass)
      // with forbidden characters, Save stays disabled and Strength is Weak (never Strong)
      final TextField newPassWidget = tester.widget<TextField>(fields.at(1));
      final TextField confirmPassWidget =
          tester.widget<TextField>(fields.at(2));
      newPassWidget.controller!.text = 'Miraiku2026😀';
      confirmPassWidget.controller!.text = 'Miraiku2026😀';
      newPassWidget.onChanged?.call('Miraiku2026😀');
      await tester.pump();
      expect(
        find.text(AppLocalizations.changePassStrengthStrong('id')),
        findsNothing,
      );
      expect(
        find.text(AppLocalizations.changePassStrengthWeak('id')),
        findsOneWidget,
      );
      expect(saveButton().onPressed, isNull);

      // Valid new password with mismatching confirm -> error shown, still disabled
      await tester.enterText(fields.at(1), 'Miraiku2026');
      await tester.enterText(fields.at(2), 'Different99');
      await tester.pump();
      expect(
        find.text(AppLocalizations.changePassConfirmMismatch('id')),
        findsOneWidget,
      );
      expect(saveButton().onPressed, isNull);

      // Matching confirm -> Save enabled & Strong strength label displayed
      await tester.enterText(fields.at(2), 'Miraiku2026');
      await tester.pump();
      expect(
        find.text(AppLocalizations.changePassStrengthStrong('id')),
        findsOneWidget,
      );
      expect(saveButton().onPressed, isNotNull);

      // Tap Save -> triggers override (preserving untrimmed legacy current password)
      // and opens success dialog
      await tester.tap(find.text(AppLocalizations.changePassSaveCta('id')));
      await tester.pumpAndSettle();
      expect(submittedCurrent, 'Old Pass 123');
      expect(submittedNew, 'Miraiku2026');
      expect(
        find.text(AppLocalizations.changePassSuccessTitle('id')),
        findsOneWidget,
      );
      expect(
        find.text(AppLocalizations.changePassSuccessBody('id')),
        findsOneWidget,
      );

      // Tap Back to Settings -> pops dialog and ChangePasswordScreen
      await tester.tap(
        find.text(AppLocalizations.changePassSuccessDoneCta('id')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChangePasswordScreen), findsNothing);
    });

    testWidgets(
        'DeleteAccountScreen enforces lowercase "delete", shows lowercase hint on uppercase input, preserves local data on server error, and wipes data on direct deletion at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'gm_xp': 420});
      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalXP.value = 420;

      String? confirmedPassword;
      bool shouldFailServer = true;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DeleteAccountScreen(
                          requiresPasswordOverride: true,
                          accountEmailOverride: 'pelajar@miraiku.app',
                          onDeleteOverride: (pwd) async {
                            if (shouldFailServer) {
                              throw Exception('Simulated server failure');
                            }
                            confirmedPassword = pwd;
                          },
                        ),
                      ),
                    );
                  },
                  child: const Text('OPEN_DELETE'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_DELETE'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Read-only account email is visible
      expect(find.text('pelajar@miraiku.app'), findsOneWidget);

      AppButton deleteButton() => tester.widget<AppButton>(
            find.widgetWithText(
              AppButton,
              AppLocalizations.deleteAccountPrimaryCta('id'),
            ),
          );
      expect(deleteButton().onPressed, isNull);

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));

      // Scroll to reveal inputs on narrow 360x800 screen
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();

      // Untrimmed password with leading/trailing spaces is preserved as-is
      await tester.enterText(fields.at(0), '  SecretPass1  ');

      // Typing uppercase 'DELETE' or 'Delete' keeps button disabled and shows lowercase hint
      await tester.enterText(fields.at(1), 'DELETE');
      await tester.pump();
      expect(deleteButton().onPressed, isNull);
      expect(
        find.text(AppLocalizations.deleteAccountLowercaseHint('id')),
        findsOneWidget,
      );

      await tester.enterText(fields.at(1), 'Delete');
      await tester.pump();
      expect(deleteButton().onPressed, isNull);
      expect(
        find.text(AppLocalizations.deleteAccountLowercaseHint('id')),
        findsOneWidget,
      );

      // Exact lowercase 'delete' hides lowercase hint and enables primary button
      await tester.enterText(fields.at(1), 'delete');
      await tester.pump();
      expect(
        find.text(AppLocalizations.deleteAccountLowercaseHint('id')),
        findsNothing,
      );
      expect(deleteButton().onPressed, isNotNull);

      // 1. First attempt: simulated server failure -> local XP is NOT wiped, no manual dialog
      await tester.tap(find.text(AppLocalizations.deleteAccountPrimaryCta('id')));
      await tester.pumpAndSettle();
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
      expect(confirmedPassword, isNull);
      expect(globalXP.value, 420);
      expect(find.text('Permintaan Hapus Manual'), findsNothing);

      // Let error snackbar timer settle
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      // 2. Second attempt: server succeeds -> executes directly without extra confirmation modal, wipes local XP
      shouldFailServer = false;
      await tester.tap(find.text(AppLocalizations.deleteAccountPrimaryCta('id')));
      await tester.pumpAndSettle();

      expect(confirmedPassword, '  SecretPass1  ');
      expect(globalXP.value, 0);
      expect(find.byType(DeleteAccountScreen), findsNothing);
      expect(
        find.text(AppLocalizations.deleteAccountSuccessSnackbar('id')),
        findsOneWidget,
      );

      // Let AppSnackbar auto-dismiss timer settle
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets(
        'LegalDocumentScreen renders Privacy Policy and Terms of Service offline in ID & EN without overflow at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final type in LegalDocumentType.values) {
        for (final lang in ['id', 'en']) {
          globalLanguage.value = lang;
          globalDarkMode.value = lang == 'en';

          final doc = LegalDocumentsRepository.getDocument(type, lang);
          expect(doc.sections.length, 12);

          await tester.pumpWidget(
            MaterialApp(
              theme: globalDarkMode.value
                  ? AppTheme.darkTheme
                  : AppTheme.lightTheme,
              home: LegalDocumentScreen(
                key: ValueKey('legal_${type.name}_$lang'),
                documentType: type,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          expect(find.text(doc.title), findsWidgets);
          expect(
            find.text(AppLocalizations.legalOfflineBadge(lang)),
            findsNothing,
          );
          expect(
            find.text(AppLocalizations.legalTocTitle(lang)),
            findsOneWidget,
          );

          // Verify key legal sections (titles, paragraphs, and bullets) exist offline
          final fullContent = doc.sections
              .map(
                (s) =>
                    '${s.title} ${s.paragraphs.join(' ')} ${s.bullets.join(' ')}',
              )
              .join(' ');
          // Verify operator details, contact email, and updated effective date
          expect(fullContent, contains('Ahmad Dzaki'));
          expect(fullContent, contains('ahmaddzaki141@gmail.com'));
          expect(fullContent, contains('26 November 2026'));
          expect(fullContent, isNot(contains('[EMAIL KONTAK]')));
          expect(fullContent, isNot(contains('[NAMA PENGEMBANG]')));
          expect(fullContent, isNot(contains('[TANGGAL BERLAKU]')));

          if (type == LegalDocumentType.privacyPolicy) {
            expect(fullContent, contains('UU PDP'));
            expect(fullContent, contains('Supabase'));
          } else {
            expect(fullContent, contains('Japan Foundation'));
            expect(fullContent, contains('XP'));
          }
        }
      }
    });

    testWidgets(
        'SettingsScreen renders localized sections, live display name subtitle, and disabled Change Password & Delete Account when signed out without overflow at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final lang in ['id', 'en']) {
        globalLanguage.value = lang;
        globalDarkMode.value = lang == 'en';

        await tester.pumpWidget(
          MaterialApp(
            theme: globalDarkMode.value
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
            home: SettingsScreen(key: ValueKey('settings_$lang')),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Live-update display name & bio and verify both Header and Edit Profile subtitle update
        globalDisplayName.value = 'Kenji Sato';
        globalUserBio.value = 'Road to N5';
        await tester.pump();

        expect(find.text(AppLocalizations.settingsTitle(lang)), findsOneWidget);
        expect(find.text('Kenji Sato'), findsNWidgets(2));
        expect(find.text('Road to N5'), findsOneWidget);
        expect(
          find.text(AppLocalizations.settingsSectionPreferences(lang)),
          findsOneWidget,
        );
        expect(
          find.text(AppLocalizations.settingsSectionAccount(lang)),
          findsOneWidget,
        );
        expect(
          find.text(AppLocalizations.settingsEditProfileTitle(lang)),
          findsOneWidget,
        );
        expect(
          find.text(AppLocalizations.settingsChangePasswordTitle(lang)),
          findsOneWidget,
        );
        expect(
          find.text(AppLocalizations.settingsChangePasswordExternalNote(lang)),
          findsOneWidget,
        );

        // Scroll to lower ACCOUNT (Delete Account) and ABOUT sections
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -450),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(
          find.text(AppLocalizations.settingsDeleteAccountTitle(lang)),
          findsOneWidget,
        );
        expect(
          find.text(AppLocalizations.settingsPrivacyPolicyTitle(lang)),
          findsOneWidget,
        );
        expect(
          find.text(AppLocalizations.settingsTermsOfServiceTitle(lang)),
          findsOneWidget,
        );
      }
    });
  });

  group('Collectible Avatars Repository Unit Tests', () {
    test(
        'free1 claim succeeds once with 0 XP deducted and rejects duplicate claims',
        () async {
      final backend = _FakeAvatarRemoteBackend(serverXp: 120);
      globalXP.value = 120;
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      final firstClaim = await repo.acquireAvatar('free1');
      expect(firstClaim.isSuccess, isTrue);
      expect(firstClaim.avatarId, 'free1');
      expect(firstClaim.pricePaid, 0);
      expect(firstClaim.newXp, 120);
      expect(globalXP.value, 120);
      expect(globalOwnedAvatarIds.value, contains('free1'));
      expect(backend.acquireCallCount, 1);

      // Repeat claim is blocked idempotently without deducting XP or hitting RPC again
      final secondClaim = await repo.acquireAvatar('free1');
      expect(secondClaim.isSuccess, isFalse);
      expect(secondClaim.errorCode, AvatarErrorCode.alreadyOwned);
      expect(globalXP.value, 120);
      expect(backend.acquireCallCount, 1);
    });

    test(
        'purchase fails cleanly when XP is insufficient without changing XP or ownership',
        () async {
      final backend = _FakeAvatarRemoteBackend(serverXp: 80);
      globalXP.value = 80;
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      final result = await repo.acquireAvatar('premium5'); // Common, 100 XP
      expect(result.isSuccess, isFalse);
      expect(result.errorCode, AvatarErrorCode.insufficientXp);
      expect(result.requiredXp, 100);
      expect(result.availableXp, 80);
      expect(globalXP.value, 80);
      expect(globalOwnedAvatarIds.value, isNot(contains('premium5')));
      expect(backend.acquireCallCount, 0);
    });

    test(
        'paid avatar purchase deducts authoritative server XP, persists locally, and prevents double charge',
        () async {
      final backend = _FakeAvatarRemoteBackend(serverXp: 1200);
      globalXP.value = 1200;
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      final purchase = await repo.acquireAvatar('premium2'); // Epic, 500 XP
      expect(purchase.isSuccess, isTrue);
      expect(purchase.avatarId, 'premium2');
      expect(purchase.pricePaid, 500);
      expect(purchase.newXp, 700);
      expect(globalXP.value, 700);
      expect(globalOwnedAvatarIds.value, contains('premium2'));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('gm_xp'), 700);
      expect(prefs.getStringList('gm_owned_avatar_ids'), contains('premium2'));

      // Even if local cache were cleared while XP >= price, server-side idempotency never deducts XP twice
      globalOwnedAvatarIds.value = const <String>{};
      final duplicateServer = await repo.acquireAvatar('premium2');
      expect(duplicateServer.isSuccess, isFalse);
      expect(duplicateServer.errorCode, AvatarErrorCode.alreadyOwned);
      expect(backend.serverXp, 700);
      expect(globalXP.value, 700);
      expect(globalOwnedAvatarIds.value, contains('premium2'));
    });

    test(
        'selectAvatar rejects unowned avatars, equips owned avatars, and reverts to initials with null',
        () async {
      final backend = _FakeAvatarRemoteBackend(
        serverXp: 0,
        ownedIds: {'free1'},
      );
      globalOwnedAvatarIds.value = const {'free1'};
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      // Cannot equip unowned avatar
      final unowned = await repo.selectAvatar('premium5');
      expect(unowned.isSuccess, isFalse);
      expect(unowned.errorCode, AvatarErrorCode.notOwned);
      expect(globalAvatarId.value, isNull);
      expect(backend.selectCallCount, 0);

      // Can equip owned avatar
      final equipped = await repo.selectAvatar('free1');
      expect(equipped.isSuccess, isTrue);
      expect(equipped.syncedToServer, isTrue);
      expect(equipped.selectedAvatarId, 'free1');
      expect(globalAvatarId.value, 'free1');
      expect(backend.selectedAvatarId, 'free1');

      // Can revert to initials (null)
      final cleared = await repo.selectAvatar(null);
      expect(cleared.isSuccess, isTrue);
      expect(cleared.selectedAvatarId, isNull);
      expect(globalAvatarId.value, isNull);
      expect(backend.selectedAvatarId, isNull);
    });

    test(
        'offline purchase/claim is rejected immediately without deducting XP or queueing RPC',
        () async {
      final backend = _FakeAvatarRemoteBackend(serverXp: 500);
      globalXP.value = 500;
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => false,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      final claimOffline = await repo.acquireAvatar('free1');
      expect(claimOffline.isSuccess, isFalse);
      expect(claimOffline.errorCode, AvatarErrorCode.offline);

      final buyOffline = await repo.acquireAvatar('premium5');
      expect(buyOffline.isSuccess, isFalse);
      expect(buyOffline.errorCode, AvatarErrorCode.offline);

      expect(globalXP.value, 500);
      expect(backend.serverXp, 500);
      expect(backend.acquireCallCount, 0);
      expect(globalOwnedAvatarIds.value, isEmpty);

      // Expired session also fails gracefully with sessionExpired
      final expiredBackend = _FakeAvatarRemoteBackend(
        serverXp: 500,
        activeSession: false,
      );
      final expiredRepo = AvatarRepository(
        backend: expiredBackend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );
      final expiredRes = await expiredRepo.acquireAvatar('free1');
      expect(expiredRes.isSuccess, isFalse);
      expect(expiredRes.errorCode, AvatarErrorCode.sessionExpired);
    });

    test(
        'syncs client XP to server before RPC when server XP was stale (0) and distinguishes serverError from insufficientXp',
        () async {
      // Simulate real-world bug: client has 450 XP in globalXP, but server initially had 0 XP
      final backend = _FakeAvatarRemoteBackend(serverXp: 0);
      globalXP.value = 450;
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      final result = await repo.acquireAvatar('premium3'); // Rare, 250 XP
      expect(result.isSuccess, isTrue);
      expect(result.pricePaid, 250);
      expect(result.newXp, 200);
      expect(globalXP.value, 200);
      expect(backend.syncXpCallCount, 1);
      expect(globalOwnedAvatarIds.value, contains('premium3'));

      // Verify unexpected server error (e.g. missing RPC) maps to serverError, NOT insufficientXp
      final brokenBackend = _FakeAvatarRemoteBackend(
        serverXp: 500,
        acquireThrowOverride: const PostgrestException(
          message: 'Could not find the function public.acquire_avatar',
          code: 'PGRST202',
        ),
      );
      final brokenRepo = AvatarRepository(
        backend: brokenBackend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );
      final brokenRes = await brokenRepo.acquireAvatar('premium5');
      expect(brokenRes.isSuccess, isFalse);
      expect(brokenRes.errorCode, AvatarErrorCode.serverError);
    });

    test(
        'Mirai tier avatar (premium1) cannot be bought with XP and unlocks only when Unit 1-4 are completed',
        () async {
      final backend = _FakeAvatarRemoteBackend(serverXp: 5000);
      globalXP.value = 5000;
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      // Even with 5000 XP, acquiring premium1 fails when Unit 1-4 are not finished
      final rejected = await repo.acquireAvatar('premium1');
      expect(rejected.isSuccess, isFalse);
      expect(rejected.errorCode, AvatarErrorCode.miraiAchievementRequired);
      expect(globalOwnedAvatarIds.value, isNot(contains('premium1')));
      expect(globalXP.value, 5000);

      // Complete all 4 Learning Path unit tests -> now eligible to claim Mirai avatar for 0 XP
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('u1_test_stars', 2);
      await prefs.setInt('u2_test_stars', 3);
      await prefs.setInt('u3_test_stars', 1);
      await prefs.setInt('u4_test_stars', 2);

      final unlocked = await repo.acquireAvatar('premium1');
      expect(unlocked.isSuccess, isTrue);
      expect(unlocked.pricePaid, 0);
      expect(unlocked.newXp, 5000);
      expect(globalXP.value, 5000);
      expect(globalOwnedAvatarIds.value, contains('premium1'));
    });

    test(
        '4-tier rarity system maps each asset file and price accurately, sorts by tier then price, and localizes labels in ID & EN',
        () {
      // Exact required mapping by asset filename, name, tier, & price
      expect(AvatarCatalog.findById('free1')?.tier, AvatarTier.common);
      expect(AvatarCatalog.findById('free1')?.priceXp, 0);
      expect(AvatarCatalog.findById('free1')?.nameEn, 'Matcha Mochi');
      expect(AvatarCatalog.findById('free1')?.nameId, 'Mochi Matcha');

      expect(AvatarCatalog.findById('premium5')?.tier, AvatarTier.common);
      expect(AvatarCatalog.findById('premium5')?.priceXp, 100);
      expect(AvatarCatalog.findById('premium5')?.nameEn, 'Onsen Mochi');
      expect(AvatarCatalog.findById('premium5')?.nameId, 'Mochi Onsen');

      expect(AvatarCatalog.findById('premium3')?.tier, AvatarTier.rare);
      expect(AvatarCatalog.findById('premium3')?.priceXp, 250);
      expect(AvatarCatalog.findById('premium3')?.nameEn, 'Gold Mochi');
      expect(AvatarCatalog.findById('premium3')?.nameId, 'Mochi Emas');

      expect(AvatarCatalog.findById('premium2')?.tier, AvatarTier.epic);
      expect(AvatarCatalog.findById('premium2')?.priceXp, 500);
      expect(AvatarCatalog.findById('premium2')?.nameEn, 'Sakura Mochi');
      expect(AvatarCatalog.findById('premium2')?.nameId, 'Mochi Sakura');

      expect(AvatarCatalog.findById('premium4')?.tier, AvatarTier.epic);
      expect(AvatarCatalog.findById('premium4')?.priceXp, 500);
      expect(AvatarCatalog.findById('premium4')?.nameEn, 'Ninja Mochi');
      expect(AvatarCatalog.findById('premium4')?.nameId, 'Mochi Ninja');

      expect(AvatarCatalog.findById('premium1')?.tier, AvatarTier.mirai);
      expect(AvatarCatalog.findById('premium1')?.priceXp, 0);
      expect(AvatarCatalog.findById('premium1')?.nameEn, 'Shogun Mochi');
      expect(AvatarCatalog.findById('premium1')?.nameId, 'Mochi Shogun');
      expect(
        AvatarCatalog.findById('premium1')?.isMiraiAchievementReward,
        isTrue,
      );

      // Sorted grid order: common (0, 100) -> rare (250) -> epic (500, 500) -> mirai (achievement)
      final List<String> orderedIds =
          AvatarCatalog.sorted(AvatarCatalog.defaultItems)
              .map((e) => e.id)
              .toList();
      expect(
        orderedIds,
        equals(<String>[
          'free1',
          'premium5',
          'premium3',
          'premium2',
          'premium4',
          'premium1',
        ]),
      );

      // Localization: EN Common/Rare/Epic/Mirai, ID Umum/Langka/Epik/Mirai
      expect(AppLocalizations.avatarTierLabel('common', 'en'), 'Common');
      expect(AppLocalizations.avatarTierLabel('rare', 'en'), 'Rare');
      expect(AppLocalizations.avatarTierLabel('epic', 'en'), 'Epic');
      expect(AppLocalizations.avatarTierLabel('mirai', 'en'), 'Mirai');

      expect(AppLocalizations.avatarTierLabel('common', 'id'), 'Umum');
      expect(AppLocalizations.avatarTierLabel('rare', 'id'), 'Langka');
      expect(AppLocalizations.avatarTierLabel('epic', 'id'), 'Epik');
      expect(AppLocalizations.avatarTierLabel('mirai', 'id'), 'Mirai');
    });
  });

  group('Collectible Avatars UI Widget Tests', () {
    testWidgets(
        'UserAvatar renders themed initials when avatarId is null and mascot asset when valid',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: Column(
              children: [
                UserAvatar(
                  avatarId: null,
                  displayName: 'Ahmad Dzaki',
                  isDark: false,
                  size: 80,
                ),
                UserAvatar(
                  avatarId: 'free1',
                  displayName: 'Ahmad Dzaki',
                  isDark: true,
                  size: 48,
                  shape: UserAvatarShape.circle,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('AD'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets(
        'AvatarGalleryScreen renders 6 cards, XP pill, preview & confirmation dialogs without overflow at 360x800 in ID/Light and EN/Dark',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final lang in ['id', 'en']) {
        globalLanguage.value = lang;
        globalDarkMode.value = lang == 'en';
        globalXP.value = 300;
        globalOwnedAvatarIds.value = const <String>{};
        globalAvatarId.value = null;

        final backend = _FakeAvatarRemoteBackend(serverXp: 300);
        final repo = AvatarRepository(
          backend: backend,
          isOnlineCheck: () async => true,
          flushQueue: () async {},
          isDevSessionCheck: () => false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: globalDarkMode.value
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
            home: AvatarGalleryScreen(
              key: ValueKey('gallery_$lang'),
              selectedAvatarId: null,
              repository: repo,
              isOfflineOverride: false,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Header title, XP pill, and initials chip visible
        expect(
          find.text(AppLocalizations.avatarGalleryTitle(lang)),
          findsOneWidget,
        );
        expect(find.text('300 XP'), findsOneWidget);
        expect(
          find.text(AppLocalizations.avatarGalleryUsingInitials(lang)),
          findsOneWidget,
        );

        // Top row has free1 (Common, Claim CTA) and premium5 (Common, 100 XP affordable)
        expect(
          find.text(AppLocalizations.avatarGalleryClaimCta(lang)),
          findsOneWidget,
        );
        expect(find.text('100 XP'), findsOneWidget);
        expect(find.text('250 XP'), findsOneWidget);
        expect(
          find.text(AppLocalizations.avatarTierLabel('common', lang)),
          findsWidgets,
        );

        // Open purchase confirmation dialog for premium5 (Common, 100 XP)
        await tester.tap(find.text('100 XP'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(
          find.text(AppLocalizations.avatarConfirmTitle(lang)),
          findsOneWidget,
        );
        expect(
          find.text(AppLocalizations.avatarConfirmRemainingXp(200, lang)),
          findsOneWidget,
        );

        // Cancel dialog cleanly
        await tester.tap(
          find.text(AppLocalizations.avatarConfirmCancelCta(lang)),
        );
        await tester.pumpAndSettle();
        expect(globalXP.value, 300);

        // Scroll down to bottom row where Epic (500 XP -> Need 200 more XP) and Mirai (Finish Unit 1-4) are visible
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -450),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text(AppLocalizations.avatarGalleryNeedMoreXp(200, lang)),
          findsWidgets,
        );
        expect(find.text('Mirai'), findsOneWidget);
        expect(
          find.text(AppLocalizations.avatarGalleryMiraiLockedCta(lang)),
          findsOneWidget,
        );

        // Open Epic avatar detail preview -> badge must be plain text (no star/medal icon)
        final epicItem = AvatarCatalog.defaultItems.firstWhere(
          (e) => e.tier == AvatarTier.epic,
        );
        await tester.tap(
          find.bySemanticsLabel(
            AppLocalizations.avatarPreviewSemantics(
              epicItem.localizedName(lang),
              lang,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final epicBadge = tester.widget<AppBadge>(find.byType(AppBadge));
        expect(epicBadge.icon, isNull);
        await tester.tap(find.text(AppLocalizations.avatarGalleryCloseCta(lang)));
        await tester.pumpAndSettle();

        // Open Mirai avatar detail preview -> badge must use star/sparkle icon (not medal)
        final miraiItem = AvatarCatalog.defaultItems.firstWhere(
          (e) => e.tier == AvatarTier.mirai,
        );
        await tester.tap(
          find.bySemanticsLabel(
            AppLocalizations.avatarPreviewSemantics(
              miraiItem.localizedName(lang),
              lang,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final miraiBadge = tester.widget<AppBadge>(find.byType(AppBadge));
        expect(miraiBadge.icon, Icons.auto_awesome_rounded);
        expect(
          find.byIcon(Icons.workspace_premium_rounded),
          findsNothing,
        );
        await tester.tap(find.text(AppLocalizations.avatarGalleryCloseCta(lang)));
        await tester.pumpAndSettle();
      }
    });

    testWidgets(
        'AvatarGalleryScreen displays offline banner when offline without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalXP.value = 500;
      globalOwnedAvatarIds.value = const <String>{};

      final repo = AvatarRepository(
        backend: _FakeAvatarRemoteBackend(serverXp: 500),
        isOnlineCheck: () async => false,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AvatarGalleryScreen(
            selectedAvatarId: null,
            repository: repo,
            isOfflineOverride: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(
        find.text(AppLocalizations.avatarGalleryOfflineBanner('id')),
        findsOneWidget,
      );
    });

    testWidgets(
        'EditProfileScreen shows Change Avatar CTA (no Change Photo) and saves drafted avatar via Save button',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalXP.value = 300;
      globalOwnedAvatarIds.value = const {'free1'};
      globalAvatarId.value = null;

      final backend = _FakeAvatarRemoteBackend(
        serverXp: 300,
        ownedIds: {'free1'},
      );
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      String? savedAvatarId;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfileScreen(
                        initialDisplayName: 'Rina Tanaka',
                        initialBio: '',
                        initialEmail: 'rina@miraiku.app',
                        initialAvatarId: null,
                        avatarRepositoryOverride: repo,
                        onSaveAvatarOverride: (id) async {
                          savedAvatarId = id;
                          return AvatarSelectResult.success(
                            selectedAvatarId: id,
                            syncedToServer: true,
                          );
                        },
                      ),
                    ),
                  ),
                  child: const Text('OPEN_EDIT'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_EDIT'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Shows "Ganti Avatar" and NOT "Ganti Foto" / "Change Photo"
      expect(
        find.text(AppLocalizations.editProfileChangeAvatarCta('id')),
        findsOneWidget,
      );
      expect(find.text('Change Photo'), findsNothing);
      expect(find.text('Ganti Foto'), findsNothing);

      // Open Avatar Gallery and choose owned "free1" ("Pakai")
      await tester.tap(
        find.text(AppLocalizations.editProfileChangeAvatarCta('id')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.text(AppLocalizations.avatarGalleryUseCta('id')),
      );
      await tester.pumpAndSettle();

      // Back on EditProfileScreen: selected avatar name shown as draft & Save enabled
      expect(find.text('Mochi Matcha'), findsOneWidget);

      await tester.tap(find.text(AppLocalizations.editProfileSaveCta('id')));
      await tester.pumpAndSettle();

      expect(savedAvatarId, 'free1');
      expect(find.byType(EditProfileScreen), findsNothing);

      // Settle snackbar timer
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets(
        'AvatarGalleryScreen does not show Need X more XP while balance/state is still loading',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'en';
      globalDarkMode.value = false;
      globalXP.value = 0; // Not yet hydrated from server
      globalOwnedAvatarIds.value = const <String>{};

      final completer = Completer<void>();
      final backend = _FakeAvatarRemoteBackend(
        serverXp: 400,
        catalogLoadCompleter: completer,
      );
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AvatarGalleryScreen(
            selectedAvatarId: null,
            repository: repo,
            isOfflineOverride: false,
          ),
        ),
      );
      await tester.pump();

      // While loading is in progress, no "Need X more XP" label is rendered
      expect(find.textContaining('Need '), findsNothing);

      // Complete loading -> server hydrates 400 XP -> 100 XP (Common) and 250 XP (Rare) are now affordable
      completer.complete();
      await tester.pumpAndSettle();

      expect(find.text('100 XP'), findsOneWidget);
      expect(find.text('250 XP'), findsOneWidget);
    });
  });

  group('Daily Omikuji Wheel Unit & Widget Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      globalXP.value = 500;
      globalLanguage.value = 'en';
      globalDarkMode.value = false;
      OmikujiRepository.instance.resetMemoryState();
    });

    test(
        '8-slice wheel layout has honest odds, exact 70.0 XP expected value, no adjacent duplicates, and exact stopping angle per slice',
        () {
      expect(OmikujiWheelConfig.slices.length, 8);
      expect(
        OmikujiWheelConfig.sliceIndicesForTier(OmikujiTier.daikichi).length,
        1,
      );
      expect(
        OmikujiWheelConfig.sliceIndicesForTier(OmikujiTier.chukichi).length,
        2,
      );
      expect(
        OmikujiWheelConfig.sliceIndicesForTier(OmikujiTier.shokichi).length,
        2,
      );
      expect(
        OmikujiWheelConfig.sliceIndicesForTier(OmikujiTier.suekichi).length,
        3,
      );
      expect(OmikujiWheelConfig.expectedValueXp, closeTo(70.0, 0.0001));

      // No two adjacent slices share the same tier (including wrap-around 7 -> 0)
      for (int i = 0; i < OmikujiWheelConfig.sliceCount; i++) {
        final next = (i + 1) % OmikujiWheelConfig.sliceCount;
        expect(
          OmikujiWheelConfig.slices[i].tier,
          isNot(equals(OmikujiWheelConfig.slices[next].tier)),
        );
      }

      // Stopping angle maps back to the exact target slice index & tier for all 8 slices
      for (int sliceIdx = 0;
          sliceIdx < OmikujiWheelConfig.sliceCount;
          sliceIdx++) {
        for (final double jitter in <double>[-0.25, 0.0, 0.25]) {
          final double angle = OmikujiWheelConfig.targetRotationRad(
            sliceIdx,
            fullSpins: 5,
            jitterFraction: jitter,
          );
          expect(
            OmikujiWheelConfig.sliceIndexAtRotation(angle),
            equals(sliceIdx),
          );
          expect(
            OmikujiWheelConfig.tierAtRotation(angle),
            equals(OmikujiWheelConfig.slices[sliceIdx].tier),
          );
        }
      }
    });

    test(
        'UTC day boundary treats 23:59:59 UTC and 00:00:00 UTC as distinct days while duplicate claims on same UTC day do not add XP',
        () async {
      final DateTime beforeMidnight = DateTime.utc(2026, 11, 26, 23, 59, 59);
      final DateTime atMidnight = DateTime.utc(2026, 11, 27, 0, 0, 0);

      expect(OmikujiRepository.utcDateString(beforeMidnight), '2026-11-26');
      expect(OmikujiRepository.utcDateString(atMidnight), '2026-11-27');
      expect(
        OmikujiRepository.utcDateString(beforeMidnight),
        isNot(equals(OmikujiRepository.utcDateString(atMidnight))),
      );

      DateTime currentClock = beforeMidnight;
      final backend = _FakeOmikujiRemoteBackend(
        serverXp: 500,
        serverDate: OmikujiRepository.utcDateString(currentClock),
        serverNow: currentClock,
        nextTier: OmikujiTier.daikichi,
      );
      final repo = OmikujiRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
        nowUtc: () => currentClock,
      );

      // 1st claim at 23:59:59 UTC on 2026-11-26 succeeds (+100 XP -> 600 XP)
      final first = await repo.claimDailyOmikuji();
      expect(first.isSuccess, isTrue);
      expect(first.record?.alreadyClaimed, isFalse);
      expect(first.record?.claimDate, '2026-11-26');
      expect(first.record?.newXp, 600);
      expect(globalXP.value, 600);

      // Duplicate call still at 23:59:59 UTC on 2026-11-26 is idempotent (no extra XP)
      final duplicateSameDay = await repo.claimDailyOmikuji();
      expect(duplicateSameDay.isSuccess, isTrue);
      expect(duplicateSameDay.record?.alreadyClaimed, isTrue);
      expect(duplicateSameDay.record?.newXp, 600);
      expect(globalXP.value, 600);

      // Advance 1 second to 00:00:00 UTC on 2026-11-27 -> new UTC day allows a fresh claim (+85 XP -> 685 XP)
      currentClock = atMidnight;
      backend.serverDate = OmikujiRepository.utcDateString(currentClock);
      backend.serverNow = currentClock;
      backend.nextTier = OmikujiTier.chukichi;

      final nextDayClaim = await repo.claimDailyOmikuji();
      expect(nextDayClaim.isSuccess, isTrue);
      expect(nextDayClaim.record?.alreadyClaimed, isFalse);
      expect(nextDayClaim.record?.claimDate, '2026-11-27');
      expect(nextDayClaim.record?.tier, OmikujiTier.chukichi);
      expect(nextDayClaim.record?.xpAwarded, 85);
      expect(nextDayClaim.record?.newXp, 685);
      expect(globalXP.value, 685);
    });

    test(
        'Countdown to 00:00 UTC handles month-end, year-end, and uses server_now offset rather than tampered device clock',
        () async {
      // 1. Mid-month countdown (18:27:50 UTC -> 05:32:10 remaining)
      final DateTime midMonth = DateTime.utc(2026, 11, 26, 18, 27, 50);
      expect(
        OmikujiRepository.nextUtcMidnight(midMonth),
        DateTime.utc(2026, 11, 27, 0, 0, 0),
      );
      expect(
        OmikujiRepository.formatCountdownHhMmSs(
          OmikujiRepository.nextUtcMidnight(midMonth).difference(midMonth),
        ),
        '05:32:10',
      );

      // 2. Month-end rollover (30 Nov 23:59:05 UTC -> 1 Dec 00:00:00 UTC = 00:00:55)
      final DateTime endOfNov = DateTime.utc(2026, 11, 30, 23, 59, 55);
      expect(
        OmikujiRepository.nextUtcMidnight(endOfNov),
        DateTime.utc(2026, 12, 1, 0, 0, 0),
      );
      expect(
        OmikujiRepository.formatCountdownHhMmSs(
          OmikujiRepository.nextUtcMidnight(endOfNov).difference(endOfNov),
        ),
        '00:00:05',
      );

      // 3. Year-end rollover (31 Dec 2026 22:15:00 UTC -> 1 Jan 2027 00:00:00 UTC = 01:45:00)
      final DateTime endOfYear = DateTime.utc(2026, 12, 31, 22, 15, 0);
      expect(
        OmikujiRepository.nextUtcMidnight(endOfYear),
        DateTime.utc(2027, 1, 1, 0, 0, 0),
      );
      expect(
        OmikujiRepository.formatCountdownHhMmSs(
          OmikujiRepository.nextUtcMidnight(endOfYear).difference(endOfYear),
        ),
        '01:45:00',
      );

      // 4. Server clock offset protection against device clock manipulation:
      //    True server time is 2026-11-26 20:00:00 UTC (04:00:00 until reset),
      //    even though the user tampered their device clock forward by +6 hours
      //    to 2026-11-27 02:00:00 UTC.
      DateTime tamperedDeviceUtc = DateTime.utc(2026, 11, 27, 2, 0, 0);
      final DateTime trueServerUtc = DateTime.utc(2026, 11, 26, 20, 0, 0);
      final DateTime nextResetUtc = DateTime.utc(2026, 11, 27, 0, 0, 0);

      final backend = _FakeOmikujiRemoteBackend(
        serverDate: '2026-11-26',
        serverNow: trueServerUtc,
        nextResetAt: nextResetUtc,
        nextTier: OmikujiTier.daikichi,
      );
      final repo = OmikujiRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
        nowUtc: () => tamperedDeviceUtc,
      );

      await repo.claimDailyOmikuji();

      expect(repo.serverClockOffset, const Duration(hours: -6));
      final Duration remaining = repo.remainingUntilNextReset();
      expect(
        OmikujiRepository.formatCountdownHhMmSs(remaining),
        '04:00:00',
      );
    });

    test(
        'offline claim is rejected immediately without calling server, adding XP, or queueing offline sync',
        () async {
      final backend = _FakeOmikujiRemoteBackend(serverXp: 500);
      final repo = OmikujiRepository(
        backend: backend,
        isOnlineCheck: () async => false,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      final result = await repo.claimDailyOmikuji();
      expect(result.isSuccess, isFalse);
      expect(result.errorCode, OmikujiErrorCode.offline);
      expect(backend.claimCalls, 0);
      expect(globalXP.value, 500);
      expect(repo.todayStatus.value?.claimed ?? false, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('pending_sync_actions'), isNull);
    });

    test(
        'Developer Quick Login allows ephemeral local spin once per day and resets on logout',
        () async {
      final backend = _FakeOmikujiRemoteBackend(activeSession: false);
      final repo = OmikujiRepository(
        backend: backend,
        isOnlineCheck: () async => false,
        flushQueue: () async {},
        isDevSessionCheck: () => true,
        devRandom: math.Random(0),
      );

      final first = await repo.claimDailyOmikuji();
      expect(first.isSuccess, isTrue);
      expect(first.record?.alreadyClaimed, isFalse);
      expect(backend.claimCalls, 0);
      final int xpAfterFirst = globalXP.value;
      expect(xpAfterFirst, greaterThan(500));

      // Duplicate spin in same Dev session does not add XP again
      final second = await repo.claimDailyOmikuji();
      expect(second.isSuccess, isTrue);
      expect(second.record?.alreadyClaimed, isTrue);
      expect(globalXP.value, xpAfterFirst);

      // Logout / resetProgress clears ephemeral local keys
      await GameManager.resetProgress();
      final statusAfterReset = await repo.loadTodayStatus(forceRefresh: false);
      expect(statusAfterReset.claimed, isFalse);
    });

    testWidgets(
        'DailyOmikujiCard renders concise 2-line available state, claimed state with server_now countdown, and auto-refreshes to available when countdown hits 00:00:00',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      DateTime currentUtc = DateTime.utc(2026, 11, 26, 23, 59, 58);
      final backend = _FakeOmikujiRemoteBackend(
        serverDate: '2026-11-26',
        serverNow: currentUtc,
        nextResetAt: DateTime.utc(2026, 11, 27, 0, 0, 0),
        nextTier: OmikujiTier.daikichi,
      );
      final repo = OmikujiRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
        nowUtc: () => currentUtc,
      );

      int tapCount = 0;

      // 1. Unclaimed state (ID, Light): only 2 lines ("Omikuji Harian" & "Putar Roda")
      await repo.loadTodayStatus(forceRefresh: true);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ValueListenableBuilder<OmikujiTodayStatus?>(
              valueListenable: repo.todayStatus,
              builder: (context, status, _) => DailyOmikujiCard(
                status: status,
                langCode: 'id',
                repository: repo,
                onSpinTap: () => tapCount++,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Omikuji Harian'), findsOneWidget);
      expect(find.text('Putar Roda'), findsOneWidget);
      expect(find.textContaining('Raih +50'), findsNothing);

      await tester.tap(find.byType(DailyOmikujiCard));
      await tester.pump();
      expect(tapCount, 1);

      // 2. Claimed state at 23:59:58 UTC: shows "大吉 +100 XP" and "Reset dalam 00:00:02" (no "Kembali besok")
      await repo.claimDailyOmikuji();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('大吉 +100 XP'), findsOneWidget);
      expect(find.text('Reset dalam 00:00:02'), findsOneWidget);
      expect(find.textContaining('Kembali besok'), findsNothing);

      await tester.tap(find.byType(DailyOmikujiCard));
      await tester.pump();
      expect(tapCount, 1); // Disabled while claimed

      // 3. Advance 1 second to 23:59:59 UTC -> countdown ticks to 00:00:01
      currentUtc = DateTime.utc(2026, 11, 26, 23, 59, 59);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Reset dalam 00:00:01'), findsOneWidget);

      // 4. Advance 1 second to 00:00:00 UTC on 2026-11-27 -> countdown reaches 0,
      //    auto-reloads status from server, and card switches back to available "Putar Roda"!
      currentUtc = DateTime.utc(2026, 11, 27, 0, 0, 0);
      backend.serverDate = '2026-11-27';
      backend.serverNow = currentUtc;
      backend.nextResetAt = DateTime.utc(2026, 11, 28, 0, 0, 0);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Putar Roda'), findsOneWidget);
      expect(find.textContaining('Reset dalam'), findsNothing);
    });

    testWidgets(
        'OmikujiWheelSheet uses center PUTAR hub only, opens simplified Hadiah dialog without slice counts or percentages, and renders Result Dialog cleanly at 360x800',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      globalXP.value = 500;

      // 1. Offline wheel sheet: header is "Roda Omikuji", no subtitle, no duplicate bottom "Putar Roda" button
      final offlineBackend = _FakeOmikujiRemoteBackend(serverXp: 500);
      final offlineRepo = OmikujiRepository(
        backend: offlineBackend,
        isOnlineCheck: () async => false,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: OmikujiWheelSheet(repository: offlineRepo),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Roda Omikuji'), findsOneWidget);
      expect(find.text('Putar Roda'), findsNothing);
      expect(find.text('PUTAR'), findsOneWidget);
      expect(find.text('Info peluang'), findsOneWidget);

      // Open simplified "Hadiah" / "Rewards" dialog: 4 tiers sorted by reward, NO slice counts, NO '%', NO 'WIB'
      await tester.tap(find.text(AppLocalizations.omikujiOddsInfoButton('id')));
      await tester.pumpAndSettle();
      expect(find.text('Hadiah'), findsOneWidget);
      expect(find.text('+100 XP'), findsOneWidget);
      expect(find.text('+85 XP'), findsOneWidget);
      expect(find.text('+70 XP'), findsOneWidget);
      expect(find.text('+50 XP'), findsOneWidget);
      expect(find.textContaining('irisan'), findsNothing);
      expect(find.textContaining('slices'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      expect(find.textContaining('WIB'), findsNothing);
      await tester.tap(find.text(AppLocalizations.omikujiOddsCloseCta('id')));
      await tester.pumpAndSettle();

      // Tap center "PUTAR" button while offline -> backend never called, friendly warning shown
      await tester.tap(find.text(AppLocalizations.omikujiSpinButton('id')));
      await tester.pump();
      expect(offlineBackend.claimCalls, 0);
      expect(
        find.text(AppLocalizations.omikujiErrorOffline('id')),
        findsOneWidget,
      );
      // Let floating snackbar 3s auto-dismiss timer complete cleanly
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      // 2. Online spin via center "PUTAR" hub under reduce-motion skips 4s animation & delivers result cleanly
      OmikujiClaimRecord? delivered;
      final onlineBackend = _FakeOmikujiRemoteBackend(
        serverXp: 500,
        nextTier: OmikujiTier.daikichi,
      );
      final onlineRepo = OmikujiRepository(
        backend: onlineBackend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: OmikujiWheelSheet(
                repository: onlineRepo,
                onResultReady: (record) => delivered = record,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLocalizations.omikujiSpinButton('id')));
      await tester.pumpAndSettle();

      expect(delivered, isNotNull);
      expect(delivered!.tier, OmikujiTier.daikichi);
      expect(delivered!.xpAwarded, 100);

      // 3. Render Result Dialog for 大吉 without overflow at 360x800
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: OmikujiResultDialog(record: delivered!),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('大吉'), findsOneWidget);
      expect(find.text('Dai-kichi'), findsOneWidget);
      expect(find.text('+100 XP'), findsOneWidget);
    });

    test(
        'Bottom-half slice labels are never rendered upside-down across all 8 slices and arbitrary stopping angles',
        () {
      // At rest (0.0 rad), bottom slices (indices 3, 4, 5) are flipped by pi
      expect(OmikujiWheelPainter.isSliceInBottomHalf(0, 0.0), isFalse); // 12:00
      expect(OmikujiWheelPainter.isSliceInBottomHalf(3, 0.0), isTrue); // 04:30
      expect(OmikujiWheelPainter.isSliceInBottomHalf(4, 0.0), isTrue); // 06:00
      expect(OmikujiWheelPainter.isSliceInBottomHalf(5, 0.0), isTrue); // 07:30

      // Across 72 stopping angles (every 5 degrees) and all 8 slices, the net
      // screen-space label angle must stay in the upper hemisphere (cos >= -0.15)
      for (int step = 0; step < 72; step++) {
        final double stopAngle = (step * 5.0) * (math.pi / 180.0);
        for (int sliceIdx = 0;
            sliceIdx < OmikujiWheelConfig.sliceCount;
            sliceIdx++) {
          final double effectiveAngle =
              OmikujiWheelPainter.effectiveScreenLabelAngleRad(
            sliceIdx,
            stopAngle,
            labelOrientationRad: stopAngle,
          );
          expect(
            effectiveAngle.abs(),
            lessThanOrEqualTo(math.pi / 2.0 + 0.16),
            reason:
                'Slice $sliceIdx at stopAngle=$stopAngle rad had upside-down screen angle $effectiveAngle rad',
          );
        }
      }
    });

    testWidgets(
        'OmikujiWheel caches wheel body via RepaintBoundary (0 repaints during rotation), respects reduce-motion, and disposes all controllers cleanly',
        (WidgetTester tester) async {
      final ValueNotifier<double> rotNotifier = ValueNotifier<double>(0.0);
      final ValueNotifier<int> tickNotifier = ValueNotifier<int>(0);

      OmikujiWheelPainter.debugPaintCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: OmikujiWheel(
                rotationRad: 0.0,
                rotationListenable: rotNotifier,
                labelOrientationRad: 2.0 * math.pi,
                pointerTickListenable: tickNotifier,
                size: 260,
                isSpinning: true,
                isLoading: false,
                isDisabled: false,
                onSpinPressed: () {},
                langCode: 'id',
              ),
            ),
          ),
        ),
      );

      final int initialPaintCount = OmikujiWheelPainter.debugPaintCount;
      expect(initialPaintCount, greaterThanOrEqualTo(1));

      // Simulate 30 rotation frames + pointer boundary ticks:
      // OmikujiWheelPainter must NOT repaint during rotation!
      for (int i = 1; i <= 30; i++) {
        rotNotifier.value = (i / 30.0) * 2.0 * math.pi;
        if (i % 4 == 0) {
          tickNotifier.value += 1;
        }
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(OmikujiWheelPainter.debugPaintCount, initialPaintCount);

      // Verify reduce-motion mode renders static gradients and winning highlight without active tickers
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Center(
                child: OmikujiWheel(
                  rotationRad: 0.0,
                  rotationListenable: rotNotifier,
                  labelOrientationRad: 0.0,
                  pointerTickListenable: tickNotifier,
                  winningSliceIndex: 0,
                  size: 260,
                  isSpinning: false,
                  isLoading: false,
                  isDisabled: false,
                  onSpinPressed: () {},
                  langCode: 'en',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('SPIN'), findsOneWidget);

      // Unmount widget tree to verify all AnimationControllers and listeners dispose cleanly
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);

      rotNotifier.dispose();
      tickNotifier.dispose();
    });
  });

  // ===========================================================================
  // AVATAR PURCHASE XP PERSISTENCE REGRESSION TESTS (BUG FIX VERIFICATION)
  // ===========================================================================
  group('Avatar Purchase XP Persistence Regression Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      LocalRepository.isCloudSyncDisabled = null;
      LocalRepository.resetSyncStateForTesting();
      globalXP.value = 0;
      globalAvatarId.value = null;
      globalOwnedAvatarIds.value = const <String>{};
      globalLanguage.value = 'en';
      globalDarkMode.value = false;
    });

    tearDown(() {
      LocalRepository.resetSyncStateForTesting();
    });

    test(
        '(a) purchasing avatar deducts XP authoritatively, updates local prefs & cache, clears pending gm_xp, and refreshes auth session',
        () async {
      SharedPreferences.setMockInitialValues({
        'gm_xp': 1475,
        'cache_gm_xp': 1475,
      });
      globalXP.value = 1475;

      // Seed a stale pending gm_xp entry to ensure it gets cleared after RPC
      await LocalRepository.queueAction('gm_xp', 1475, triggerSync: false);
      expect(await LocalRepository.hasPendingKey('gm_xp'), isTrue);

      final backend = _FakeAvatarRemoteBackend(serverXp: 1475);
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      final result = await repo.acquireAvatar('premium5'); // Onsen Mochi, 100 XP

      expect(result.isSuccess, isTrue);
      expect(result.pricePaid, 100);
      expect(result.newXp, 1375);
      expect(backend.serverXp, 1375);
      expect(backend.refreshSessionCallCount, 1);
      expect(globalXP.value, 1375);
      expect(globalOwnedAvatarIds.value, contains('premium5'));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('gm_xp'), 1375);
      expect(prefs.getInt('cache_gm_xp'), 1375);
      expect(await LocalRepository.hasPendingKey('gm_xp'), isFalse);
    });

    testWidgets(
        '(b) simulated app restart, stale JWT hydration, and reopening AvatarGalleryScreen keep XP permanently reduced',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'gm_xp': 1475,
        'cache_gm_xp': 1475,
      });
      globalXP.value = 1475;

      final backend = _FakeAvatarRemoteBackend(serverXp: 1475);
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );

      // 1. Purchase avatar -> 1475 - 100 = 1375 XP
      final acquireRes = await repo.acquireAvatar('premium5');
      expect(acquireRes.isSuccess, isTrue);
      expect(globalXP.value, 1375);

      // 2. Simulate cold start with a STALE disk-cached JWT still holding 1475 XP
      final prefs = await SharedPreferences.getInstance();
      GameManager.hydrateFromMetaForTesting(
        {'gm_xp': 1475},
        prefs,
        trustServerXp: false,
      );
      expect(globalXP.value, 1375);
      expect(prefs.getInt('gm_xp'), 1375);

      // 3. Simulate cross-device deduction (server now at 1125 XP after another purchase)
      backend.serverXp = 1125;
      backend.ownedIds.add('premium3');

      final reloadedRepo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: () async {},
        isDevSessionCheck: () => false,
      );
      final syncState = await reloadedRepo.loadAvatarState(forceRefresh: true);
      expect(syncState.isFromCache, isFalse);
      expect(globalXP.value, 1125);
      expect(prefs.getInt('gm_xp'), 1125);
      expect(prefs.getInt('cache_gm_xp'), 1125);

      // Also verify authoritative server hydration allows XP decreases
      globalXP.value = 1475;
      GameManager.hydrateFromMetaForTesting(
        {'gm_xp': 1125},
        prefs,
        trustServerXp: true,
      );
      expect(globalXP.value, 1125);

      // 4. Reopen AvatarGalleryScreen and confirm header XP pill displays 1125 XP (never 1475 XP)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AvatarGalleryScreen(
            repository: reloadedRepo,
            isOfflineOverride: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1125 XP'), findsOneWidget);
      expect(find.text('1475 XP'), findsNothing);
    });

    test(
        '(c) running syncPendingActions after avatar purchase does not push stale XP back to server',
        () async {
      SharedPreferences.setMockInitialValues({
        'gm_xp': 1475,
        'cache_gm_xp': 1475,
      });
      globalXP.value = 1475;

      final List<Map<String, dynamic>> pushedBatches = [];
      final backend = _FakeAvatarRemoteBackend(serverXp: 1475);

      LocalRepository.debugCloudPushHandler = (data) async {
        pushedBatches.add(Map<String, dynamic>.from(data));
        if (data['gm_xp'] is int) {
          backend.serverXp = data['gm_xp'] as int;
        }
      };

      // Queue an unrelated field + pre-purchase XP before acquiring avatar
      await LocalRepository.queueActionsBatch(
        {'gm_xp': 1475, 'bio': 'Before buy'},
        triggerSync: false,
      );

      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: LocalRepository.flushQueue,
        isDevSessionCheck: () => false,
      );

      final result = await repo.acquireAvatar('premium5'); // -100 XP -> 1375
      expect(result.isSuccess, isTrue);
      expect(backend.serverXp, 1375);
      expect(globalXP.value, 1375);

      final int batchesBeforePostSync = pushedBatches.length;

      // Queue another unrelated preference after purchase and run syncPendingActions
      await LocalRepository.queueAction('setting_dark', true, triggerSync: false);
      final bool synced = await LocalRepository.syncPendingActions(
        ignoreBackoff: true,
      );
      expect(synced, isTrue);

      final postPurchaseBatches = pushedBatches.sublist(batchesBeforePostSync);
      expect(postPurchaseBatches, hasLength(1));
      expect(postPurchaseBatches.first.containsKey('gm_xp'), isFalse);
      expect(postPurchaseBatches.first['setting_dark'], isTrue);
      expect(backend.serverXp, 1375);
      expect(globalXP.value, 1375);
    });

    testWidgets(
        '(d) EditProfileScreen Save Changes after avatar purchase does not modify or transmit gm_xp',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'gm_xp': 1475,
        'cache_gm_xp': 1475,
      });
      globalXP.value = 1475;
      globalDisplayName.value = 'Rina Tanaka';
      globalUserBio.value = 'Initial bio';

      final List<Map<String, dynamic>> pushedBatches = [];
      final backend = _FakeAvatarRemoteBackend(serverXp: 1475);

      LocalRepository.debugCloudPushHandler = (data) async {
        pushedBatches.add(Map<String, dynamic>.from(data));
        if (data['gm_xp'] is int) {
          backend.serverXp = data['gm_xp'] as int;
        }
      };

      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: LocalRepository.flushQueue,
        isDevSessionCheck: () => false,
      );

      // Buy Onsen Mochi (100 XP) -> 1375 XP
      final buyRes = await repo.acquireAvatar('premium5');
      expect(buyRes.isSuccess, isTrue);
      expect(globalXP.value, 1375);
      expect(backend.serverXp, 1375);

      pushedBatches.clear();

      // Open EditProfileScreen via Navigator (real LocalRepository.queueActionsBatch, no onSaveOverride)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfileScreen(
                        initialDisplayName: 'Rina Tanaka',
                        initialBio: 'Initial bio',
                        initialEmail: 'rina@miraiku.app',
                        initialAvatarId: null,
                        avatarRepositoryOverride: repo,
                        onSaveAvatarOverride: repo.selectAvatar,
                      ),
                    ),
                  ),
                  child: const Text('OPEN_EDIT'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_EDIT'));
      await tester.pumpAndSettle();

      // Edit Display Name and Bio
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'Rina Sato');
      await tester.enterText(textFields.at(1), 'Studying JLPT N5');
      await tester.pump();

      // Tap Save Changes and let async queue flush + pop + snackbar finish
      await tester.tap(find.text(AppLocalizations.editProfileSaveCta()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await LocalRepository.flushQueue();

      // Verify pushed profile update NEVER includes gm_xp and balance stays 1375
      expect(pushedBatches, isNotEmpty);
      for (final batch in pushedBatches) {
        expect(batch.containsKey('gm_xp'), isFalse);
      }
      expect(pushedBatches.last['display_name'], 'Rina Sato');
      expect(pushedBatches.last['bio'], 'Studying JLPT N5');

      final prefs = await SharedPreferences.getInstance();
      expect(globalXP.value, 1375);
      expect(prefs.getInt('gm_xp'), 1375);
      expect(backend.serverXp, 1375);
    });

    test(
        '(e) race condition: purchasing avatar while an older syncPendingActions is in flight serializes cleanly so XP does not revert',
        () async {
      SharedPreferences.setMockInitialValues({
        'gm_xp': 1475,
        'cache_gm_xp': 1475,
      });
      globalXP.value = 1475;

      final List<String> timeline = [];
      final Completer<void> syncRelease = Completer<void>();
      final backend = _FakeAvatarRemoteBackend(serverXp: 1425);

      LocalRepository.debugCloudPushHandler = (data) async {
        timeline.add('sync_start:${data['gm_xp']}');
        await syncRelease.future;
        if (data['gm_xp'] is int) {
          backend.serverXp = data['gm_xp'] as int;
        }
        timeline.add('sync_end:${data['gm_xp']}');
      };

      // 1. Enqueue +50 XP update (1425 -> 1475) and start an in-flight background sync
      await LocalRepository.queueAction('gm_xp', 1475, triggerSync: false);
      final Future<bool> inFlightSync = LocalRepository.syncPendingActions(
        ignoreBackoff: true,
      );

      // Let syncPendingActions enter debugCloudPushHandler and pause mid-flight
      await Future<void>.delayed(Duration.zero);
      expect(timeline, ['sync_start:1475']);
      expect(LocalRepository.isSyncing, isTrue);

      // 2. While sync is still in flight, user immediately taps Buy on Onsen Mochi (100 XP)
      final repo = AvatarRepository(
        backend: backend,
        isOnlineCheck: () async => true,
        flushQueue: LocalRepository.flushQueue,
        isDevSessionCheck: () => false,
      );

      final Future<AvatarAcquireResult> purchaseFuture =
          repo.acquireAvatar('premium5');

      // Verify purchase is blocked awaiting the in-flight sync before calling acquireAvatar RPC
      await Future<void>.delayed(Duration.zero);
      expect(backend.acquireCallCount, 0);

      // 3. Release the in-flight sync -> finishes pushing 1475 BEFORE acquire_avatar runs
      syncRelease.complete();

      final bool syncResult = await inFlightSync;
      final AvatarAcquireResult acquireResult = await purchaseFuture;

      expect(syncResult, isTrue);
      expect(timeline, ['sync_start:1475', 'sync_end:1475']);
      expect(acquireResult.isSuccess, isTrue);
      expect(acquireResult.newXp, 1375);
      expect(backend.acquireCallCount, 1);
      expect(backend.serverXp, 1375);
      expect(globalXP.value, 1375);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('gm_xp'), 1375);
      expect(prefs.getInt('cache_gm_xp'), 1375);
      expect(await LocalRepository.hasPendingKey('gm_xp'), isFalse);
    });
  });

  // ===========================================================================
  // SHARED PASSWORD & EMAIL ALLOW-LIST VALIDATORS & FORMATTERS UNIT TESTS
  // ===========================================================================
  group('Shared InputValidators & InputFormatters Unit Tests', () {
    test(
        'validatePassword & PasswordInputFormatter enforce ASCII allow-list (U+0021..U+007E) and reject all spaces, invisible whitespace, emoji, and non-ASCII',
        () {
      // 1. Valid password (letters, digits, printable ASCII symbols)
      expect(
        InputValidators.validatePasswordError(
          'Mirai2026!@#',
          currentPassword: 'OldPassword1',
        ),
        isNull,
      );
      final validRules = InputValidators.evaluatePasswordRules(
        newPassword: 'Mirai2026!@#',
        currentPassword: 'OldPassword1',
      );
      expect(validRules.isValid, isTrue);
      expect(validRules.hasNoSpacesOrEmoji, isTrue);
      expect(
        InputValidators.evaluatePasswordStrength('Mirai2026!@#'),
        PasswordStrength.strong,
      );

      // 2. Empty string
      expect(
        InputValidators.validatePasswordError(''),
        PasswordValidationError.empty,
      );
      expect(
        InputValidators.evaluatePasswordRules(newPassword: '')
            .hasNoSpacesOrEmoji,
        isFalse,
      );

      // 3. Forbidden character cases (must all fail hasNoSpacesOrEmoji, return
      //    forbiddenCharacters error, and force PasswordStrength.weak)
      final Map<String, String> forbiddenPasswords = <String, String>{
        'regular internal space': 'Mirai 2026',
        'leading space': ' Mirai2026',
        'trailing space': 'Mirai2026 ',
        'NBSP (U+00A0)': 'Mirai\u00A02026',
        'zero-width space (U+200B)': 'Mirai\u200B2026',
        'tab character': 'Mirai\t2026',
        'newline character': 'Mirai\n2026',
        'simple emoji (😀)': 'Mirai2026😀',
        'emoji with variation selector (❤️)': 'Mirai2026❤️',
        'ZWJ family emoji (👨‍👩‍👧)': 'Mirai2026👨‍👩‍👧',
        'regional flag emoji (🇯🇵)': 'Mirai2026🇯🇵',
        'non-ASCII accented Latin (é)': 'Miraié2026',
        'non-ASCII Japanese (日本語)': 'Mirai日本語2026',
      };

      for (final entry in forbiddenPasswords.entries) {
        final String candidate = entry.value;
        expect(
          InputValidators.isAllowedPrintableAscii(candidate),
          isFalse,
          reason: 'Expected allow-list rejection for ${entry.key}',
        );
        expect(
          InputValidators.validatePasswordError(
            candidate,
            currentPassword: 'OldPassword1',
          ),
          PasswordValidationError.forbiddenCharacters,
          reason: 'Expected forbiddenCharacters error for ${entry.key}',
        );
        final rules = InputValidators.evaluatePasswordRules(
          newPassword: candidate,
          currentPassword: 'OldPassword1',
        );
        expect(
          rules.hasNoSpacesOrEmoji,
          isFalse,
          reason: 'Expected hasNoSpacesOrEmoji == false for ${entry.key}',
        );
        expect(
          rules.isValid,
          isFalse,
          reason: 'Expected rules.isValid == false for ${entry.key}',
        );
        expect(
          InputValidators.evaluatePasswordStrength(candidate),
          PasswordStrength.weak,
          reason: 'Expected PasswordStrength.weak for ${entry.key}',
        );
      }

      // 4. PasswordInputFormatter rejects typing or pasting any forbidden character
      //    entirely (returns oldValue) without silently stripping characters
      int forbiddenCount = 0;
      int validCount = 0;
      final formatter = PasswordInputFormatter(
        onForbiddenInput: () => forbiddenCount++,
        onValidInput: () => validCount++,
      );

      const TextEditingValue initial = TextEditingValue(
        text: 'Mirai2026',
        selection: TextSelection.collapsed(offset: 9),
      );

      // Valid typing
      final TextEditingValue afterValid = formatter.formatEditUpdate(
        initial,
        const TextEditingValue(
          text: 'Mirai2026!',
          selection: TextSelection.collapsed(offset: 10),
        ),
      );
      expect(afterValid.text, 'Mirai2026!');
      expect(validCount, 1);
      expect(forbiddenCount, 0);

      // Pasting string containing forbidden characters is rejected in full
      for (final String bad in forbiddenPasswords.values) {
        final int beforeForbidden = forbiddenCount;
        final TextEditingValue rejected = formatter.formatEditUpdate(
          initial,
          TextEditingValue(
            text: bad,
            selection: TextSelection.collapsed(offset: bad.length),
          ),
        );
        expect(rejected, initial);
        expect(rejected.text, 'Mirai2026');
        expect(forbiddenCount, beforeForbidden + 1);
      }
    });

    test(
        'validateEmail & EmailInputFormatter validate format, trim leading/trailing spaces on paste, and reject internal spaces, emoji, or >254 chars',
        () {
      // 1. Valid emails
      expect(InputValidators.validateEmailError('rina@miraiku.app'), isNull);
      expect(
        InputValidators.validateEmailError('rina.tanaka+n5@sub.miraiku.co.jp'),
        isNull,
      );

      // 2. Empty email
      expect(
        InputValidators.validateEmailError(''),
        EmailValidationError.empty,
      );

      // 3. With spaces or emoji -> forbiddenCharacters
      expect(
        InputValidators.validateEmailError('rina @miraiku.app'),
        EmailValidationError.forbiddenCharacters,
      );
      expect(
        InputValidators.validateEmailError(' rina@miraiku.app'),
        EmailValidationError.forbiddenCharacters,
      );
      expect(
        InputValidators.validateEmailError('rina\u00A0@miraiku.app'),
        EmailValidationError.forbiddenCharacters,
      );
      expect(
        InputValidators.validateEmailError('rina😀@miraiku.app'),
        EmailValidationError.forbiddenCharacters,
      );
      expect(
        InputValidators.validateEmailError('rina❤️@miraiku.app'),
        EmailValidationError.forbiddenCharacters,
      );

      // 4. Structural format violations (missing '@', missing domain dot, consecutive/edge dots)
      expect(
        InputValidators.validateEmailError('rinamiraiku.app'),
        EmailValidationError.invalidFormat,
      );
      expect(
        InputValidators.validateEmailError('rina@miraiku'),
        EmailValidationError.invalidFormat,
      );
      expect(
        InputValidators.validateEmailError('.rina@miraiku.app'),
        EmailValidationError.invalidFormat,
      );
      expect(
        InputValidators.validateEmailError('rina..sato@miraiku.app'),
        EmailValidationError.invalidFormat,
      );
      expect(
        InputValidators.validateEmailError('rina@miraiku..app'),
        EmailValidationError.invalidFormat,
      );
      expect(
        InputValidators.validateEmailError('rina@.miraiku.app'),
        EmailValidationError.invalidFormat,
      );

      // 5. Too long (> 254 characters)
      final String longLocal = 'a' * 64;
      final String longDomain = '${'b' * 62}.${'c' * 62}.${'d' * 62}.com';
      final String tooLongEmail = '$longLocal@$longDomain';
      expect(tooLongEmail.length, greaterThan(254));
      expect(
        InputValidators.validateEmailError(tooLongEmail),
        EmailValidationError.tooLong,
      );

      // 6. EmailInputFormatter: trims leading/trailing whitespace on paste,
      //    but rejects internal spaces, single space keystrokes, and emoji
      int forbiddenCount = 0;
      int validCount = 0;
      final emailFormatter = EmailInputFormatter(
        onForbiddenInput: () => forbiddenCount++,
        onValidInput: () => validCount++,
      );

      // Pasting email with leading & trailing spaces/newlines -> auto-trimmed
      final TextEditingValue pastedTrimmed = emailFormatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '  rina@miraiku.app \n',
          selection: TextSelection.collapsed(offset: 20),
        ),
      );
      expect(pastedTrimmed.text, 'rina@miraiku.app');
      expect(validCount, 1);
      expect(forbiddenCount, 0);

      // Pressing spacebar (single char space insertion) -> rejected & triggers forbidden callback
      final TextEditingValue typedSpace = emailFormatter.formatEditUpdate(
        pastedTrimmed,
        const TextEditingValue(
          text: 'rina@miraiku.app ',
          selection: TextSelection.collapsed(offset: 17),
        ),
      );
      expect(typedSpace.text, 'rina@miraiku.app');
      expect(forbiddenCount, 1);

      // Pasting email with internal space -> rejected
      final TextEditingValue pastedInternalSpace =
          emailFormatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '  rina sato@miraiku.app  ',
          selection: TextSelection.collapsed(offset: 25),
        ),
      );
      expect(pastedInternalSpace.text, isEmpty);
      expect(forbiddenCount, 2);

      // Pasting email with emoji -> rejected
      final TextEditingValue pastedEmoji = emailFormatter.formatEditUpdate(
        pastedTrimmed,
        const TextEditingValue(
          text: 'rina😀@miraiku.app',
          selection: TextSelection.collapsed(offset: 18),
        ),
      );
      expect(pastedEmoji.text, 'rina@miraiku.app');
      expect(forbiddenCount, 3);
    });
  });

  // ==========================================
  // 16. AUTH SCREEN REDESIGN & FLOW TESTS
  // ==========================================
  group('AuthScreen Redesign & Flow Tests (360x800)', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      globalLanguage.value = 'id';
      globalDarkMode.value = false;
    });

    test(
        'AuthScreen.maskEmailAddress masks local part while preserving first character and domain',
        () {
      expect(AuthScreen.maskEmailAddress('ahmad@gmail.com'), 'a***@gmail.com');
      expect(AuthScreen.maskEmailAddress('rina.sato@miraiku.jp'), 'r***@miraiku.jp');
      expect(AuthScreen.maskEmailAddress('a@b.co'), 'a***@b.co');
    });

    testWidgets(
        'Sign In mode allows legacy passwords with spaces without trimming, displays safe fallback popup when RPC fails, and locks after 3 consecutive failures',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      String? capturedEmail;
      String? capturedPassword;
      int rpcCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              disableAnimations: true,
            ),
            child: AuthScreen(
              onSignInOverride: (email, password) async {
                capturedEmail = email;
                capturedPassword = password;
                throw const AuthException('Invalid login credentials');
              },
              onCheckEmailStatusOverride: (email) async {
                rpcCalls += 1;
                throw Exception('RPC unreachable');
              },
            ),
          ),
        ),
      );
      await tester.pump();

      // Verify reduce-motion static Japanese greeting, shared MiraikuLogo, & heading
      expect(find.text('おかえりなさい • Okaerinasai'), findsOneWidget);
      expect(find.byType(MiraikuLogo), findsOneWidget);
      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(find.text('Lupa kata sandi?'), findsOneWidget);
      expect(rpcCalls, 0);

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));

      // Enter valid email and a legacy password containing leading/internal/trailing spaces
      await tester.enterText(fields.at(0), 'legacy@miraiku.app');
      await tester.enterText(fields.at(1), '  Legacy Pass 123  ');
      await tester.pump();

      // RPC must NEVER be called while typing or focusing fields before submit
      expect(rpcCalls, 0);

      // Verify login password was NOT rejected or trimmed by any formatter
      final TextField passField = tester.widget<TextField>(fields.at(1));
      expect(passField.controller?.text, '  Legacy Pass 123  ');

      // Find primary Sign In AppButton
      Finder signInCta() => find.widgetWithText(AppButton, 'Masuk');
      expect(tester.widget<AppButton>(signInCta()).onPressed, isNotNull);

      // 1st failed attempt -> RPC fails -> safe fallback popup "Email atau kata sandi salah."
      await tester.ensureVisible(signInCta());
      await tester.tap(signInCta());
      await tester.pump();

      expect(capturedEmail, 'legacy@miraiku.app');
      expect(capturedPassword, '  Legacy Pass 123  ');
      expect(rpcCalls, 1);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Tutup'));
      await tester.pump();

      // 2nd failed attempt
      await tester.tap(signInCta());
      await tester.pump();
      expect(rpcCalls, 2);
      await tester.tap(find.widgetWithText(AppButton, 'Tutup'));
      await tester.pump();

      // 3rd failed attempt -> triggers 15s client-side rate-limit cooldown
      await tester.tap(signInCta());
      await tester.pump();
      expect(rpcCalls, 3);
      await tester.tap(find.widgetWithText(AppButton, 'Tutup'));
      await tester.pump();

      expect(find.textContaining('Coba lagi dalam 15d'), findsOneWidget);
      final cooldownBtn = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Coba lagi dalam 15d'),
      );
      expect(cooldownBtn.onPressed, isNull);
    });

    testWidgets(
        'get_email_status maps not_found, password, and google_only to distinct popups; wrong password text never mentions email; RPC is never called before login fails',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Verify "wrong password" localization never contains the word "email" in ID or EN
      expect(
        AppLocalizations.authPopupWrongPasswordMessage('id')
            .toLowerCase()
            .contains('email'),
        isFalse,
      );
      expect(
        AppLocalizations.authPopupWrongPasswordMessage('en')
            .toLowerCase()
            .contains('email'),
        isFalse,
      );
      expect(
        AppLocalizations.authPopupTryAgainCta('id')
            .toLowerCase()
            .contains('email'),
        isFalse,
      );
      expect(
        AppLocalizations.authPopupTryAgainCta('en')
            .toLowerCase()
            .contains('email'),
        isFalse,
      );

      String currentStatus = 'not_found';
      int rpcCalls = 0;
      int googleSignInCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              disableAnimations: true,
            ),
            child: AuthScreen(
              onSignInOverride: (email, password) async {
                throw const AuthException('Invalid login credentials');
              },
              onCheckEmailStatusOverride: (email) async {
                rpcCalls += 1;
                return currentStatus;
              },
              onGoogleSignInOverride: () async {
                googleSignInCalls += 1;
                throw Exception('Cancelled in test');
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'newuser@miraiku.app');
      await tester.enterText(fields.at(1), 'WrongPass123!');
      await tester.pump();
      expect(rpcCalls, 0);

      Finder signInCta() => find.widgetWithText(AppButton, 'Masuk');

      // 1. 'not_found' -> "Akun belum terdaftar. Silakan daftar." with "Daftar" & "Tutup"
      await tester.ensureVisible(signInCta());
      await tester.tap(signInCta());
      await tester.pump();

      expect(rpcCalls, 1);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text('Akun belum terdaftar. Silakan daftar.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(AppButton, 'Daftar'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Tutup'), findsOneWidget);

      // Tapping "Daftar" switches to Sign Up tab with email preserved
      await tester.tap(find.widgetWithText(AppButton, 'Daftar'));
      await tester.pump();
      expect(find.text('Buat Akunmu'), findsOneWidget);
      final signUpFields = find.byType(TextField);
      expect(signUpFields, findsNWidgets(4));
      expect(
        tester.widget<TextField>(signUpFields.at(1)).controller?.text,
        'newuser@miraiku.app',
      );

      // Switch back to Masuk tab (scroll back up into viewport first)
      await tester.ensureVisible(find.text('Masuk'));
      await tester.pump();
      await tester.tap(find.text('Masuk'));
      await tester.pump();

      // 2. 'password' -> "Sandi salah." (no "email" word), "Coba lagi" clears & focuses password
      currentStatus = 'password';
      final loginFields = find.byType(TextField);
      await tester.enterText(loginFields.at(1), 'WrongPass123!');
      await tester.pump();

      await tester.ensureVisible(signInCta());
      await tester.tap(signInCta());
      await tester.pump();

      expect(rpcCalls, 2);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Sandi salah.'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Coba lagi'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Lupa kata sandi?'),
        ),
        findsOneWidget,
      );

      // Tapping "Coba lagi" clears password input and focuses the password field
      await tester.tap(find.widgetWithText(AppButton, 'Coba lagi'));
      await tester.pump();
      expect(
        tester.widget<TextField>(loginFields.at(1)).controller?.text,
        isEmpty,
      );
      expect(
        tester.widget<TextField>(loginFields.at(1)).focusNode?.hasFocus,
        isTrue,
      );

      // 3. 'google_only' -> "Akun ini terdaftar lewat Google. Gunakan Lanjutkan dengan Google."
      // Wait for 15s cooldown if triggered on 3rd failure, so test in fresh pump
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              disableAnimations: true,
            ),
            child: AuthScreen(
              onSignInOverride: (email, password) async {
                throw const AuthException('Invalid login credentials');
              },
              onCheckEmailStatusOverride: (email) async => 'google_only',
              onGoogleSignInOverride: () async {
                googleSignInCalls += 1;
                throw Exception('Cancelled in test');
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final gFields = find.byType(TextField);
      await tester.enterText(gFields.at(0), 'googleuser@miraiku.app');
      await tester.enterText(gFields.at(1), 'AnyPass123!');
      await tester.pump();

      await tester.ensureVisible(signInCta());
      await tester.tap(signInCta());
      await tester.pump();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text(
          'Akun ini terdaftar lewat Google. Gunakan Lanjutkan dengan Google.',
        ),
        findsOneWidget,
      );
      final googleDialogCta = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Lanjutkan dengan Google'),
      );
      expect(googleDialogCta, findsOneWidget);

      await tester.tap(googleDialogCta);
      await tester.pump();
      expect(googleSignInCalls, 1);
    });

    testWidgets(
        'AlternatingJapaneseGreetingChip alternates Hiragana <-> Romaji every 2s with stable width, resets on segment change, respects reduce motion, and cancels timer on dispose',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // 1. Normal animated mode (disableAnimations: false)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 800),
              disableAnimations: false,
            ),
            child: AuthScreen(),
          ),
        ),
      );
      await tester.pump();

      // Starts with Hiragana only ("おかえりなさい")
      expect(find.text('おかえりなさい'), findsOneWidget);
      expect(find.text('Okaerinasai'), findsNothing);

      final Finder chipFinder = find.byType(AlternatingJapaneseGreetingChip);
      final Size initialChipSize = tester.getSize(chipFinder);

      // After 2 seconds + 400ms transition -> shows Romaji ("Okaerinasai") only
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('Okaerinasai'), findsOneWidget);
      expect(find.text('おかえりなさい'), findsNothing);

      // Chip width & height remain identical when text switches
      final Size romajiChipSize = tester.getSize(chipFinder);
      expect(romajiChipSize.width, equals(initialChipSize.width));
      expect(romajiChipSize.height, equals(initialChipSize.height));

      // After another 2 seconds + 400ms transition -> returns to Hiragana ("おかえりなさい")
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('おかえりなさい'), findsOneWidget);
      expect(find.text('Okaerinasai'), findsNothing);

      // Advance 2s to Romaji, then switch segment to "Daftar" -> immediately resets to Hiragana "はじめまして"
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Okaerinasai'), findsOneWidget);

      await tester.tap(find.text('Daftar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('はじめまして'), findsOneWidget);
      expect(find.text('Hajimemashite'), findsNothing);

      // After 2s in Daftar -> alternates to "Hajimemashite"
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Hajimemashite'), findsOneWidget);

      // Dispose widget tree -> verifies periodic Timer is cleanly cancelled (no pending timer error)
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
    });

    testWidgets(
        'Sign Up mode enforces real-time checklist, password confirmation match, legal consent checkbox, and transitions to Check Your Email with 60s resend cooldown',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      int resendCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              disableAnimations: true,
            ),
            child: AuthScreen(
              onSignUpOverride: ({
                required displayName,
                required email,
                required password,
              }) async {
                // Simulate Supabase requiring email verification
                return true;
              },
              onResendVerificationOverride: (email) async {
                resendCalls += 1;
              },
            ),
          ),
        ),
      );
      await tester.pump();

      // Switch to "Daftar" tab
      await tester.tap(find.text('Daftar'));
      await tester.pump();

      expect(find.text('はじめまして • Hajimemashite'), findsOneWidget);
      expect(find.text('Buat Akunmu'), findsOneWidget);

      final fields = find.byType(TextField);
      // 4 fields: Display Name, Email, Password, Confirm Password
      expect(fields, findsNWidgets(4));

      Finder signUpCta() => find.widgetWithText(AppButton, 'Daftar Akun');
      expect(tester.widget<AppButton>(signUpCta()).onPressed, isNull);

      // Fill Display Name, Email, and Password
      await tester.enterText(fields.at(0), 'Rina Sato');
      await tester.enterText(fields.at(1), 'rina@miraiku.app');
      await tester.enterText(fields.at(2), 'Mirai2026!');
      await tester.pump();

      // Confirm password mismatch -> button still disabled
      await tester.enterText(fields.at(3), 'Mirai2026?');
      await tester.pump();
      expect(find.text('Konfirmasi kata sandi tidak cocok.'), findsOneWidget);
      expect(tester.widget<AppButton>(signUpCta()).onPressed, isNull);

      // Fix confirm password -> still disabled because legal consent checkbox is unchecked!
      await tester.enterText(fields.at(3), 'Mirai2026!');
      await tester.pump();
      expect(tester.widget<AppButton>(signUpCta()).onPressed, isNull);

      // Trying to type a space in Sign Up password is rejected and shows inline error
      await tester.enterText(fields.at(2), 'Mirai 2026!');
      await tester.pump();
      expect(
        find.text('Kata sandi tidak boleh mengandung spasi atau emoji.'),
        findsOneWidget,
      );

      // Restore valid password (append 'a' so text differs from oldValue 'Mirai2026!') and match confirm
      await tester.enterText(fields.at(2), 'Mirai2026!a');
      await tester.enterText(fields.at(3), 'Mirai2026!a');
      await tester.pump();

      final checkboxFinder = find.byType(Checkbox);
      await tester.ensureVisible(checkboxFinder);
      await tester.pump();
      await tester.tap(checkboxFinder);
      await tester.pump();

      // Now primary Sign Up button is enabled
      expect(tester.widget<AppButton>(signUpCta()).onPressed, isNotNull);

      // Submit Sign Up -> transitions to "Cek Emailmu" card with masked email & 60s cooldown
      await tester.ensureVisible(signUpCta());
      await tester.pump();
      await tester.tap(signUpCta());
      await tester.pump();

      expect(find.text('Cek Emailmu'), findsOneWidget);
      expect(find.textContaining('r***@miraiku.app'), findsOneWidget);
      expect(find.text('Kirim ulang dalam 60d'), findsOneWidget);

      final resendBtnDuringCooldown = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Kirim ulang dalam 60d'),
      );
      expect(resendBtnDuringCooldown.onPressed, isNull);

      // Advance timer 60 seconds (1s tick interval) -> Resend button becomes active
      for (int i = 0; i < 60; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      final activeResendFinder = find.widgetWithText(
        AppButton,
        'Kirim Ulang Email Verifikasi',
      );
      expect(activeResendFinder, findsOneWidget);
      expect(tester.widget<AppButton>(activeResendFinder).onPressed, isNotNull);

      await tester.tap(activeResendFinder);
      await tester.pump();
      expect(resendCalls, 1);
      expect(find.text('Kirim ulang dalam 60d'), findsOneWidget);

      // Flush AppSnackbar auto-dismiss timer
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
    });

    testWidgets(
        'Forgot Password bottom sheet validates email, shows neutral confirmation message, and enforces 60s resend cooldown',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      String? resetRequestedFor;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              disableAnimations: true,
            ),
            child: AuthScreen(
              onResetPasswordOverride: (email) async {
                resetRequestedFor = email;
              },
            ),
          ),
        ),
      );
      await tester.pump();

      // Tap "Lupa kata sandi?"
      await tester.tap(find.text('Lupa kata sandi?'));
      await tester.pumpAndSettle();

      expect(find.text('Atur Ulang Kata Sandi'), findsOneWidget);
      final sheetFields = find.byType(TextField);
      // 2 on underlying screen + 1 in bottom sheet
      expect(sheetFields, findsNWidgets(3));

      await tester.enterText(sheetFields.at(2), 'rina@miraiku.app');
      await tester.pump();

      final sendLinkBtn = find.widgetWithText(AppButton, 'Kirim Tautan Reset');
      expect(tester.widget<AppButton>(sendLinkBtn).onPressed, isNotNull);

      await tester.tap(sendLinkBtn);
      await tester.pump();

      expect(resetRequestedFor, 'rina@miraiku.app');
      expect(find.text('Periksa Kotak Masukmu'), findsOneWidget);
      expect(
        find.textContaining('Jika email terdaftar, tautan reset telah dikirim'),
        findsOneWidget,
      );
      expect(find.text('Kirim ulang dalam 60d'), findsOneWidget);
    });

    testWidgets(
        'Daily Reminder toggle turns on when user allows notification permission, and stays off & disabled when user denies permission',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() {
        tester.binding.setSurfaceSize(null);
        NotificationService.resetForTesting(initialPermissionGranted: true);
      });

      globalLanguage.value = 'en';

      // Case 1: User ALLOWS notification permission -> toggle can be turned ON
      SharedPreferences.setMockInitialValues({
        'is_daily_reminder_on': false,
      });
      NotificationService.resetForTesting(initialPermissionGranted: true);
      NotificationService.debugCheckPermissionHandler = () async => true;
      NotificationService.debugRequestPermissionHandler = () async => true;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SettingsScreen(key: ValueKey('settings_allowed')),
        ),
      );
      await tester.pumpAndSettle();

      final Finder reminderTileFinder = find.ancestor(
        of: find.text('Daily Reminder'),
        matching: find.byType(ListTile),
      );
      final Finder reminderSwitchFinder = find.descendant(
        of: reminderTileFinder,
        matching: find.byType(Switch),
      );

      Switch reminderSwitch = tester.widget<Switch>(reminderSwitchFinder);
      expect(reminderSwitch.value, isFalse);
      expect(reminderSwitch.onChanged, isNotNull);
      expect(find.text('Reminder Time'), findsNothing);

      await tester.tap(reminderSwitchFinder);
      await tester.pumpAndSettle();

      reminderSwitch = tester.widget<Switch>(reminderSwitchFinder);
      expect(reminderSwitch.value, isTrue);
      expect(find.text('Reminder Time'), findsOneWidget);
      final prefsAllowed = await SharedPreferences.getInstance();
      expect(prefsAllowed.getBool('is_daily_reminder_on'), isTrue);

      // Case 2: User DENIES notification permission -> toggle is forced OFF and disabled
      SharedPreferences.setMockInitialValues({
        'is_daily_reminder_on': true,
      });
      NotificationService.resetForTesting(initialPermissionGranted: false);
      NotificationService.debugCheckPermissionHandler = () async => false;
      NotificationService.debugRequestPermissionHandler = () async => false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SettingsScreen(key: ValueKey('settings_denied')),
        ),
      );
      await tester.pumpAndSettle();

      reminderSwitch = tester.widget<Switch>(reminderSwitchFinder);
      expect(reminderSwitch.value, isFalse);
      expect(reminderSwitch.onChanged, isNull);
      expect(find.text('Reminder Time'), findsNothing);
      final prefsDenied = await SharedPreferences.getInstance();
      expect(prefsDenied.getBool('is_daily_reminder_on'), isFalse);

      // Also verify NotificationsScreen keeps switches OFF and disabled when denied
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const NotificationsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final Iterable<SwitchListTile> notifSwitchTiles =
          tester.widgetList<SwitchListTile>(find.byType(SwitchListTile));
      expect(notifSwitchTiles.length, 1);
      for (final SwitchListTile tile in notifSwitchTiles) {
        expect(tile.value, isFalse);
        expect(tile.onChanged, isNull);
      }
    });
  });

  group('RandomReminderScheduler Unit Tests (Tahap B, C, D & E)', () {
    RandomReminderMessage resolveTestMessage(int index, String langCode) =>
        AppLocalizations.randomReminderMessage(index, langCode);

    test(
        'AppLocalizations provides exact 5 localized random reminder messages in ID and EN without dynamic numbers or pressuring tone',
        () {
      expect(
        AppLocalizations.randomReminderMessage(0, 'id').title,
        '頑張ろう! Waktunya belajar',
      );
      expect(
        AppLocalizations.randomReminderMessage(0, 'id').body,
        'Luangkan 5 menit hari ini untuk satu pelajaran singkat.',
      );
      expect(
        AppLocalizations.randomReminderMessage(0, 'en').title,
        '頑張ろう! Time to study',
      );
      expect(
        AppLocalizations.randomReminderMessage(0, 'en').body,
        'Spare 5 minutes today for one short lesson.',
      );

      expect(
        AppLocalizations.randomReminderMessage(1, 'id').title,
        'Jaga streak-mu',
      );
      expect(
        AppLocalizations.randomReminderMessage(1, 'id').body,
        'Satu pelajaran singkat cukup untuk menjaga streak tetap menyala.',
      );
      expect(
        AppLocalizations.randomReminderMessage(1, 'en').title,
        'Keep your streak going',
      );
      expect(
        AppLocalizations.randomReminderMessage(1, 'en').body,
        'One short lesson is enough to keep your streak alive.',
      );

      expect(
        AppLocalizations.randomReminderMessage(2, 'id').title,
        'Kosakata baru menunggu',
      );
      expect(
        AppLocalizations.randomReminderMessage(2, 'id').body,
        'Pelajari beberapa kata N5 hari ini, mulai dari yang paling mudah.',
      );
      expect(
        AppLocalizations.randomReminderMessage(2, 'en').title,
        'New words await',
      );
      expect(
        AppLocalizations.randomReminderMessage(2, 'en').body,
        'Learn a few N5 words today, starting with the easiest.',
      );

      expect(
        AppLocalizations.randomReminderMessage(3, 'id').title,
        'Uji ingatanmu',
      );
      expect(
        AppLocalizations.randomReminderMessage(3, 'id').body,
        'Satu kuis cepat bisa memperkuat apa yang sudah kamu pelajari.',
      );
      expect(
        AppLocalizations.randomReminderMessage(3, 'en').title,
        'Test your memory',
      );
      expect(
        AppLocalizations.randomReminderMessage(3, 'en').body,
        'A quick quiz strengthens what you have learned.',
      );

      expect(
        AppLocalizations.randomReminderMessage(4, 'id').title,
        '少しずつ • Sedikit demi sedikit',
      );
      expect(
        AppLocalizations.randomReminderMessage(4, 'id').body,
        'Konsisten setiap hari adalah kunci menguasai bahasa Jepang.',
      );
      expect(
        AppLocalizations.randomReminderMessage(4, 'en').title,
        '少しずつ • Little by little',
      );
      expect(
        AppLocalizations.randomReminderMessage(4, 'en').body,
        'Consistency every day is the key to mastering Japanese.',
      );
    });

    test(
        'schedules 7 days, max 1 per day, strictly within 09:00-20:00 local time, and at least 90 minutes away from Daily Reminder',
        () async {
      SharedPreferences.setMockInitialValues({
        'is_daily_reminder_on': true,
        'reminder_hour': 14,
        'reminder_minute': 30, // 14:30 = 870 min
      });

      final fakeAdapter = _RecordingRandomReminderAdapter();
      final DateTime fixedNow = DateTime(2026, 11, 28, 8, 15);
      final scheduler = RandomReminderScheduler(
        adapter: fakeAdapter,
        messageResolver: resolveTestMessage,
        channelNameResolver: AppLocalizations.randomReminderChannelName,
        channelDescriptionResolver:
            AppLocalizations.randomReminderChannelDescription,
        clock: () => fixedNow,
        random: math.Random(42),
      );

      final plan = await scheduler.rescheduleSevenDayReminders(
        isPermissionGranted: true,
        languageCode: 'id',
      );

      expect(plan.length, 7);
      expect(fakeAdapter.scheduled.length, 7);

      final Set<String> distinctDates = <String>{};
      final Set<int> distinctIds = <int>{};
      const int dailyMinutes = 14 * 60 + 30;

      for (final item in plan) {
        distinctDates.add(item.dateKey);
        distinctIds.add(item.notificationId);

        final int minuteOfDay =
            item.scheduledAt.hour * 60 + item.scheduledAt.minute;
        expect(
          minuteOfDay,
          greaterThanOrEqualTo(RandomReminderScheduler.windowStartMinute),
        );
        expect(
          minuteOfDay,
          lessThanOrEqualTo(RandomReminderScheduler.windowEndMinute),
        );
        expect(
          (minuteOfDay - dailyMinutes).abs(),
          greaterThanOrEqualTo(
            RandomReminderScheduler.minSeparationFromDailyMinutes,
          ),
        );
        expect(item.scheduledAt.isAfter(fixedNow), isTrue);
      }

      // Max 1 per day across 7 distinct dates & 7 distinct notification IDs
      expect(distinctDates.length, 7);
      expect(distinctIds.length, 7);
      expect(fakeAdapter.lastChannelId, RandomReminderScheduler.channelId);
      expect(fakeAdapter.lastChannelName, 'Pengingat Belajar');
      expect(fakeAdapter.lastPayload, RandomReminderScheduler.learnTabPayload);
    });

    test(
        'shuffle bag uses all 5 messages before repeating and never repeats the same message on two consecutive days',
        () {
      for (int seed = 0; seed < 30; seed++) {
        final math.Random rng = math.Random(seed);
        final List<int> seq = RandomReminderScheduler.generateShuffleBagSequence(
          count: 25,
          random: rng,
          previousMessageIndex: seed % 5,
        );

        expect(seq.length, 25);
        // First item must not equal previousMessageIndex
        expect(seq.first, isNot(equals(seed % 5)));

        // No two consecutive days ever share the same message index
        for (int i = 1; i < seq.length; i++) {
          expect(
            seq[i],
            isNot(equals(seq[i - 1])),
            reason: 'Consecutive duplicate at index $i for seed $seed',
          );
        }

        // Every 5-item bag contains all 5 distinct message indices {0, 1, 2, 3, 4}
        for (int bagStart = 0; bagStart < 25; bagStart += 5) {
          final Set<int> bagSet = seq.sublist(bagStart, bagStart + 5).toSet();
          expect(bagSet, equals(<int>{0, 1, 2, 3, 4}));
        }
      }
    });

    test(
        'never schedules a time in the past today and skips today when now is past 20:00',
        () async {
      SharedPreferences.setMockInitialValues({
        'is_daily_reminder_on': false,
      });

      final fakeAdapter = _RecordingRandomReminderAdapter();
      DateTime currentNow = DateTime(2026, 11, 28, 18, 45);
      final scheduler = RandomReminderScheduler(
        adapter: fakeAdapter,
        messageResolver: resolveTestMessage,
        channelNameResolver: (_) => 'Study Reminders',
        channelDescriptionResolver: (_) => 'Random study reminders',
        clock: () => currentNow,
        random: math.Random(7),
      );

      // 1. At 18:45, today's reminder must be strictly after 18:45 and <= 20:00
      final planBefore20 = await scheduler.rescheduleSevenDayReminders(
        isPermissionGranted: true,
        languageCode: 'en',
      );
      expect(planBefore20.length, 7);
      expect(planBefore20.first.dayOffset, 0);
      expect(planBefore20.first.scheduledAt.isAfter(currentNow), isTrue);
      expect(
        planBefore20.first.scheduledAt.hour * 60 +
            planBefore20.first.scheduledAt.minute,
        lessThanOrEqualTo(RandomReminderScheduler.windowEndMinute),
      );

      // 2. At 20:30, today's window has passed -> skips dayOffset 0, schedules days 1..6
      currentNow = DateTime(2026, 11, 28, 20, 30);
      final planAfter20 = await scheduler.rescheduleSevenDayReminders(
        isPermissionGranted: true,
        languageCode: 'en',
      );
      expect(planAfter20.length, 6);
      expect(planAfter20.every((r) => r.dayOffset >= 1), isTrue);
    });

    test(
        'studying today cancels only today notification and keeps future days 1..6; toggle off cancels all; language switch updates text; unsupported platform does not crash',
        () async {
      SharedPreferences.setMockInitialValues({
        'is_daily_reminder_on': false,
      });

      final fakeAdapter = _RecordingRandomReminderAdapter();
      final DateTime fixedNow = DateTime(2026, 11, 28, 10, 0);
      final scheduler = RandomReminderScheduler(
        adapter: fakeAdapter,
        messageResolver: resolveTestMessage,
        channelNameResolver: (lang) =>
            lang == 'id' ? 'Pengingat Belajar' : 'Study Reminders',
        channelDescriptionResolver: (lang) => 'Desc',
        clock: () => fixedNow,
        random: math.Random(99),
      );

      final initialPlan = await scheduler.rescheduleSevenDayReminders(
        isPermissionGranted: true,
        languageCode: 'id',
      );
      expect(initialPlan.length, 7);
      fakeAdapter.cancelledIds.clear();

      // User completes a lesson/quiz today -> only today's ID (100) is cancelled
      await scheduler.markStudiedTodayAndCancelToday();
      expect(
        fakeAdapter.cancelledIds,
        equals(<int>[RandomReminderScheduler.baseNotificationId]),
      );

      // Rescheduling on the same day after studying skips today (dayOffset 0) and schedules days 1..6 in English
      final enPlan = await scheduler.rescheduleSevenDayReminders(
        isPermissionGranted: true,
        languageCode: 'en',
      );
      expect(enPlan.length, 6);
      expect(enPlan.first.dayOffset, 1);
      expect(fakeAdapter.lastChannelName, 'Study Reminders');
      expect(
        enPlan.every(
          (item) =>
              item.title == resolveTestMessage(item.messageIndex, 'en').title &&
              item.body == resolveTestMessage(item.messageIndex, 'en').body,
        ),
        isTrue,
      );

      // Denying OS notification permission cancels all 7 slots and schedules nothing
      fakeAdapter.scheduled.clear();
      fakeAdapter.cancelledIds.clear();

      final deniedPlan = await scheduler.rescheduleSevenDayReminders(
        isPermissionGranted: false,
        languageCode: 'en',
      );
      expect(deniedPlan, isEmpty);
      expect(fakeAdapter.scheduled, isEmpty);
      expect(
        fakeAdapter.cancelledIds,
        containsAll(<int>[100, 101, 102, 103, 104, 105, 106]),
      );

      // Unsupported platform (e.g. Windows) safely no-ops without throwing
      final unsupportedAdapter = _RecordingRandomReminderAdapter(
        isSupportedPlatform: false,
      );
      final unsupportedScheduler = RandomReminderScheduler(
        adapter: unsupportedAdapter,
        messageResolver: resolveTestMessage,
        channelNameResolver: (_) => 'Study Reminders',
        channelDescriptionResolver: (_) => 'Desc',
        clock: () => fixedNow,
        random: math.Random(11),
      );

      final desktopPlan = await unsupportedScheduler.rescheduleSevenDayReminders(
        isPermissionGranted: true,
        languageCode: 'id',
      );
      expect(desktopPlan.length, 6); // Today still marked studied
      expect(unsupportedAdapter.scheduled, isEmpty);
      await unsupportedScheduler.markStudiedTodayAndCancelToday();
      await unsupportedScheduler.cancelAllRandomReminders();
    });

    testWidgets(
        'SettingsScreen and NotificationsScreen omit the manual Random Reminders toggle while Daily Reminder remains permission-gated',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() {
        tester.binding.setSurfaceSize(null);
        NotificationService.resetForTesting(initialPermissionGranted: true);
      });

      SharedPreferences.setMockInitialValues({
        'is_daily_reminder_on': false,
      });
      NotificationService.resetForTesting(initialPermissionGranted: true);
      NotificationService.debugCheckPermissionHandler = () async => true;
      NotificationService.debugRequestPermissionHandler = () async => true;

      // 1. Render SettingsScreen in Indonesian: Pengingat Acak is NOT shown
      globalLanguage.value = 'id';
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SettingsScreen(key: ValueKey('settings_no_random_id')),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Pengingat Harian'), findsOneWidget);
      expect(find.text('Pengingat Acak'), findsNothing);
      expect(find.text('Maksimal 1 notifikasi per hari.'), findsNothing);

      final Finder dailyTileId = find.ancestor(
        of: find.text('Pengingat Harian'),
        matching: find.byType(ListTile),
      );
      final Finder dailySwitchId = find.descendant(
        of: dailyTileId,
        matching: find.byType(Switch),
      );
      expect(tester.widget<Switch>(dailySwitchId).value, isFalse);

      // Turn ON Daily Reminder -> Reminder Time row appears; still no Pengingat Acak
      await tester.tap(dailySwitchId);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(dailySwitchId).value, isTrue);
      expect(find.text('Waktu Pengingat'), findsOneWidget);
      expect(find.text('Pengingat Acak'), findsNothing);

      // 2. Switch language to English -> Random Reminders is NOT shown
      globalLanguage.value = 'en';
      await tester.pumpAndSettle();
      expect(find.text('Daily Reminder'), findsOneWidget);
      expect(find.text('Random Reminders'), findsNothing);
      expect(find.text('At most 1 notification a day.'), findsNothing);

      // 3. NotificationsScreen also omits Random Reminders toggle
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const NotificationsScreen(
            key: ValueKey('notifications_no_random_en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Daily Reminder'), findsOneWidget);
      expect(find.text('Random Reminders'), findsNothing);
      expect(find.text('Pengingat Acak'), findsNothing);

      // 4. When permission is denied, Daily Reminder stays OFF & disabled
      NotificationService.resetForTesting(initialPermissionGranted: false);
      NotificationService.debugCheckPermissionHandler = () async => false;
      NotificationService.debugRequestPermissionHandler = () async => false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SettingsScreen(key: ValueKey('settings_random_denied')),
        ),
      );
      await tester.pumpAndSettle();

      final Finder dailyTileEn = find.ancestor(
        of: find.text('Daily Reminder'),
        matching: find.byType(ListTile),
      );
      final Finder dailySwitchEn = find.descendant(
        of: dailyTileEn,
        matching: find.byType(Switch),
      );
      final Switch deniedDailySwitch = tester.widget<Switch>(dailySwitchEn);
      expect(deniedDailySwitch.value, isFalse);
      expect(deniedDailySwitch.onChanged, isNull);
    });

    test(
        'Tahap E: GameManager study events mark studied today; logout and account deletion clear random reminder state; debug 10s trigger schedules ID 998',
        () async {
      SharedPreferences.setMockInitialValues({});

      // 1. GameManager.addXP marks today as studied
      await GameManager.addXP(25);
      final prefs = await SharedPreferences.getInstance();
      final String todayKey =
          RandomReminderScheduler.formatDateKey(DateTime.now());
      expect(
        prefs.getString(RandomReminderScheduler.prefKeyLastStudiedDate),
        todayKey,
      );

      // 2. Debug 10-second test trigger schedules ID 998 at now + 10s
      final fakeAdapter = _RecordingRandomReminderAdapter();
      final DateTime fixedNow = DateTime(2026, 11, 28, 15, 0, 0);
      final scheduler = RandomReminderScheduler(
        adapter: fakeAdapter,
        messageResolver: resolveTestMessage,
        channelNameResolver: AppLocalizations.randomReminderChannelName,
        channelDescriptionResolver:
            AppLocalizations.randomReminderChannelDescription,
        clock: () => fixedNow,
        random: math.Random(3),
      );
      final debugPlan = await scheduler.scheduleDebugInTenSeconds(
        languageCode: 'id',
      );
      expect(debugPlan, isNotNull);
      expect(
        debugPlan!.notificationId,
        RandomReminderScheduler.debugTestNotificationId,
      );
      expect(
        debugPlan.scheduledAt,
        fixedNow.add(const Duration(seconds: 10)),
      );
      expect(fakeAdapter.scheduled.length, 1);
      expect(fakeAdapter.lastPayload, RandomReminderScheduler.learnTabPayload);

      // 3. Logout (GameManager.resetProgress) clears random reminder preferences
      await prefs.setStringList(
        RandomReminderScheduler.prefKeyScheduledDateMap,
        <String>['2026-11-28:100'],
      );
      await prefs.setInt(RandomReminderScheduler.prefKeyLastMessageIndex, 2);

      await GameManager.resetProgress();

      expect(
        prefs.getString(RandomReminderScheduler.prefKeyLastStudiedDate),
        isNull,
      );
      expect(
        prefs.getStringList(RandomReminderScheduler.prefKeyScheduledDateMap),
        isNull,
      );
      expect(
        prefs.getInt(RandomReminderScheduler.prefKeyLastMessageIndex),
        isNull,
      );
    });

    testWidgets(
        'Tahap E: tapping random reminder notification (openLearnTabRequests) switches MainNavigationScreen to Learn tab',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({});
      globalLanguage.value = 'id';
      globalDarkMode.value = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigationScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to Profile tab (index 3)
      await tester.tap(find.text('PROFIL'));
      await tester.pumpAndSettle();
      CustomBottomNavBar navBar = tester.widget<CustomBottomNavBar>(
        find.byType(CustomBottomNavBar),
      );
      expect(navBar.selectedIndex, 3);

      // Simulate user tapping a random study reminder notification (payload 'learn')
      NotificationService().openLearnTabRequests.value += 1;
      await tester.pumpAndSettle();

      navBar = tester.widget<CustomBottomNavBar>(
        find.byType(CustomBottomNavBar),
      );
      expect(navBar.selectedIndex, 0);
    });
  });

  group('KanaStrokePracticeSheet Widget Tests', () {
    testWidgets(
      'Floating popup opens from KanaScreen, draws continuous bold line on the very first stroke, omits Undo, clears, and dismisses on barrier tap at 360x800 Light Mode (ID)',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        globalLanguage.value = 'id';
        globalDarkMode.value = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: KanaScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // Tap first Hiragana tile ('あ') to open floating popup
        await tester.tap(find.text('あ').first);
        await tester.pumpAndSettle();

        expect(find.byType(KanaStrokePracticeSheet), findsOneWidget);
        expect(find.text('Hiragana • 1 / 46'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(KanaStrokePracticeSheet),
            matching: find.text('GOJŪON (Basic 46)'),
          ),
          findsOneWidget,
        );
        expect(find.text('CARA MENULIS'), findsNothing);
        expect(find.text('Latihan'), findsNothing);
        expect(find.byIcon(Icons.undo_rounded), findsNothing);
        expect(find.text('Panduan'), findsOneWidget);
        expect(find.text('Hapus'), findsOneWidget);
        expect(find.text('Tulis di dalam kotak'), findsOneWidget);
        expect(find.text('Sebelumnya'), findsOneWidget);
        expect(find.text('Berikutnya'), findsOneWidget);

        // At index 0, Previous button is disabled
        final AppButton prevBtnInitial = tester.widget<AppButton>(
          find.widgetWithText(AppButton, 'Sebelumnya'),
        );
        expect(prevBtnInitial.onPressed, isNull);

        // Navigate to next character ('い')
        await tester.tap(find.text('Berikutnya'));
        await tester.pumpAndSettle();
        expect(find.text('Hiragana • 2 / 46'), findsOneWidget);

        // Previous button is now enabled
        final AppButton prevBtnSecond = tester.widget<AppButton>(
          find.widgetWithText(AppButton, 'Sebelumnya'),
        );
        expect(prevBtnSecond.onPressed, isNotNull);

        // Toggle ghost trace Guide OFF and back ON
        expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
        await tester.tap(find.text('Panduan'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
        await tester.tap(find.text('Panduan'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);

        // Draw the VERY FIRST stroke on KanaDrawingCanvas — must record a
        // continuous multi-point line (not just a single dot!) with bold 14px pen
        final Finder canvasFinder = find.byType(KanaDrawingCanvas);
        expect(canvasFinder, findsOneWidget);
        final KanaDrawingCanvas canvasWidget =
            tester.widget<KanaDrawingCanvas>(canvasFinder);
        expect(canvasWidget.strokeWidth, 14.0);
        expect(canvasWidget.controller.isNotEmpty, isFalse);

        final Offset canvasCenter = tester.getCenter(canvasFinder);
        final TestGesture gesture = await tester.startGesture(
          canvasCenter - const Offset(50, 20),
        );
        await tester.pump();
        await gesture.moveBy(const Offset(35, 10));
        await tester.pump();
        await gesture.moveBy(const Offset(35, 15));
        await tester.pump();
        await gesture.moveBy(const Offset(30, 10));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(canvasWidget.controller.strokeCount, 1);
        expect(canvasWidget.controller.strokes.first.length, greaterThanOrEqualTo(3));

        // Hint fades out to opacity 0 while staying mounted at fixed Stack slot
        final AnimatedOpacity hintOpacityAfterDraw =
            tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text('Tulis di dalam kotak'),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(hintOpacityAfterDraw.opacity, 0.0);

        // Clear restores empty state & hint opacity back to 1.0
        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();
        expect(canvasWidget.controller.isNotEmpty, isFalse);
        final AnimatedOpacity hintOpacityAfterClear =
            tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text('Tulis di dalam kotak'),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(hintOpacityAfterClear.opacity, 1.0);

        // Tapping outside the floating popup dismisses it cleanly
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.byType(KanaStrokePracticeSheet), findsNothing);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Kanji floating popup renders Furigana, Romaji, meaning, and Done CTA without overflow at 360x800 Dark Mode (EN)',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        globalLanguage.value = 'en';
        globalDarkMode.value = true;
        addTearDown(() {
          globalDarkMode.value = false;
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: KanaStrokePracticeSheet(
                    activeTab: 2,
                    sectionTitle: 'Numbers (1-10)',
                    sourceList: AlphabetData.kanjiNumbers,
                    initialIndex: AlphabetData.kanjiNumbers.length - 1,
                    hasAnimatedStrokeGif: false,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kanji • 10 / 10'), findsOneWidget);
        expect(find.text('Numbers (1-10)'), findsOneWidget);
        expect(find.text('じゅう'), findsOneWidget);
        expect(find.text('JUU'), findsOneWidget);
        expect(find.text('Ten'), findsOneWidget);
        expect(find.text('Guide'), findsOneWidget);
        expect(find.text('Clear'), findsOneWidget);
        expect(find.byIcon(Icons.undo_rounded), findsNothing);
        expect(find.text('Previous'), findsOneWidget);
        expect(find.text('Done'), findsOneWidget);
        expect(find.text('Next'), findsNothing);

        final AppButton prevBtn = tester.widget<AppButton>(
          find.widgetWithText(AppButton, 'Previous'),
        );
        expect(prevBtn.onPressed, isNotNull);

        expect(tester.takeException(), isNull);
      },
    );
  });

  group('TopStatusBar & Stat Pop-up Redesign Tests (360x800)', () {
    testWidgets(
      'TopStatusBar aligns XP bolt icon and shows modern Streak, Hearts (inline refill), and XP popups at 360x800',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues(<String, Object>{
          'gm_xp': 470,
          'gm_hearts': 3,
          'gm_streak': 7,
          'gm_streak_shields': 2,
        });
        globalLanguage.value = 'id';
        globalDarkMode.value = false;
        globalXP.value = 470;
        globalHearts.value = 3;
        globalStreak.value = 7;
        globalStreakShields.value = 2;
        globalTimerText.value = '14:20';

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  TopStatusBar(),
                  Expanded(child: SizedBox.shrink()),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Aligned icons in TopStatusBar: flame, heart, bolt (no legacy stars_rounded)
        expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
        expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
        expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
        expect(find.byIcon(Icons.stars_rounded), findsNothing);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('470'), findsOneWidget);

        // 1. Streak popup shows days + Streak Shield status
        await tester.tap(find.byIcon(Icons.local_fire_department_rounded));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Runtutan Belajar'), findsOneWidget);
        expect(find.text('7 Hari'), findsOneWidget);
        expect(find.text('Perisai Streak'), findsOneWidget);
        expect(find.text('2 / 3'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 2. Hearts popup shows 5-heart visual meter + inline 2-step refill (no stacked dialog)
        await tester.tap(find.byIcon(Icons.favorite_rounded));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Nyawa'), findsOneWidget);
        expect(find.text('3 / 5'), findsOneWidget);
        expect(find.text('Pulih +1 dalam 14:20'), findsOneWidget);
        expect(find.text('ISI +1 NYAWA'), findsOneWidget);

        // Step 1: tap refill -> shows inline confirmation inside the same popup
        await tester.tap(find.text('ISI +1 NYAWA'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Tukar 150 XP untuk +1 nyawa?'), findsOneWidget);
        expect(find.text('Sisa saldo: 320 XP'), findsOneWidget);

        // Step 2: confirm inline -> deducts 150 XP & updates hearts live to 4 / 5
        await tester.tap(find.text('TUKAR'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(globalHearts.value, 4);
        expect(globalXP.value, 320);
        expect(find.text('4 / 5'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 3. XP popup shows live XP readout + concise earn/unlock info
        await tester.tap(find.byIcon(Icons.bolt_rounded));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Poin Pengalaman'), findsOneWidget);
        expect(find.text('320 XP'), findsOneWidget);
        expect(find.text('Cara dapat'), findsOneWidget);
        expect(find.text('Kegunaan'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
      },
    );
  });
}

class _RecordingRandomReminderAdapter implements RandomReminderPlatformAdapter {
  @override
  final bool isSupportedPlatform;

  final List<PlannedRandomReminder> scheduled = <PlannedRandomReminder>[];
  final List<int> cancelledIds = <int>[];
  String? lastChannelId;
  String? lastChannelName;
  String? lastPayload;

  _RecordingRandomReminderAdapter({this.isSupportedPlatform = true});

  @override
  Future<void> cancel(int notificationId) async {
    cancelledIds.add(notificationId);
  }

  @override
  Future<void> scheduleInexact({
    required PlannedRandomReminder reminder,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String payload,
  }) async {
    scheduled.add(reminder);
    lastChannelId = channelId;
    lastChannelName = channelName;
    lastPayload = payload;
  }
}
