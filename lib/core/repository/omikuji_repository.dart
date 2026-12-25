import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../game_manager.dart';
import '../models/omikuji_models.dart';
import 'local_repository.dart';

/// Abstraction over Supabase RPCs for Daily Omikuji so repository logic is
/// cleanly unit-testable without live network calls.
abstract class OmikujiRemoteBackend {
  bool get hasActiveSession;
  Future<void> syncClientXpToServer(int clientXp);
  Future<OmikujiTodayStatus> fetchTodayStatus();
  Future<OmikujiClaimRecord> claimDailyOmikuji();
}

class SupabaseOmikujiBackend implements OmikujiRemoteBackend {
  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  bool get hasActiveSession {
    final client = _client;
    final session = client?.auth.currentSession;
    return client != null &&
        client.auth.currentUser != null &&
        session != null &&
        !session.isExpired;
  }

  @override
  Future<void> syncClientXpToServer(int clientXp) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null || clientXp <= 0) return;

    final int metaXp = (user.userMetadata?['gm_xp'] as num?)?.toInt() ?? 0;
    if (clientXp > metaXp) {
      await client.auth
          .updateUser(UserAttributes(data: {'gm_xp': clientXp}))
          .timeout(const Duration(seconds: 12));
    }
  }

  @override
  Future<OmikujiTodayStatus> fetchTodayStatus() async {
    final client = _client;
    if (client == null) {
      throw const AuthException('No active session', statusCode: '401');
    }

    final dynamic raw = await client
        .rpc('get_today_omikuji_status')
        .timeout(const Duration(seconds: 12));

    final Map<String, dynamic> data = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

    return OmikujiTodayStatus.fromMap(data, isFromCache: false);
  }

  @override
  Future<OmikujiClaimRecord> claimDailyOmikuji() async {
    final client = _client;
    if (client == null) {
      throw const AuthException('No active session', statusCode: '401');
    }

    final dynamic raw = await client
        .rpc('claim_daily_omikuji')
        .timeout(const Duration(seconds: 15));

    final Map<String, dynamic> data = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

    return OmikujiClaimRecord.fromMap(data);
  }
}

/// Manages Daily Omikuji wheel status, server-authoritative claims, idempotency,
/// `00:00 UTC` countdown clock-offset synchronization, and ephemeral local
/// simulation during Developer Quick Login sessions.
///
/// Online accounts ALWAYS validate the 1x/day limit and weighted draw on
/// Supabase (`00:00 UTC` server date). Offline claims are never queued.
class OmikujiRepository {
  static const String _claimDateKey = 'gm_omikuji_claim_date';
  static const String _claimTierKey = 'gm_omikuji_claim_tier';
  static const String _claimXpKey = 'gm_omikuji_claim_xp';
  static const String _claimNextResetKey = 'gm_omikuji_next_reset_at';
  static const String _legacyLastClaimKey = 'gm_last_daily_claim';

  static OmikujiRepository instance = OmikujiRepository();

  final OmikujiRemoteBackend _backend;
  final Future<bool> Function() _isOnlineCheck;
  final Future<void> Function() _flushQueue;
  final bool Function() _isDevSessionCheck;
  final DateTime Function() _nowUtc;
  final math.Random _devRandom;

  /// Reactive today status observed by the Profile card and wheel sheet.
  final ValueNotifier<OmikujiTodayStatus?> todayStatus =
      ValueNotifier<OmikujiTodayStatus?>(null);

  bool _isClaiming = false;

  /// Offset between server UTC clock and local device UTC clock
  /// (`serverNow - deviceNowUtc`), protecting the countdown against local
  /// device clock tampering.
  Duration _serverClockOffset = Duration.zero;

