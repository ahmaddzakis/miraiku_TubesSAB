import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable value object representing a single scheduled random study reminder.
@immutable
class PlannedRandomReminder {
  /// Unique notification ID (`100..106`).
  final int notificationId;

  /// Day offset from the schedule anchor date (`0..6`).
  final int dayOffset;

  /// Scheduled local date and time (always between 09:00 and 20:00 local time).
  final DateTime scheduledAt;

  /// Local calendar date key (`YYYY-MM-DD`).
  final String dateKey;

  /// Message variant index (`0..4`).
  final int messageIndex;

  /// Localized notification title.
  final String title;

  /// Localized notification body (single supportive sentence).
  final String body;

  const PlannedRandomReminder({
    required this.notificationId,
    required this.dayOffset,
    required this.scheduledAt,
    required this.dateKey,
    required this.messageIndex,
    required this.title,
    required this.body,
  });
}

///Localized title & body pair for one random study reminder variant.
@immutable
class RandomReminderMessage {
  final int index;
  final String title;
  final String body;

  const RandomReminderMessage({
    required this.index,
    required this.title,
    required this.body,
  });
}

/// Abstract platform adapter so [RandomReminderScheduler] can schedule and
/// cancel notifications on supported devices and safely no-op on unsupported
/// platforms or record calls in unit tests.
abstract class RandomReminderPlatformAdapter {
  /// Returns `true` if the current platform supports scheduling local notifications.
  bool get isSupportedPlatform;

  /// Schedules a single inexact notification (`inexactAllowWhileIdle`).
  Future<void> scheduleInexact({
    required PlannedRandomReminder reminder,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String payload,
  });

  /// Cancels a single notification by its [notificationId].
  Future<void> cancel(int notificationId);
}

/// Pure, deterministic, and injectable 7-day random study reminder scheduler.
///
/// Enforces:
/// - 7-day rolling horizon (`dayOffset` `0..6`), at most 1 notification per day.
/// - Local time window strictly within `09:00`–`20:00` (`540..1200` minutes).
/// - Minimum `90` minutes distance from the user's fixed Daily Reminder (when active).
/// - Never schedules a time in the past (`scheduledAt.isAfter(now)`).
/// - Skips today (`dayOffset == 0`) if the user has already studied today.
/// - 5-variant "shuffle bag" message selection: all 5 messages are used once
///   before any repeats, and the same message never appears on 2 consecutive days.
class RandomReminderScheduler {
  /// Base notification ID for random study reminders (`100..106`).
  static const int baseNotificationId = 100;

  /// Number of days in the rolling schedule window.
  static const int scheduleDays = 7;

  /// Debug-only 10-second test notification ID.
  static const int debugTestNotificationId = 998;

  /// Separate Android notification channel ID for random study reminders.
  static const String channelId = 'random_study_reminder_channel';

  /// Navigation payload to open the app on the Learn tab.
  static const String learnTabPayload = 'learn';

  /// Earliest allowed minute of day: `09:00` (`9 * 60 = 540`).
  static const int windowStartMinute = 9 * 60;

  /// Latest allowed minute of day: `20:00` (`20 * 60 = 1200`).
  static const int windowEndMinute = 20 * 60;

  /// Minimum separation in minutes from the fixed Daily Reminder time.
  static const int minSeparationFromDailyMinutes = 90;

  /// Total number of random message variants.
  static const int messageVariantCount = 5;

  /// SharedPreferences keys
  static const String prefKeyEnabled = 'is_random_reminder_on';
  static const String prefKeyLastStudiedDate = 'random_reminder_last_studied_date';
  static const String prefKeyScheduledDateMap = 'random_reminder_date_id_map';
  static const String prefKeyLastMessageIndex = 'random_reminder_last_msg_idx';

  final DateTime Function() _clock;
  final Random _random;
  final RandomReminderPlatformAdapter _adapter;
  final RandomReminderMessage Function(int index, String langCode)
      _messageResolver;
  final String Function(String langCode) _channelNameResolver;
  final String Function(String langCode) _channelDescriptionResolver;

