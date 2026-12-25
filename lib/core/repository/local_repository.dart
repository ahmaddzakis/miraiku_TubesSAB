import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LocalRepository {
  static const String _pendingActionsKey = 'pending_sync_actions';
  static bool _isSyncing = false;
  static Future<bool>? _activeSyncFuture;
  static bool _hasPendingWhileSyncing = false;
  static int _retryCount = 0;
  static const int _maxRetries = 3;
  static DateTime? _nextAllowedRetry;
  static StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  /// When `true` (e.g. during ephemeral Developer Quick Login sessions),
  /// progress changes are kept in local cache only and never pushed to Supabase.
  static bool Function()? isCloudSyncDisabled;

  /// Optional test hook to intercept cloud metadata pushes without a live
  /// Supabase client (used in unit tests to verify queue serialization).
  @visibleForTesting
  static Future<void> Function(Map<String, dynamic> updateData)?
      debugCloudPushHandler;

  /// Indicates whether a cloud metadata update is currently in flight,
  /// allowing auth listeners to avoid redundant re-sync loops.
  static bool get isSyncing => _isSyncing;

  /// Resets in-memory sync throttling/test hooks between unit tests.
  @visibleForTesting
  static void resetSyncStateForTesting() {
    _isSyncing = false;
    _activeSyncFuture = null;
    _hasPendingWhileSyncing = false;
    _retryCount = 0;
    _nextAllowedRetry = null;
    debugCloudPushHandler = null;
  }

  /// Returns `true` if the offline sync queue currently contains a pending
  /// action for [key].
  static Future<bool> hasPendingKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> pending = prefs.getStringList(_pendingActionsKey) ?? [];
    for (final itemStr in pending) {
      try {
        final decoded = jsonDecode(itemStr) as Map<String, dynamic>;
        if (decoded['key'] == key) return true;
      } catch (_) {}
    }
    return false;
  }

  /// Removes any queued pending action for [key] without triggering a sync.
  ///
  /// Used after an authoritative server RPC (e.g. `acquire_avatar`) succeeds so
  /// a stale locally-queued value cannot overwrite the server's new balance.
  static Future<void> removePendingKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> pending = prefs.getStringList(_pendingActionsKey) ?? [];
    if (pending.isEmpty) return;

    final int beforeLen = pending.length;
    pending.removeWhere((itemStr) {
      try {
        final decoded = jsonDecode(itemStr) as Map<String, dynamic>;
        return decoded['key'] == key;
      } catch (_) {
        return false;
      }
    });

    if (pending.length != beforeLen) {
      if (pending.isEmpty) {
        await prefs.remove(_pendingActionsKey);
      } else {
        await prefs.setStringList(_pendingActionsKey, pending);
      }
    }
  }

  /// Immediately clears all queued offline sync actions and resets retry state
  /// (called upon logout or permanent account deletion so no stale action can
  /// ever push after the account is gone).
  static Future<void> clearPendingSyncQueue() async {
    _hasPendingWhileSyncing = false;
    _retryCount = 0;
    _nextAllowedRetry = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingActionsKey);
  }

  // --- 1. FALLBACK PATTERN: FETCH DATA ---
  static Future<Map<String, dynamic>> getUserProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (isCloudSyncDisabled?.call() == true) {
      return _getLocalCachedMetadata(prefs);
    }

    final SupabaseClient supabase;
    try {
      supabase = Supabase.instance.client;
    } catch (_) {
      return _getLocalCachedMetadata(prefs);
    }

    final user = supabase.auth.currentUser;

    if (user == null) return _getLocalCachedMetadata(prefs);

    try {
      // Attempt Supabase fetch only if a valid session exists
      if (supabase.auth.currentSession == null) {
        return _getLocalCachedMetadata(prefs);
      }
      final response = await supabase.auth.getUser();
      final meta = response.user?.userMetadata ?? {};

      // Update local cache on success
      await _cacheUserMetadata(meta);
      return meta;
    } catch (e) {
      debugPrint("Offline mode: Fetching from local cache.");
      // Fallback to local cache
      return _getLocalCachedMetadata(prefs);
    }
  }

  // --- 2. OFFLINE SYNC QUEUE: SAVE SINGLE OR BATCH ACTIONS ---
  static Future<void> queueAction(
    String key,
    dynamic value, {
    bool triggerSync = true,
  }) async {
    await queueActionsBatch({key: value}, triggerSync: triggerSync);
  }

  /// Enqueues multiple key-value pairs atomically into local cache and the
  /// persistent sync queue, then triggers a single non-throwing cloud sync.
  static Future<void> queueActionsBatch(
    Map<String, dynamic> actions, {
    bool triggerSync = true,
  }) async {
    if (actions.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();

    if (isCloudSyncDisabled?.call() == true) {
      for (final entry in actions.entries) {
        await _saveSingleCacheValue(prefs, entry.key, entry.value);
      }
      return;
    }

    final List<String> pending = prefs.getStringList(_pendingActionsKey) ?? [];

    // Parse existing pending items into a map keyed by action key (deduplicated)
    final Map<String, Map<String, dynamic>> pendingMap = {};
    for (final itemStr in pending) {
      try {
        final decoded = jsonDecode(itemStr) as Map<String, dynamic>;
        final k = decoded['key'] as String?;
        if (k != null) {
          pendingMap[k] = decoded;
        }
      } catch (_) {}
    }

    final String nowIso = DateTime.now().toIso8601String();

    for (final entry in actions.entries) {
      final String key = entry.key;
      final dynamic value = entry.value;

      // Save to local immediate cache for 0ms UI responsiveness
      await _saveSingleCacheValue(prefs, key, value);

      pendingMap[key] = {
        'key': key,
        'value': value,
        'timestamp': nowIso,
      };
    }

    final List<String> updatedPending =
        pendingMap.values.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList(_pendingActionsKey, updatedPending);

    if (triggerSync) {
      // Non-blocking sync; errors are handled internally without unhandled async exceptions
      unawaited(syncPendingActions());
    }
  }

  // --- 3. CONNECTIVITY SYNC LISTENER ---
  static void startSyncListener() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        debugPrint("Internet restored. Triggering sync...");
        // Reset backoff when network connectivity is explicitly restored
        _nextAllowedRetry = null;
        unawaited(syncPendingActions());
      }
    });
  }

  /// Synchronizes all queued offline actions to Supabase Auth user metadata.
  ///
  /// Returns `true` if the queue is empty or synced successfully, `false` if
  /// throttled, offline, or an error occurred. Never throws an unhandled
  /// exception on background/fire-and-forget invocations.
  static Future<bool> syncPendingActions({bool ignoreBackoff = false}) {
    if (isCloudSyncDisabled?.call() == true) {
      return Future<bool>.value(false);
    }
    if (_isSyncing) {
      _hasPendingWhileSyncing = true;
      return Future<bool>.value(false);
    }

    // Guard: Prevent rapid retries and respect exponential backoff
    if (!ignoreBackoff &&
        _nextAllowedRetry != null &&
        DateTime.now().isBefore(_nextAllowedRetry!)) {
      debugPrint("Sync throttled: Backoff active until $_nextAllowedRetry");
      return Future<bool>.value(false);
    }

    // Lock synchronously before the first `await` so concurrent callers
    // (including `flushQueue`) serialize reliably against this in-flight sync.
    _isSyncing = true;
    late final Future<bool> syncFuture;
    syncFuture = _runSyncPendingActions().whenComplete(() {
      if (identical(_activeSyncFuture, syncFuture)) {
        _activeSyncFuture = null;
      }
    });
    _activeSyncFuture = syncFuture;
    return syncFuture;
  }

  static Future<bool> _runSyncPendingActions() async {
    try {
      final pushHandler = debugCloudPushHandler;
      SupabaseClient? supabase;
      if (pushHandler == null) {
        try {
          supabase = Supabase.instance.client;
        } catch (_) {
          return false;
        }

        final session = supabase.auth.currentSession;
        final user = supabase.auth.currentUser;
        if (user == null || session == null || session.isExpired) {
          return false;
        }
      }

      final prefs = await SharedPreferences.getInstance();
      final List<String> pending = prefs.getStringList(_pendingActionsKey) ?? [];
      if (pending.isEmpty) return true;

      // Aggregate all pending changes into a single batch update to avoid rate limits
      final Map<String, dynamic> updateData = {};
      final Map<String, String?> sentTimestamps = {};
      for (final actionStr in pending) {
        try {
          final action = jsonDecode(actionStr) as Map<String, dynamic>;
          final key = action['key'] as String?;
          if (key != null) {
            updateData[key] = action['value'];
            sentTimestamps[key] = action['timestamp'] as String?;
          }
        } catch (_) {}
      }

      if (updateData.isEmpty) {
        await prefs.remove(_pendingActionsKey);
        return true;
      }

      if (pushHandler != null) {
        await pushHandler(Map<String, dynamic>.from(updateData));
      } else {
        await supabase!.auth.updateUser(UserAttributes(data: updateData));
      }

      // Remove only the keys that were included in this batch snapshot AND
      // were not replaced by a newer queued action while the push was in flight.
      final List<String> currentPending =
          prefs.getStringList(_pendingActionsKey) ?? [];
      currentPending.removeWhere((itemStr) {
        try {
          final decoded = jsonDecode(itemStr) as Map<String, dynamic>;
          final k = decoded['key'] as String?;
          if (k == null || !updateData.containsKey(k)) return false;
          final String? ts = decoded['timestamp'] as String?;
          return ts == sentTimestamps[k];
        } catch (_) {
          return true;
        }
      });

      if (currentPending.isEmpty) {
        await prefs.remove(_pendingActionsKey);
      } else {
        await prefs.setStringList(_pendingActionsKey, currentPending);
      }

      _retryCount = 0;
      _nextAllowedRetry = null;
      debugPrint("Sync successful: ${updateData.keys.length} actions pushed.");
      return true;
    } catch (e) {
      _retryCount++;
      debugPrint("Sync failed (Attempt $_retryCount/$_maxRetries): $e");

      if (_retryCount >= _maxRetries) {
        // Exponential/cooldown backoff: 2 minutes delay after max retries
        _nextAllowedRetry = DateTime.now().add(const Duration(minutes: 2));
        _retryCount = 0;
        debugPrint("Max sync retries reached. Backing off for 2 minutes.");
      }
      return false;
    } finally {
      _isSyncing = false;
      _activeSyncFuture = null;
      if (_hasPendingWhileSyncing) {
        _hasPendingWhileSyncing = false;
        // If new actions arrived while a sync was in progress and we did not fail,
        // schedule a follow-up sync for the remaining items.
        if (_retryCount == 0 && _nextAllowedRetry == null) {
          unawaited(syncPendingActions());
        }
      }
    }
  }

  /// Strictly awaits any in-flight cloud sync AND flushes all remaining pending
  /// actions to the cloud (e.g., before logout or before server-authoritative
  /// RPCs like `acquire_avatar`).
  static Future<void> flushQueue() async {
    // 1. Wait for any in-flight sync to settle so it cannot race with later RPCs.
    while (_activeSyncFuture != null) {
      await _activeSyncFuture;
    }

    // 2. Push any remaining pending actions now.
    final prefs = await SharedPreferences.getInstance();
    final List<String> pending = prefs.getStringList(_pendingActionsKey) ?? [];
    if (pending.isNotEmpty) {
      debugPrint("Flushing ${pending.length} pending actions...");
      await syncPendingActions(ignoreBackoff: true);
    }

    // 3. Await any follow-up sync scheduled inside `finally`.
    while (_activeSyncFuture != null) {
      await _activeSyncFuture;
    }
  }

  static Future<void> _saveSingleCacheValue(
    SharedPreferences prefs,
    String key,
    dynamic value,
  ) async {
    final cacheKey = 'cache_$key';
    if (value == null) {
      await prefs.remove(cacheKey);
    } else if (value is int) {
      await prefs.setInt(cacheKey, value);
    } else if (value is double) {
      await prefs.setDouble(cacheKey, value);
    } else if (value is String) {
      await prefs.setString(cacheKey, value);
    } else if (value is bool) {
      await prefs.setBool(cacheKey, value);
    } else if (value is List<String>) {
      await prefs.setStringList(cacheKey, value);
    } else if (value is List) {
      await prefs.setString(cacheKey, jsonEncode(value));
    }
  }

  /// Writes metadata key-value pairs into local `cache_*` keys without queueing
  /// a cloud sync request (useful when hydrating or persisting offline dev state).
  static Future<void> cacheMetadata(Map<String, dynamic> meta) =>
      _cacheUserMetadata(meta);

  // Helper: Cache metadata to SharedPreferences
  static Future<void> _cacheUserMetadata(Map<String, dynamic> meta) async {
    final prefs = await SharedPreferences.getInstance();
    for (final entry in meta.entries) {
      await _saveSingleCacheValue(prefs, entry.key, entry.value);
    }
  }

  // Helper: Get cached metadata
  static Map<String, dynamic> _getLocalCachedMetadata(SharedPreferences prefs) {
    final Map<String, dynamic> cache = {};
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith('cache_')) {
        final String cleanKey = key.replaceFirst('cache_', '');
        final Object? rawVal = prefs.get(key);
        if (cleanKey == 'simulation_history' && rawVal is String) {
          try {
            cache[cleanKey] = jsonDecode(rawVal);
          } catch (_) {
            cache[cleanKey] = [];
          }
        } else {
          cache[cleanKey] = rawVal;
        }
      }
    }
    return cache;
  }
}