  OmikujiRepository({
    OmikujiRemoteBackend? backend,
    Future<bool> Function()? isOnlineCheck,
    Future<void> Function()? flushQueue,
    bool Function()? isDevSessionCheck,
    DateTime Function()? nowUtc,
    math.Random? devRandom,
  })  : _backend = backend ?? SupabaseOmikujiBackend(),
        _isOnlineCheck = isOnlineCheck ?? _defaultConnectivityCheck,
        _flushQueue = flushQueue ?? LocalRepository.flushQueue,
        _isDevSessionCheck =
            isDevSessionCheck ?? (() => GameManager.isDevSession),
        _nowUtc = nowUtc ?? (() => DateTime.now().toUtc()),
        _devRandom = devRandom ?? math.Random();

  bool get isClaiming => _isClaiming;

  /// Current `server_now - device_now` clock offset.
  Duration get serverClockOffset => _serverClockOffset;

  /// Estimated current UTC time on the server using the latest recorded
  /// `server_now` offset (falls back to device UTC when offline / no offset yet).
  DateTime get estimatedServerNowUtc => _nowUtc().toUtc().add(_serverClockOffset);

  static Future<bool> _defaultConnectivityCheck() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// Formats [utcTime] into a `YYYY-MM-DD` string in `UTC` (`00:00 UTC` boundary).
  static String utcDateString(DateTime utcTime) {
    final DateTime u = utcTime.toUtc();
    final String y = u.year.toString().padLeft(4, '0');
    final String m = u.month.toString().padLeft(2, '0');
    final String d = u.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Computes the next `00:00:00 UTC` timestamp strictly after [utcTime].
  /// Handles month-end and year-end rollovers automatically via [DateTime.utc].
  static DateTime nextUtcMidnight(DateTime utcTime) {
    final DateTime u = utcTime.toUtc();
    return DateTime.utc(u.year, u.month, u.day + 1);
  }

  /// Computes the next `00:00:00 UTC` timestamp for a given `YYYY-MM-DD` UTC
  /// date string, or falls back to [nextUtcMidnight] of [fallbackNowUtc].
  static DateTime nextUtcMidnightForDateString(
    String serverDate, {
    required DateTime fallbackNowUtc,
  }) {
    final List<String> parts = serverDate.trim().split('-');
    if (parts.length == 3) {
      final int? y = int.tryParse(parts[0]);
      final int? m = int.tryParse(parts[1]);
      final int? d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        return DateTime.utc(y, m, d + 1);
      }
    }
    return nextUtcMidnight(fallbackNowUtc);
  }