  bool _isScheduling = false;

  RandomReminderScheduler({
    required RandomReminderPlatformAdapter adapter,
    required RandomReminderMessage Function(int index, String langCode)
        messageResolver,
    required String Function(String langCode) channelNameResolver,
    required String Function(String langCode) channelDescriptionResolver,
    DateTime Function()? clock,
    Random? random,
  })  : _adapter = adapter,
        _messageResolver = messageResolver,
        _channelNameResolver = channelNameResolver,
        _channelDescriptionResolver = channelDescriptionResolver,
        _clock = clock ?? DateTime.now,
        _random = random ?? Random();

  /// Formats a local [DateTime] into a canonical `YYYY-MM-DD` key.
  static String formatDateKey(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Generates a sequence of [count] message indices (`0..4`) using the
  /// **Shuffle Bag** pattern:
  /// - Every bag is a random permutation of `[0, 1, 2, 3, 4]`, so all 5
  ///   messages appear once before any message repeats.
  /// - If the first element of a newly shuffled bag equals the immediately
  ///   preceding message index ([previousMessageIndex] or the last item of the
  ///   previous bag), it is swapped with another element in the new bag so the
  ///   same message never appears on two consecutive days.
  static List<int> generateShuffleBagSequence({
    required int count,
    required Random random,
    int? previousMessageIndex,
  }) {
    if (count <= 0) return const <int>[];

    final List<int> sequence = <int>[];
    int? lastIndex = previousMessageIndex;

    while (sequence.length < count) {
      final List<int> bag =
          List<int>.generate(messageVariantCount, (index) => index);
      bag.shuffle(random);

      if (lastIndex != null && bag.first == lastIndex && bag.length > 1) {
        final int swapPos = 1 + random.nextInt(bag.length - 1);
        final int temp = bag[0];
        bag[0] = bag[swapPos];
        bag[swapPos] = temp;
      }

      for (final int idx in bag) {
        if (sequence.length >= count) break;
        sequence.add(idx);
        lastIndex = idx;
      }
    }

    return sequence;
  }

  /// Picks a random valid minute of the day within `[windowStartMinute, windowEndMinute]`
  /// (`09:00`–`20:00`) that satisfies:
  /// 1. Strict future time if [minMinuteToday] is provided (`minute >= minMinuteToday`).
  /// 2. At least [minSeparationFromDailyMinutes] (`90` minutes) away from
  ///    [dailyReminderMinute] when [isDailyReminderActive] is `true`.
  ///
  /// Returns `null` only if no valid minute remains today (e.g. `now` is after `20:00`).
  static int? pickValidMinuteOfDay({
    required Random random,
    required bool isDailyReminderActive,
    int? dailyReminderMinute,
    int? minMinuteToday,
  }) {
    final int effectiveStart = minMinuteToday != null
        ? max(windowStartMinute, minMinuteToday)
        : windowStartMinute;

    if (effectiveStart > windowEndMinute) {
      return null;
    }

    final List<int> validMinutes = <int>[];
    for (int minute = effectiveStart; minute <= windowEndMinute; minute++) {
      if (isDailyReminderActive && dailyReminderMinute != null) {
        if ((minute - dailyReminderMinute).abs() <
            minSeparationFromDailyMinutes) {
          continue;
        }
      }
      validMinutes.add(minute);
    }

    if (validMinutes.isEmpty) {
      return null;
    }

    return validMinutes[random.nextInt(validMinutes.length)];
  }

  /// Pure planning method that computes the up-to-7-day schedule without
  /// touching platform channels.
  List<PlannedRandomReminder> buildSevenDayPlan({
    required DateTime now,
    required String languageCode,
    required bool isDailyReminderActive,
    TimeOfDay? dailyReminderTime,
    required bool hasStudiedToday,
    int? previousMessageIndex,
  }) {
    final DateTime anchorDay = DateTime(now.year, now.month, now.day);
    final int? dailyMinute = dailyReminderTime != null
        ? (dailyReminderTime.hour * 60 + dailyReminderTime.minute)
        : null;

    // Pre-generate enough shuffle-bag message indices for 7 days
    final List<int> messageIndices = generateShuffleBagSequence(
      count: scheduleDays,
      random: _random,
      previousMessageIndex: previousMessageIndex,
    );

    final List<PlannedRandomReminder> plan = <PlannedRandomReminder>[];
    int msgCursor = 0;

    for (int dayOffset = 0; dayOffset < scheduleDays; dayOffset++) {
      final DateTime targetDate = anchorDay.add(Duration(days: dayOffset));

      int? minMinuteForDay;
      if (dayOffset == 0) {
        if (hasStudiedToday) {
          // User already studied today -> skip today, keep days 1..6
          continue;
        }
        // Must be strictly in the future (at least the next whole minute after `now`)
        final int nowMinutes = now.hour * 60 + now.minute;
        minMinuteForDay = nowMinutes + 1;
      }

      final int? chosenMinute = pickValidMinuteOfDay(
        random: _random,
        isDailyReminderActive: isDailyReminderActive,
        dailyReminderMinute: dailyMinute,
        minMinuteToday: minMinuteForDay,
      );

      if (chosenMinute == null) {
        // No valid slot remaining for today (e.g. after 20:00 local time)
        continue;
      }

      final int hour = chosenMinute ~/ 60;
      final int minute = chosenMinute % 60;
      final DateTime scheduledAt = DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
        hour,
        minute,
      );

      final int msgIndex = messageIndices[msgCursor++];
      final RandomReminderMessage message =
          _messageResolver(msgIndex, languageCode);

      plan.add(
        PlannedRandomReminder(
          notificationId: baseNotificationId + dayOffset,
          dayOffset: dayOffset,
          scheduledAt: scheduledAt,
          dateKey: formatDateKey(targetDate),
          messageIndex: msgIndex,
          title: message.title,
          body: message.body,
        ),
      );
    }

    return plan;
  }

