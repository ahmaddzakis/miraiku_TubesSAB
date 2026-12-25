import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'localization/app_localizations.dart';
import 'random_reminder_scheduler.dart';

class _FlutterLocalNotificationsRandomAdapter
    implements RandomReminderPlatformAdapter {
  final FlutterLocalNotificationsPlugin _plugin;
  final bool Function() _isInitializedGetter;

  _FlutterLocalNotificationsRandomAdapter(
    this._plugin,
    this._isInitializedGetter,
  );

  @override
  bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  @override
  Future<void> cancel(int notificationId) async {
    if (!isSupportedPlatform || !_isInitializedGetter()) return;
    try {
      await _plugin.cancel(notificationId);
    } catch (_) {}
  }

  @override
  Future<void> scheduleInexact({
    required PlannedRandomReminder reminder,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String payload,
  }) async {
    if (!isSupportedPlatform || !_isInitializedGetter()) return;

    final tz.TZDateTime tzScheduled = tz.TZDateTime(
      tz.local,
      reminder.scheduledAt.year,
      reminder.scheduledAt.month,
      reminder.scheduledAt.day,
      reminder.scheduledAt.hour,
      reminder.scheduledAt.minute,
    );

    final NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        styleInformation: BigTextStyleInformation(reminder.body),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    try {
      await _plugin.zonedSchedule(
        reminder.notificationId,
        reminder.title,
        reminder.body,
        tzScheduled,
        details,
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }
}

class NotificationService {
  /// Fixed notification ID for the user-chosen Daily Reminder.
  static const int dailyReminderNotificationId = 0;

  // Singleton pattern
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal() {
    _randomScheduler = RandomReminderScheduler(
      adapter: _FlutterLocalNotificationsRandomAdapter(
        _notificationsPlugin,
        () => _isInitialized,
      ),
      messageResolver: (index, langCode) =>
          AppLocalizations.randomReminderMessage(index, langCode),
      channelNameResolver: (langCode) =>
          AppLocalizations.randomReminderChannelName(langCode),
      channelDescriptionResolver: (langCode) =>
          AppLocalizations.randomReminderChannelDescription(langCode),
    );
  }

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  late final RandomReminderScheduler _randomScheduler;

  /// Reactive OS-level notification permission state across the app.
  ///
  /// When `false` (user denied notification permission or disabled app
  /// notifications in system settings), study reminder toggles must remain OFF
  /// (`false`) and disabled (`onChanged: null`).
  final ValueNotifier<bool> isPermissionGranted = ValueNotifier<bool>(true);

  /// Emits a timestamp token whenever a user taps a study reminder notification
  /// so [MainNavigationScreen] switches directly to the Learn tab (index 0).
  final ValueNotifier<int> openLearnTabRequests = ValueNotifier<int>(0);

  bool _isInitialized = false;
  Future<bool>? _inFlightPermissionRequest;
  DateTime? _lastRandomRescheduleAt;

  /// Optional test hooks so widget tests can deterministically simulate
  /// "Allow" (`true`) vs "Don't allow / Deny" (`false`) across devices.
  @visibleForTesting
  static Future<bool> Function()? debugCheckPermissionHandler;

  @visibleForTesting
  static Future<bool> Function()? debugRequestPermissionHandler;

  @visibleForTesting
  static void resetForTesting({bool initialPermissionGranted = true}) {
    debugCheckPermissionHandler = null;
    debugRequestPermissionHandler = null;
    _instance._inFlightPermissionRequest = null;
    _instance._lastRandomRescheduleAt = null;
    _instance.isPermissionGranted.value = initialPermissionGranted;
  }

  /// Panggil ini di main.dart: await NotificationService().init();
  Future<void> init() async {
    // 1. Inisialisasi Timezone dengan fallback aman di semua perangkat
    tz.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
    }

    // 2. Android Settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    // 3. iOS & macOS Settings
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    try {
      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          _handleNotificationTap(details.payload);
        },
      );
      _isInitialized = true;

      if (!kIsWeb &&
          (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
        final launchDetails =
            await _notificationsPlugin.getNotificationAppLaunchDetails();
        if (launchDetails?.didNotificationLaunchApp == true) {
          _handleNotificationTap(launchDetails?.notificationResponse?.payload);
        }
      }
    } catch (_) {
      // Safe no-op on desktop/headless environments
    }

    await checkPermissionStatus();
  }

  void _handleNotificationTap(String? payload) {
    if (payload == null ||
        payload == 'home' ||
        payload == RandomReminderScheduler.learnTabPayload) {
      openLearnTabRequests.value = openLearnTabRequests.value + 1;
    }
  }

  /// Mengecek status izin notifikasi OS saat ini tanpa memunculkan dialog baru.
  /// Jika izin ditolak/dimatikan, otomatis mematikan `is_daily_reminder_on` dan
  /// membatalkan seluruh pengingat terjadwal (termasuk pengingat acak).
  Future<bool> checkPermissionStatus() async {
    bool granted = true;
    try {
      if (debugCheckPermissionHandler != null) {
        granted = await debugCheckPermissionHandler!();
      } else if (!kIsWeb && Platform.isAndroid) {
        final androidImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        if (androidImplementation != null) {
          granted =
              await androidImplementation.areNotificationsEnabled() ?? false;
        }
      } else if (!kIsWeb && Platform.isIOS) {
        final iosImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
        if (iosImplementation != null) {
          final options = await iosImplementation.checkPermissions();
          granted = options?.isEnabled ?? false;
        }
      } else if (!kIsWeb && Platform.isMacOS) {
        final macOsImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin>();
        if (macOsImplementation != null) {
          final options = await macOsImplementation.checkPermissions();
          granted = options?.isEnabled ?? false;
        }
      }
    } catch (_) {}

    await _applyPermissionState(granted);
    return granted;
  }

  /// Meminta izin notifikasi ke sistem operasi (Android 13+, iOS, macOS).
  /// Mengembalikan `true` jika user memilih Allow, dan `false` jika user memilih
  /// Tolak / Don't allow.
  Future<bool> requestPermissions() {
    final Future<bool>? existing = _inFlightPermissionRequest;
    if (existing != null) return existing;

    final Future<bool> future = _performRequestPermissions();
    _inFlightPermissionRequest = future;
    future.whenComplete(() {
      if (identical(_inFlightPermissionRequest, future)) {
        _inFlightPermissionRequest = null;
      }
    });
    return future;
  }

  Future<bool> _performRequestPermissions() async {
    bool granted = true;
    try {
      if (debugRequestPermissionHandler != null) {
        granted = await debugRequestPermissionHandler!();
      } else if (!kIsWeb && Platform.isAndroid) {
        final androidImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        if (androidImplementation != null) {
          final bool? requested =
              await androidImplementation.requestNotificationsPermission();
          final bool? enabled =
              await androidImplementation.areNotificationsEnabled();
          granted = (requested ?? true) && (enabled ?? requested ?? false);
        }
      } else if (!kIsWeb && Platform.isIOS) {
        final iosImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
        if (iosImplementation != null) {
          final bool? requested = await iosImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
          final options = await iosImplementation.checkPermissions();
          granted = (requested ?? false) || (options?.isEnabled ?? false);
        }
      } else if (!kIsWeb && Platform.isMacOS) {
        final macOsImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin>();
        if (macOsImplementation != null) {
          final bool? requested = await macOsImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
          final options = await macOsImplementation.checkPermissions();
          granted = (requested ?? false) || (options?.isEnabled ?? false);
        }
      }
    } catch (_) {
      return checkPermissionStatus();
    }

    await _applyPermissionState(granted);
    return granted;
  }

  Future<void> _applyPermissionState(bool granted) async {
    isPermissionGranted.value = granted;
    if (!granted) {
      try {
        final prefs = await SharedPreferences.getInstance();
        if (prefs.getBool('is_daily_reminder_on') == true) {
          await prefs.setBool('is_daily_reminder_on', false);
        }
      } catch (_) {}
      await cancelAll();
    }
  }

  Future<void> showTestNotification() async {
    final bool granted = await checkPermissionStatus();
    if (!granted) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Channel untuk testing notifikasi',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
    try {
      await _notificationsPlugin.show(
        999,
        'MIRAIku: Notifikasi Aktif! 🔔',
        'Sistem notifikasi berjalan lancar. Siap untuk menemani perjalanan belajarmu. Ganbatte kudasai! 🚀',
        platformChannelSpecifics,
        payload: 'test',
      );
    } catch (_) {}
  }

  /// Debug-only (`kDebugMode`) helper that schedules one random study reminder
  /// 10 seconds in the future using the separate random reminder channel.
  Future<bool> scheduleDebugRandomReminderInTenSeconds(
    String languageCode,
  ) async {
    if (!kDebugMode) return false;
    final bool granted = await requestPermissions();
    if (!granted) return false;

    if (kIsWeb ||
        (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS)) {
      return true;
    }
    if (!_isInitialized) return false;

    final int msgIndex =
        Random().nextInt(RandomReminderScheduler.messageVariantCount);
    final RandomReminderMessage message =
        AppLocalizations.randomReminderMessage(msgIndex, languageCode);
    final String channelName =
        AppLocalizations.randomReminderChannelName(languageCode);
    final String channelDescription =
        AppLocalizations.randomReminderChannelDescription(languageCode);

    final tz.TZDateTime scheduledAt =
        tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10));

    final NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        RandomReminderScheduler.channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        styleInformation: BigTextStyleInformation(message.body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    try {
      await _notificationsPlugin.cancel(
        RandomReminderScheduler.debugTestNotificationId,
      );
      await _notificationsPlugin.zonedSchedule(
        RandomReminderScheduler.debugTestNotificationId,
        message.title,
        message.body,
        scheduledAt,
        details,
        payload: RandomReminderScheduler.learnTabPayload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Menjadwalkan pengingat harian pada jam tetap pilihan pengguna (ID `0`).
  /// Tidak membatalkan notifikasi Pengingat Acak (`ID 100..106`).
  Future<void> scheduleDailyStudyReminder(String languageCode) async {
    final bool hasPermission = await checkPermissionStatus();
    if (!hasPermission) return;

    final prefs = await SharedPreferences.getInstance();
    final bool isEnabled = prefs.getBool('is_daily_reminder_on') ?? false;

    // 1. Batalkan hanya slot Daily Reminder (ID 0) agar Pengingat Acak tetap utuh
    await cancelDailyStudyReminderOnly();

    if (!isEnabled) {
      // Pengingat Acak otomatis aktif saat izin notifikasi diberikan; perbarui
      // jadwal acak karena batas jarak 90 menit dari Daily Reminder tidak berlaku.
      await rescheduleRandomStudyReminders(languageCode, force: true);
      return;
    }

    if (kIsWeb ||
        (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS)) {
      return;
    }
    if (!_isInitialized) return;

    // 2. Ambil Nama User (dari Supabase metadata atau fallback)
    String name = prefs.getString('display_name') ?? 'User';
    try {
      final user = Supabase.instance.client.auth.currentUser;
      final String? metaName =
          (user?.userMetadata?['display_name'] as String?)?.trim();
      if (metaName != null && metaName.isNotEmpty) {
        name = metaName;
      }
    } catch (_) {}

    // 3. Daftar Pesan (Bilingual & Randomized)
    final List<Map<String, String>> messages = [
      {
        'id':
            'Sempatkan 5 menit hari ini untuk kumpulkan XP dan jaga streak-mu. Ayo login sekarang! 🔥',
        'en':
            'Take 5 minutes today to collect XP and keep your streak. Log in now! 🔥',
      },
      {
        'id':
            '$name, ayo gapai impianmu ke Jepang! Tingkatkan skor belajarmu hari ini! 🇯🇵',
        'en':
            '$name, reach your dreams to Japan! Boost your learning score today! 🇯🇵',
      },
      {
        'id':
            'Waktunya asah kemampuan Bahasa Jepangmu, $name! XP tambahan menunggu! ✨',
        'en':
            'Time to sharpen your Japanese skills, $name! Bonus XP awaits! ✨',
      },
      {
        'id':
            'Okaeri $name! Mochi sudah menunggumu untuk menjaga streak belajarmu! 🍡',
        'en':
            'Okaeri $name! Mochi is waiting for you to keep your learning streak! 🍡',
      },
    ];

    final random = Random();
    final selectedMessage = messages[random.nextInt(messages.length)];

    final String title = languageCode == 'id'
        ? 'Waktunya Belajar, Pahlawan MIRAIku! 🎌'
        : 'Study Time, MIRAIku Hero! 🎌';

    final String body = selectedMessage[languageCode] ?? selectedMessage['en']!;

    // 4. Ambil waktu dari SharedPreferences
    final int hour = prefs.getInt('reminder_hour') ?? 19;
    final int minute = prefs.getInt('reminder_minute') ?? 0;

    final NotificationDetails notificationDetails = NotificationDetails(
      android: const AndroidNotificationDetails(
        'daily_study_channel',
        'Study Reminders',
        channelDescription: 'Notifikasi pengingat belajar harian',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
        styleInformation: BigTextStyleInformation(''),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        subtitle: languageCode == 'id' ? 'Waktunya Belajar!' : 'Study Time!',
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        subtitle: languageCode == 'id' ? 'Waktunya Belajar!' : 'Study Time!',
      ),
    );

    final tz.TZDateTime scheduledTime = _nextInstanceOfTime(hour, minute);

    // 5. Pilih mode jadwal Android yang kompatibel di semua versi & OEM
    AndroidScheduleMode scheduleMode =
        AndroidScheduleMode.inexactAllowWhileIdle;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        final androidImplementation =
            _notificationsPlugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        final bool canExact =
            await androidImplementation?.canScheduleExactNotifications() ??
                false;
        if (canExact) {
          scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
        }
      } catch (_) {}
    }

    try {
      await _notificationsPlugin.zonedSchedule(
        dailyReminderNotificationId,
        title,
        body,
        scheduledTime,
        notificationDetails,
        payload: 'home',
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Fallback ke inexactAllowWhileIdle jika perangkat OEM menolak exact alarm
      if (scheduleMode != AndroidScheduleMode.inexactAllowWhileIdle) {
        try {
          await _notificationsPlugin.zonedSchedule(
            dailyReminderNotificationId,
            title,
            body,
            scheduledTime,
            notificationDetails,
            payload: 'home',
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        } catch (_) {}
      }
    }

    // Pengingat Acak otomatis aktif selama izin notifikasi diizinkan; jadwalkan
    // ulang agar selalu menghormati jarak minimal 90 menit dari Daily Reminder.
    await rescheduleRandomStudyReminders(languageCode, force: true);
  }

  /// Membatalkan hanya notifikasi Daily Reminder (ID `0`) tanpa menyentuh
  /// notifikasi Pengingat Acak (`ID 100..106`).
  Future<void> cancelDailyStudyReminderOnly() async {
    if (!_isInitialized) return;
    if (kIsWeb ||
        (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS)) {
      return;
    }
    try {
      await _notificationsPlugin.cancel(dailyReminderNotificationId);
    } catch (_) {}
  }

  /// Menjadwalkan ulang notifikasi Pengingat Acak untuk 7 hari ke depan.
  /// Dilengkapi throttle 2 detik (kecuali `force: true`) agar tidak terjadi
  /// penjadwalan berulang yang berlebihan saat lifecycle berubah cepat.
  Future<List<PlannedRandomReminder>> rescheduleRandomStudyReminders(
    String languageCode, {
    bool force = false,
  }) async {
    final DateTime now = DateTime.now();
    if (!force &&
        _lastRandomRescheduleAt != null &&
        now.difference(_lastRandomRescheduleAt!) <
            const Duration(seconds: 2)) {
      return const <PlannedRandomReminder>[];
    }
    _lastRandomRescheduleAt = now;

    final bool hasPermission = await checkPermissionStatus();
    return _randomScheduler.rescheduleSevenDayReminders(
      isPermissionGranted: hasPermission,
      languageCode: languageCode,
    );
  }

  /// Membatalkan seluruh jadwal Pengingat Acak (`ID 100..106`) tanpa mematikan
  /// Daily Reminder (ID `0`).
  Future<void> cancelRandomStudyReminders() async {
    await _randomScheduler.cancelAllRandomReminders();
  }

  /// Dipanggil saat pengguna selesai belajar/kuis hari ini: membatalkan hanya
  /// notifikasi Pengingat Acak untuk sisa hari ini dan mempertahankan hari 1..6.
  Future<void> markStudiedTodayAndCancelTodayRandomReminder() async {
    await _randomScheduler.markStudiedTodayAndCancelToday();
  }

  /// Dipanggil saat bahasa aplikasi diubah agar seluruh pengingat aktif
  /// dijadwalkan ulang menggunakan teks bahasa baru.
  Future<void> onLanguageChanged(String languageCode) async {
    final bool hasPermission = await checkPermissionStatus();
    if (!hasPermission) return;

    final prefs = await SharedPreferences.getInstance();
    final bool isDailyOn = prefs.getBool('is_daily_reminder_on') ?? false;

    if (isDailyOn) {
      await scheduleDailyStudyReminder(languageCode);
    } else {
      await rescheduleRandomStudyReminders(languageCode, force: true);
    }
  }

  /// Membatalkan semua notifikasi (dipanggil saat logout, hapus akun, atau izin dicabut).
  Future<void> cancelAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(RandomReminderScheduler.prefKeyScheduledDateMap);
    } catch (_) {}
    if (!_isInitialized) return;
    if (kIsWeb ||
        (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS)) {
      return;
    }
    try {
      await _notificationsPlugin.cancelAll();
    } catch (_) {}
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