  /// Formats a remaining [Duration] as `HH:MM:SS` (clamped at `00:00:00`).
  static String formatCountdownHhMmSs(Duration remaining) {
    final int totalSeconds = remaining.inSeconds <= 0 ? 0 : remaining.inSeconds;
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    final String hh = hours.toString().padLeft(2, '0');
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  /// Computes the remaining duration until the next `00:00 UTC` reset using
  /// the server-synchronized clock ([estimatedServerNowUtc]).
  Duration remainingUntilNextReset({OmikujiTodayStatus? status}) {
    final OmikujiTodayStatus? effectiveStatus = status ?? todayStatus.value;
    final DateTime nowServer = estimatedServerNowUtc;
    final DateTime targetReset = effectiveStatus?.nextResetAt?.toUtc() ??
        (effectiveStatus != null && effectiveStatus.serverDate.isNotEmpty
            ? nextUtcMidnightForDateString(
                effectiveStatus.serverDate,
                fallbackNowUtc: nowServer,
              )
            : nextUtcMidnight(nowServer));
    final Duration diff = targetReset.difference(nowServer);
    return diff.isNegative ? Duration.zero : diff;
  }

  void _syncServerClockOffset(DateTime? serverNow) {
    if (serverNow == null) return;
    _serverClockOffset = serverNow.toUtc().difference(_nowUtc().toUtc());
  }

  /// Clears in-memory status (called during logout / Dev Quick Login reset).
  void resetMemoryState() {
    _isClaiming = false;
    _serverClockOffset = Duration.zero;
    todayStatus.value = null;
  }

  /// Checks whether the device currently has network connectivity.
  Future<bool> isOnline() => _isOnlineCheck();

  /// Loads today's Omikuji status.
  ///
  /// - In Developer Quick Login: reads ephemeral local status (reset on logout).
  /// - In authenticated online mode: queries server `get_today_omikuji_status()`
  ///   so the `00:00 UTC` server date and `server_now` clock offset are authoritative.
  /// - When offline: falls back to local read-only display cache.
  Future<OmikujiTodayStatus> loadTodayStatus({bool forceRefresh = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final OmikujiTodayStatus cached = _readCachedStatus(prefs);
    todayStatus.value = cached;

    if (!forceRefresh || _isDevSessionCheck() || !_backend.hasActiveSession) {
      return cached;
    }

    final bool online = await _isOnlineCheck();
    if (!online) {
      return cached;
    }

    try {
      final OmikujiTodayStatus remote = await _backend.fetchTodayStatus();
      _syncServerClockOffset(remote.serverNow);

      final DateTime nowServer = remote.serverNow ?? estimatedServerNowUtc;
      final DateTime nextReset = remote.nextResetAt ??
          nextUtcMidnightForDateString(
            remote.serverDate,
            fallbackNowUtc: nowServer,
          );

      final OmikujiTodayStatus normalizedRemote = OmikujiTodayStatus(
        serverDate: remote.serverDate.isNotEmpty
            ? remote.serverDate
            : utcDateString(nowServer),
        claimed: remote.claimed,
        tier: remote.tier,
        xpAwarded: remote.xpAwarded,
        serverNow: nowServer,
        nextResetAt: nextReset,
        isFromCache: false,
      );

      if (normalizedRemote.claimed && normalizedRemote.tier != null) {
        await _persistLocalClaim(
          prefs,
          claimDate: normalizedRemote.serverDate,
          tier: normalizedRemote.tier!,
          xpAwarded: normalizedRemote.xpAwarded,
          nextResetAt: nextReset,
        );
      } else {
        await _clearLocalClaim(prefs);
      }
      todayStatus.value = normalizedRemote;
      return normalizedRemote;
    } catch (_) {
      final OmikujiTodayStatus refreshedCache = _readCachedStatus(prefs);
      todayStatus.value = refreshedCache;
      return refreshedCache;
    }
  }

  /// Claims today's Daily Omikuji spin.
  ///
  /// - Online authenticated accounts: requires internet, calls atomic idempotent
  ///   RPC `claim_daily_omikuji()`, never enqueues offline claims.
  /// - Developer Quick Login: runs an ephemeral local weighted 8-slice draw
  ///   (matching the exact 1/2/2/3 probabilities) that resets on logout.
  /// - If [applyXpImmediately] is `false`, local `SharedPreferences` is updated
  ///   immediately for crash safety while `globalXP.value` is deferred until
  ///   [commitDisplayXp] is called (e.g., when the result dialog closes).
  Future<OmikujiClaimResult> claimDailyOmikuji({
    bool applyXpImmediately = true,
  }) async {
    if (_isClaiming) {
      return OmikujiClaimResult.failure(OmikujiErrorCode.alreadyInProgress);
    }

    _isClaiming = true;
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Ephemeral Developer Quick Login mode (no Supabase session)
      if (_isDevSessionCheck()) {
        return await _claimDevEphemeral(
          prefs,
          applyXpImmediately: applyXpImmediately,
        );
      }

      // 2. Online requirement (never queue offline claims)
      final bool online = await _isOnlineCheck();
      if (!online) {
        return OmikujiClaimResult.failure(OmikujiErrorCode.offline);
      }

      // 3. Require valid Supabase session
      if (!_backend.hasActiveSession) {
        return OmikujiClaimResult.failure(OmikujiErrorCode.sessionExpired);
      }

      // 4. Flush pending gameplay XP before server reads current balance
      try {
        await _flushQueue();
        await _backend.syncClientXpToServer(globalXP.value);
      } catch (_) {
        // Non-fatal: proceed to server RPC which locks and reads authoritative XP
      }

      // 5. Execute atomic, idempotent server RPC
      final OmikujiClaimRecord record = await _backend.claimDailyOmikuji();
      _syncServerClockOffset(record.serverNow);

      final DateTime nowServer = record.serverNow ?? estimatedServerNowUtc;
      final String resolvedDate = record.claimDate.isNotEmpty
          ? record.claimDate
          : utcDateString(nowServer);
      final DateTime nextReset = record.nextResetAt ??
          nextUtcMidnightForDateString(
            resolvedDate,
            fallbackNowUtc: nowServer,
          );

      await _persistLocalClaim(
        prefs,
        claimDate: resolvedDate,
        tier: record.tier,
        xpAwarded: record.xpAwarded,
        nextResetAt: nextReset,
      );

      // Persist authoritative server XP immediately for crash resilience
      await prefs.setInt('gm_xp', record.newXp);
      await prefs.setInt('cache_gm_xp', record.newXp);

      if (applyXpImmediately) {
        globalXP.value = record.newXp;
      }

      todayStatus.value = OmikujiTodayStatus(
        serverDate: resolvedDate,
        claimed: true,
        tier: record.tier,
        xpAwarded: record.xpAwarded,
        serverNow: nowServer,
        nextResetAt: nextReset,
        isFromCache: false,
      );

      return OmikujiClaimResult.success(record);
    } on AuthException {
      return OmikujiClaimResult.failure(OmikujiErrorCode.sessionExpired);
    } on PostgrestException catch (pgErr) {
      final String upper = pgErr.message.toUpperCase();
      if (upper.contains('AUTH_REQUIRED') ||
          upper.contains('JWT') ||
          pgErr.code == '42501' ||
          pgErr.code == 'PGRST301') {
        return OmikujiClaimResult.failure(OmikujiErrorCode.sessionExpired);
      }
      return OmikujiClaimResult.failure(OmikujiErrorCode.serverError);
    } on TimeoutException {
      return OmikujiClaimResult.failure(OmikujiErrorCode.networkTimeout);
    } on SocketException {
      return OmikujiClaimResult.failure(OmikujiErrorCode.networkTimeout);
    } catch (_) {
      return OmikujiClaimResult.failure(OmikujiErrorCode.unknown);
    } finally {
      _isClaiming = false;
    }
  }

  /// Commits the authoritative [newXp] to the reactive [globalXP] header
  /// notifier (used when deferring the header animation until result dialog closes).
  void commitDisplayXp(int newXp) {
    if (newXp >= 0 && globalXP.value != newXp) {
      globalXP.value = newXp;
    }
  }

  Future<OmikujiClaimResult> _claimDevEphemeral(
    SharedPreferences prefs, {
    required bool applyXpImmediately,
  }) async {
    final DateTime nowServer = estimatedServerNowUtc;
    final String today = utcDateString(nowServer);
    final DateTime nextReset = nextUtcMidnight(nowServer);
    final String? cachedDate = prefs.getString(_claimDateKey);
    final OmikujiTier? cachedTier = OmikujiTier.tryParse(
      prefs.getString(_claimTierKey),
    );
    final int cachedXpAwarded = prefs.getInt(_claimXpKey) ?? 0;

    if (cachedDate == today && cachedTier != null) {
      final record = OmikujiClaimRecord(
        claimDate: today,
        tier: cachedTier,
        xpAwarded: cachedXpAwarded > 0 ? cachedXpAwarded : cachedTier.xpReward,
        newXp: globalXP.value,
        alreadyClaimed: true,
        serverNow: nowServer,
        nextResetAt: nextReset,
      );
      todayStatus.value = OmikujiTodayStatus(
        serverDate: today,
        claimed: true,
        tier: record.tier,
        xpAwarded: record.xpAwarded,
        serverNow: nowServer,
        nextResetAt: nextReset,
        isFromCache: true,
      );
      return OmikujiClaimResult.success(record);
    }

    // Fair 8-slice draw identical to server distribution
    final int roll = _devRandom.nextInt(OmikujiWheelConfig.sliceCount);
    final OmikujiTier tier = OmikujiWheelConfig.slices[roll].tier;
    final int xpAwarded = tier.xpReward;
    final int newXp = globalXP.value + xpAwarded;

    await _persistLocalClaim(
      prefs,
      claimDate: today,
      tier: tier,
      xpAwarded: xpAwarded,
      nextResetAt: nextReset,
    );
    await prefs.setInt('gm_xp', newXp);
    await prefs.setInt('cache_gm_xp', newXp);

    if (applyXpImmediately) {
      globalXP.value = newXp;
    }

    final record = OmikujiClaimRecord(
      claimDate: today,
      tier: tier,
      xpAwarded: xpAwarded,
      newXp: newXp,
      alreadyClaimed: false,
      serverNow: nowServer,
      nextResetAt: nextReset,
    );

    todayStatus.value = OmikujiTodayStatus(
      serverDate: today,
      claimed: true,
      tier: tier,
      xpAwarded: xpAwarded,
      serverNow: nowServer,
      nextResetAt: nextReset,
      isFromCache: true,
    );

    return OmikujiClaimResult.success(record);
  }

  OmikujiTodayStatus _readCachedStatus(SharedPreferences prefs) {
    final DateTime nowServer = estimatedServerNowUtc;
    final String today = utcDateString(nowServer);
    final String? cachedDate = prefs.getString(_claimDateKey);
    final OmikujiTier? cachedTier = OmikujiTier.tryParse(
      prefs.getString(_claimTierKey),
    );
    final int cachedXp = prefs.getInt(_claimXpKey) ?? 0;
    final String? cachedResetRaw = prefs.getString(_claimNextResetKey);
    final DateTime? cachedNextReset = cachedResetRaw != null
        ? DateTime.tryParse(cachedResetRaw)?.toUtc()
        : null;

    if (cachedDate == today && cachedTier != null) {
      final DateTime effectiveNextReset =
          cachedNextReset != null && cachedNextReset.isAfter(nowServer)
              ? cachedNextReset
              : nextUtcMidnightForDateString(today, fallbackNowUtc: nowServer);
      return OmikujiTodayStatus(
        serverDate: today,
        claimed: true,
        tier: cachedTier,
        xpAwarded: cachedXp > 0 ? cachedXp : cachedTier.xpReward,
        serverNow: nowServer,
        nextResetAt: effectiveNextReset,
        isFromCache: true,
      );
    }

    return OmikujiTodayStatus(
      serverDate: today,
      claimed: false,
      serverNow: nowServer,
      nextResetAt: nextUtcMidnight(nowServer),
      isFromCache: true,
    );
  }

  Future<void> _persistLocalClaim(
    SharedPreferences prefs, {
    required String claimDate,
    required OmikujiTier tier,
    required int xpAwarded,
    required DateTime nextResetAt,
  }) async {
    await prefs.setString(_claimDateKey, claimDate);
    await prefs.setString(_claimTierKey, tier.code);
    await prefs.setInt(_claimXpKey, xpAwarded);
    await prefs.setString(
      _claimNextResetKey,
      nextResetAt.toUtc().toIso8601String(),
    );
    await prefs.setString(_legacyLastClaimKey, claimDate);
  }

  Future<void> _clearLocalClaim(SharedPreferences prefs) async {
    await prefs.remove(_claimDateKey);
    await prefs.remove(_claimTierKey);
    await prefs.remove(_claimXpKey);
    await prefs.remove(_claimNextResetKey);
  }
}