  /// Cancels all 7 random reminder notification slots (`100..106`) and clears
  /// the stored date-to-ID mapping. Does NOT touch the Daily Reminder (ID `0`).
  Future<void> cancelAllRandomReminders({SharedPreferences? prefs}) async {
    final SharedPreferences effectivePrefs =
        prefs ?? await SharedPreferences.getInstance();
    await effectivePrefs.remove(prefKeyScheduledDateMap);

    if (!_adapter.isSupportedPlatform) return;

    for (int i = 0; i < scheduleDays; i++) {
      await _adapter.cancel(baseNotificationId + i);
    }
  }

  /// Records that the user has completed a study activity today and cancels
  /// ONLY today's remaining random reminder (leaving future days `1..6` intact).
  Future<void> markStudiedTodayAndCancelToday({
    SharedPreferences? prefs,
  }) async {
    final SharedPreferences effectivePrefs =
        prefs ?? await SharedPreferences.getInstance();
    final DateTime now = _clock();
    final String todayKey = formatDateKey(now);

    await effectivePrefs.setString(prefKeyLastStudiedDate, todayKey);

    final List<String> entries =
        effectivePrefs.getStringList(prefKeyScheduledDateMap) ?? <String>[];
    int? idToCancel;
    final List<String> remainingEntries = <String>[];

    for (final String entry in entries) {
      final List<String> parts = entry.split(':');
      if (parts.length == 2 && parts[0] == todayKey) {
        idToCancel = int.tryParse(parts[1]);
      } else {
        remainingEntries.add(entry);
      }
    }

    // Default fallback: if today was dayOffset 0, its ID is baseNotificationId (100)
    idToCancel ??= baseNotificationId;

    await effectivePrefs.setStringList(
      prefKeyScheduledDateMap,
      remainingEntries,
    );

    if (_adapter.isSupportedPlatform) {
      await _adapter.cancel(idToCancel);
    }
  }

  /// Rebuilds the 7-day random study reminder schedule from scratch:
  /// 1. Cancels any existing random reminders (`100..106`) to prevent duplicates.
  /// 2. Checks if OS notification permission is granted (random reminders are
  ///    automatically active whenever the user allows notifications).
  /// 3. Computes and schedules the new 7-day plan using `inexactAllowWhileIdle`.
  ///
  /// Protected by a concurrency guard (`_isScheduling`) so overlapping lifecycle
  /// calls never cause duplicate schedules.
  Future<List<PlannedRandomReminder>> rescheduleSevenDayReminders({
    required bool isPermissionGranted,
    required String languageCode,
    SharedPreferences? prefs,
  }) async {
    if (_isScheduling) return const <PlannedRandomReminder>[];
    _isScheduling = true;

    try {
      final SharedPreferences effectivePrefs =
          prefs ?? await SharedPreferences.getInstance();

      // 1. Always clear existing random reminder slots first
      await cancelAllRandomReminders(prefs: effectivePrefs);

      if (!isPermissionGranted) {
        return const <PlannedRandomReminder>[];
      }

      final DateTime now = _clock();
      final String todayKey = formatDateKey(now);
      final bool hasStudiedToday =
          effectivePrefs.getString(prefKeyLastStudiedDate) == todayKey;

      final bool isDailyActive =
          effectivePrefs.getBool('is_daily_reminder_on') ?? false;
      final int dailyHour = effectivePrefs.getInt('reminder_hour') ?? 19;
      final int dailyMinute = effectivePrefs.getInt('reminder_minute') ?? 0;
      final TimeOfDay dailyTime = TimeOfDay(hour: dailyHour, minute: dailyMinute);

      final int? previousMsgIdx =
          effectivePrefs.getInt(prefKeyLastMessageIndex);

      final List<PlannedRandomReminder> plan = buildSevenDayPlan(
        now: now,
        languageCode: languageCode,
        isDailyReminderActive: isDailyActive,
        dailyReminderTime: dailyTime,
        hasStudiedToday: hasStudiedToday,
        previousMessageIndex: previousMsgIdx,
      );

      if (plan.isEmpty) {
        return plan;
      }

      // Persist date -> notificationId mapping and the first scheduled message index
      await effectivePrefs.setStringList(
        prefKeyScheduledDateMap,
        plan
            .map((item) => '${item.dateKey}:${item.notificationId}')
            .toList(growable: false),
      );
      await effectivePrefs.setInt(
        prefKeyLastMessageIndex,
        plan.first.messageIndex,
      );

      // Platform no-op on Windows / unsupported environments
      if (!_adapter.isSupportedPlatform) {
        return plan;
      }

      final String channelName = _channelNameResolver(languageCode);
      final String channelDescription =
          _channelDescriptionResolver(languageCode);

      for (final PlannedRandomReminder reminder in plan) {
        await _adapter.scheduleInexact(
          reminder: reminder,
          channelId: channelId,
          channelName: channelName,
          channelDescription: channelDescription,
          payload: learnTabPayload,
        );
      }

      return plan;
    } finally {
      _isScheduling = false;
    }
  }

  /// Debug-only helper that schedules a single random study reminder
  /// (`debugTestNotificationId = 998`) 10 seconds in the future.
  Future<PlannedRandomReminder?> scheduleDebugInTenSeconds({
    required String languageCode,
  }) async {
    final DateTime now = _clock();
    final DateTime scheduledAt = now.add(const Duration(seconds: 10));
    final int msgIndex = _random.nextInt(messageVariantCount);
    final RandomReminderMessage message =
        _messageResolver(msgIndex, languageCode);

    final PlannedRandomReminder debugReminder = PlannedRandomReminder(
      notificationId: debugTestNotificationId,
      dayOffset: 0,
      scheduledAt: scheduledAt,
      dateKey: formatDateKey(now),
      messageIndex: msgIndex,
      title: message.title,
      body: message.body,
    );

    if (_adapter.isSupportedPlatform) {
      await _adapter.cancel(debugTestNotificationId);
      await _adapter.scheduleInexact(
        reminder: debugReminder,
        channelId: channelId,
        channelName: _channelNameResolver(languageCode),
        channelDescription: _channelDescriptionResolver(languageCode),
        payload: learnTabPayload,
      );
    }

    return debugReminder;
  }
}
