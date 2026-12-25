import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../game_manager.dart';
import '../models/avatar_item.dart';
import 'local_repository.dart';

/// Typed, user-safe error codes mapped to localized UI messages.
/// Raw server exceptions or stack traces are never shown to users.
enum AvatarErrorCode {
  insufficientXp,
  alreadyOwned,
  notOwned,
  notFound,
  miraiAchievementRequired,
  offline,
  sessionExpired,
  devSessionUnavailable,
  busy,
  network,
  serverError,
  unknown,
}

/// Snapshot of catalog, ownership, and currently selected avatar.
class AvatarSyncState {
  final List<AvatarItem> catalog;
  final Set<String> ownedIds;
  final String? selectedAvatarId;
  final bool isFromCache;

  const AvatarSyncState({
    required this.catalog,
    required this.ownedIds,
    required this.selectedAvatarId,
    this.isFromCache = false,
  });
}

/// Result of claiming (`free1`) or purchasing (`premium1`–`premium5`) an avatar.
class AvatarAcquireResult {
  final bool isSuccess;
  final String? avatarId;
  final int? newXp;
  final int pricePaid;
  final bool alreadyOwned;
  final AvatarErrorCode? errorCode;
  final int? requiredXp;
  final int? availableXp;

  const AvatarAcquireResult._({
    required this.isSuccess,
    this.avatarId,
    this.newXp,
    this.pricePaid = 0,
    this.alreadyOwned = false,
    this.errorCode,
    this.requiredXp,
    this.availableXp,
  });

  factory AvatarAcquireResult.success({
    required String avatarId,
    required int newXp,
    required int pricePaid,
    bool alreadyOwned = false,
  }) {
    return AvatarAcquireResult._(
      isSuccess: true,
      avatarId: avatarId,
      newXp: newXp,
      pricePaid: pricePaid,
      alreadyOwned: alreadyOwned,
    );
  }

  factory AvatarAcquireResult.failure(
    AvatarErrorCode code, {
    int? requiredXp,
    int? availableXp,
  }) {
    return AvatarAcquireResult._(
      isSuccess: false,
      errorCode: code,
      requiredXp: requiredXp,
      availableXp: availableXp,
    );
  }
}

/// Result of selecting an owned avatar (or `null` to revert to initials).
class AvatarSelectResult {
  final bool isSuccess;
  final String? selectedAvatarId;
  final bool syncedToServer;
  final AvatarErrorCode? errorCode;

  const AvatarSelectResult._({
    required this.isSuccess,
    this.selectedAvatarId,
    this.syncedToServer = false,
    this.errorCode,
  });

  factory AvatarSelectResult.success({
    required String? selectedAvatarId,
    required bool syncedToServer,
  }) {
    return AvatarSelectResult._(
      isSuccess: true,
      selectedAvatarId: selectedAvatarId,
      syncedToServer: syncedToServer,
    );
  }

  factory AvatarSelectResult.failure(AvatarErrorCode code) {
    return AvatarSelectResult._(
      isSuccess: false,
      errorCode: code,
    );
  }
}

/// Server-returned payload for `acquire_avatar` RPC.
class RemoteAcquireResponse {
  final String avatarId;
  final int newXp;
  final int pricePaid;
  final bool alreadyOwned;

  const RemoteAcquireResponse({
    required this.avatarId,
    required this.newXp,
    required this.pricePaid,
    required this.alreadyOwned,
  });
}

/// Abstraction over Supabase backend calls to enable deterministic unit tests.
abstract class AvatarRemoteBackend {
  bool get hasActiveSession;
  Future<int?> fetchAuthoritativeXp();
  Future<void> syncClientXpToServer(int clientXp);
  Future<void> refreshAuthSession();
  Future<List<AvatarItem>> fetchCatalog();
  Future<Set<String>> fetchOwnedAvatarIds();
  Future<String?> fetchSelectedAvatarId();
  Future<RemoteAcquireResponse> acquireAvatar(String avatarId);
  Future<String?> selectAvatar(String? avatarId);
}

/// Default production backend backed by Supabase tables + `SECURITY DEFINER` RPCs.
class SupabaseAvatarBackend implements AvatarRemoteBackend {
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
    return client?.auth.currentUser != null &&
        session != null &&
        !session.isExpired;
  }

  @override
  Future<int?> fetchAuthoritativeXp() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    int? profileXp;
    try {
      final Map<String, dynamic>? row = await client
          .from('profiles')
          .select('gm_xp')
          .eq('id', user.id)
          .maybeSingle()
          .timeout(const Duration(seconds: 10));
      if (row != null && row['gm_xp'] != null) {
        profileXp = (row['gm_xp'] as num).toInt();
      }
    } catch (_) {}

    int? serverMetaXp;
    try {
      final response = await client.auth
          .getUser()
          .timeout(const Duration(seconds: 10));
      final Object? rawMetaXp = response.user?.userMetadata?['gm_xp'];
      if (rawMetaXp is num) {
        serverMetaXp = rawMetaXp.toInt();
      }
    } catch (_) {}

    // If neither live server query succeeded, return null so local state is preserved.
    if (profileXp == null && serverMetaXp == null) return null;

    // Prefer `public.profiles.gm_xp` as the single authoritative server source.
    // Fall back to live server `auth.getUser()` metadata only if `profiles.gm_xp`
    // is unavailable or uninitialized at 0 before the metadata-sync migration runs.
    // Never read stale disk-cached `client.auth.currentUser` and never apply `max()`.
    if (profileXp != null) {
      if (profileXp == 0 && (serverMetaXp ?? 0) > 0) {
        return serverMetaXp;
      }
      return profileXp;
    }
    return serverMetaXp;
  }

  @override
  Future<void> syncClientXpToServer(int clientXp) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null || clientXp <= 0) return;

    // Check fresh server metadata before deciding whether an unsynced legacy
    // account or pending offline XP needs to be pushed to the server.
    int serverMetaXp = 0;
    try {
      final response = await client.auth
          .getUser()
          .timeout(const Duration(seconds: 10));
      serverMetaXp =
          (response.user?.userMetadata?['gm_xp'] as num?)?.toInt() ?? 0;
    } catch (_) {
      serverMetaXp = (user.userMetadata?['gm_xp'] as num?)?.toInt() ?? 0;
    }

    final bool hasPendingXp = await LocalRepository.hasPendingKey('gm_xp');
    if (serverMetaXp == 0 || (hasPendingXp && clientXp > serverMetaXp)) {
      await client.auth
          .updateUser(UserAttributes(data: {'gm_xp': clientXp}))
          .timeout(const Duration(seconds: 12));
    }
  }

  @override
  Future<void> refreshAuthSession() async {
    final client = _client;
    if (client == null || client.auth.currentSession == null) return;
    try {
      await client.auth
          .refreshSession()
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      // Non-fatal: server DB and local SharedPreferences already persist the
      // authoritative post-purchase XP balance.
    }
  }

  @override
  Future<List<AvatarItem>> fetchCatalog() async {
    final client = _client;
    if (client == null) return AvatarCatalog.defaultItems;

    final List<dynamic> rows = await client
        .from('avatars')
        .select(
          'id, name_id, name_en, tier, price_xp, asset_path, sort_order, is_active',
        )
        .eq('is_active', true)
        .order('sort_order', ascending: true)
        .timeout(const Duration(seconds: 15));

    final List<AvatarItem> parsed = rows
        .whereType<Map<String, dynamic>>()
        .map(AvatarItem.fromMap)
        .where((item) => item.id.isNotEmpty && item.assetPath.isNotEmpty)
        .toList();

    return parsed.isNotEmpty
        ? AvatarCatalog.sorted(parsed)
        : AvatarCatalog.defaultItems;
  }

  @override
  Future<Set<String>> fetchOwnedAvatarIds() async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return <String>{};

    final List<dynamic> rows = await client
        .from('user_avatars')
        .select('avatar_id')
        .eq('user_id', userId)
        .timeout(const Duration(seconds: 15));

    return rows
        .whereType<Map<String, dynamic>>()
        .map((row) => (row['avatar_id'] as String?)?.trim() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  @override
  Future<String?> fetchSelectedAvatarId() async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return null;

    final Map<String, dynamic>? row = await client
        .from('profiles')
        .select('avatar_id')
        .eq('id', userId)
        .maybeSingle()
        .timeout(const Duration(seconds: 15));

    final String? raw = (row?['avatar_id'] as String?)?.trim();
    return (raw != null && raw.isNotEmpty) ? raw : null;
  }

  @override
  Future<RemoteAcquireResponse> acquireAvatar(String avatarId) async {
    final client = _client;
    if (client == null) {
      throw const AuthException('No active session', statusCode: '401');
    }

    final dynamic raw = await client
        .rpc('acquire_avatar', params: {'p_avatar_id': avatarId})
        .timeout(const Duration(seconds: 20));

    final Map<String, dynamic> data = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

    return RemoteAcquireResponse(
      avatarId: (data['avatar_id'] as String?)?.trim().isNotEmpty == true
          ? (data['avatar_id'] as String).trim()
          : avatarId,
      newXp: (data['new_xp'] as num?)?.toInt() ?? globalXP.value,
      pricePaid: (data['price_paid'] as num?)?.toInt() ?? 0,
      alreadyOwned: data['already_owned'] as bool? ?? false,
    );
  }

  @override
  Future<String?> selectAvatar(String? avatarId) async {
    final client = _client;
    if (client == null) {
      throw const AuthException('No active session', statusCode: '401');
    }

    final dynamic raw = await client
        .rpc('select_avatar', params: {'p_avatar_id': avatarId})
        .timeout(const Duration(seconds: 15));

    if (raw is Map) {
      final String? id = (raw['avatar_id'] as String?)?.trim();
      return (id != null && id.isNotEmpty) ? id : null;
    }
    return avatarId;
  }
}

/// Manages collectible avatar catalog, ownership caching, server-validated
/// XP purchases/claims, and equipped avatar selection.
class AvatarRepository {
  static const String _ownedIdsKey = 'gm_owned_avatar_ids';
  static const String _selectedIdKey = 'gm_avatar_id';
  static const String _pendingSelectionKey = 'gm_pending_avatar_selection';
  static const String _catalogCacheKey = 'cache_avatar_catalog_v2';
  static const String _clearMarker = '__CLEAR__';

  static AvatarRepository instance = AvatarRepository();

  final AvatarRemoteBackend _backend;
  final Future<bool> Function() _isOnlineCheck;
  final Future<void> Function() _flushQueue;
  final bool Function() _isDevSessionCheck;

  List<AvatarItem> _cachedCatalog = AvatarCatalog.defaultItems;
  bool _isAcquiring = false;

  AvatarRepository({
    AvatarRemoteBackend? backend,
    Future<bool> Function()? isOnlineCheck,
    Future<void> Function()? flushQueue,
    bool Function()? isDevSessionCheck,
  })  : _backend = backend ?? SupabaseAvatarBackend(),
        _isOnlineCheck = isOnlineCheck ?? _defaultConnectivityCheck,
        _flushQueue = flushQueue ?? LocalRepository.flushQueue,
        _isDevSessionCheck = isDevSessionCheck ?? (() => GameManager.isDevSession);

  bool get isAcquiring => _isAcquiring;

  List<AvatarItem> get currentCatalog => List<AvatarItem>.unmodifiable(
        _cachedCatalog,
      );

  /// Resets in-memory catalog and acquisition lock (called on logout or account deletion).
  void resetMemoryState() {
    _isAcquiring = false;
    _cachedCatalog = AvatarCatalog.defaultItems;
  }

  static Future<bool> _defaultConnectivityCheck() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// Loads catalog, owned avatar IDs, and selected avatar ID.
  ///
  /// Offline-first: hydrates from local cache immediately so already-owned
  /// avatars remain visible offline, then refreshes from Supabase when online.
  Future<AvatarSyncState> loadAvatarState({bool forceRefresh = true}) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Hydrate local cache immediately (only populate globalXP if not yet hydrated)
    final int cachedLocalXp =
        prefs.getInt('gm_xp') ?? prefs.getInt('cache_gm_xp') ?? 0;
    if (globalXP.value == 0 && cachedLocalXp > 0) {
      globalXP.value = cachedLocalXp;
    }

    final List<AvatarItem> localCatalog = _readCachedCatalog(prefs);
    final Set<String> localOwned =
        (prefs.getStringList(_ownedIdsKey) ?? <String>[]).toSet();

    // If user already claimed the Mirai achievement locally, ensure the Mirai avatar is in localOwned
    final bool miraiClaimedLocal =
        prefs.getBool('ach_mirai') == true ||
        prefs.getBool('cache_ach_mirai') == true;
    if (miraiClaimedLocal) {
      localOwned.add(AvatarCatalog.miraiAchievementAvatarId);
    }

    final String? localSelected = _normalizeAvatarId(
      prefs.getString(_selectedIdKey) ?? globalAvatarId.value,
    );

    _cachedCatalog = localCatalog;
    globalOwnedAvatarIds.value = Set<String>.unmodifiable(localOwned);
    if (localSelected == null || localOwned.contains(localSelected)) {
      globalAvatarId.value = localSelected;
    }

    if (!forceRefresh || _isDevSessionCheck() || !_backend.hasActiveSession) {
      return AvatarSyncState(
        catalog: localCatalog,
        ownedIds: localOwned,
        selectedAvatarId: globalAvatarId.value,
        isFromCache: true,
      );
    }

    final bool isOnline = await _isOnlineCheck();
    if (!isOnline) {
      return AvatarSyncState(
        catalog: localCatalog,
        ownedIds: localOwned,
        selectedAvatarId: globalAvatarId.value,
        isFromCache: true,
      );
    }

    // 2. Push any pending offline actions & pending selection first
    await _flushQueue();
    await _syncPendingSelectionIfNeeded(prefs);

    // 3. Refresh authoritative catalog, ownership, selected avatar, and XP from Supabase
    try {
      final results = await Future.wait<dynamic>([
        _backend.fetchCatalog(),
        _backend.fetchOwnedAvatarIds(),
        _backend.fetchSelectedAvatarId(),
        _backend.fetchAuthoritativeXp(),
      ]);

      final List<AvatarItem> remoteCatalog = results[0] as List<AvatarItem>;
      final Set<String> remoteOwned = <String>{
        ...(results[1] as Set<String>),
        if (miraiClaimedLocal) AvatarCatalog.miraiAchievementAvatarId,
      };
      final String? remoteSelectedRaw = _normalizeAvatarId(
        results[2] as String?,
      );
      final int? remoteXp = results[3] as int?;
      final bool hasPendingXp = await LocalRepository.hasPendingKey('gm_xp');
      if (remoteXp != null && !hasPendingXp) {
        globalXP.value = remoteXp;
        await prefs.setInt('gm_xp', remoteXp);
        await prefs.setInt('cache_gm_xp', remoteXp);
      }

      final String? verifiedSelected =
          (remoteSelectedRaw != null && remoteOwned.contains(remoteSelectedRaw))
              ? remoteSelectedRaw
              : null;

      _cachedCatalog = remoteCatalog;
      globalOwnedAvatarIds.value = Set<String>.unmodifiable(remoteOwned);
      globalAvatarId.value = verifiedSelected;

      await _writeCachedCatalog(prefs, remoteCatalog);
      await prefs.setStringList(_ownedIdsKey, remoteOwned.toList());
      await _writeSelectedAvatarLocal(prefs, verifiedSelected);

      return AvatarSyncState(
        catalog: remoteCatalog,
        ownedIds: remoteOwned,
        selectedAvatarId: verifiedSelected,
        isFromCache: false,
      );
    } catch (_) {
      return AvatarSyncState(
        catalog: localCatalog,
        ownedIds: localOwned,
        selectedAvatarId: globalAvatarId.value,
        isFromCache: true,
      );
    }
  }

  /// Claims a free avatar (`free1`) or purchases a paid avatar (`premium1`–`premium5`)
  /// using server-validated XP deduction.
  ///
  /// Requires an active internet connection and authenticated session.
  /// Never queues offline purchases (prevents negative or double XP deduction).
  Future<AvatarAcquireResult> acquireAvatar(String avatarId) async {
    if (_isAcquiring) {
      return AvatarAcquireResult.failure(AvatarErrorCode.busy);
    }

    final String normalizedId = avatarId.trim();
    final AvatarItem? item = _findItemInCatalog(normalizedId);
    if (item == null || !item.isActive) {
      return AvatarAcquireResult.failure(AvatarErrorCode.notFound);
    }

    if (_isDevSessionCheck()) {
      return AvatarAcquireResult.failure(AvatarErrorCode.devSessionUnavailable);
    }

    // Fast-fail if already owned locally (idempotent protection)
    if (globalOwnedAvatarIds.value.contains(normalizedId)) {
      return AvatarAcquireResult.failure(AvatarErrorCode.alreadyOwned);
    }

    // Fast-fail if offline — never enqueue XP purchases offline
    final bool isOnline = await _isOnlineCheck();
    if (!isOnline) {
      return AvatarAcquireResult.failure(AvatarErrorCode.offline);
    }

    if (!_backend.hasActiveSession) {
      return AvatarAcquireResult.failure(AvatarErrorCode.sessionExpired);
    }

    final prefs = await SharedPreferences.getInstance();
    final int savedLocalXp =
        prefs.getInt('gm_xp') ?? prefs.getInt('cache_gm_xp') ?? 0;
    if (globalXP.value == 0 && savedLocalXp > 0) {
      globalXP.value = savedLocalXp;
    }
    final int currentClientXp = globalXP.value;

    // Mirai tier avatar can ONLY be unlocked when all 4 Learning Path unit tests are completed
    if (item.isMiraiAchievementReward && !_hasCompletedAllUnits(prefs)) {
      return AvatarAcquireResult.failure(
        AvatarErrorCode.miraiAchievementRequired,
      );
    }

    // Fast-fail local XP check (server still validates authoritatively)
    if (!item.isFree &&
        !item.isMiraiAchievementReward &&
        currentClientXp < item.priceXp) {
      return AvatarAcquireResult.failure(
        AvatarErrorCode.insufficientXp,
        requiredXp: item.priceXp,
        availableXp: currentClientXp,
      );
    }

    _isAcquiring = true;
    try {
      // 1. Strictly await any in-flight sync & flush queued offline actions first
      await _flushQueue();

      // 2. Sync legacy unsynced client XP if needed before RPC reads server balance
      await _backend.syncClientXpToServer(currentClientXp);

      // 3. Execute atomic server-validated purchase/claim RPC
      final RemoteAcquireResponse response = await _backend.acquireAvatar(
        normalizedId,
      );

      // 4. Commit authoritative server XP to memory & local storage, clear any
      //    stale queued XP entry, and refresh the local Auth session JWT so
      //    `auth.currentUser.userMetadata['gm_xp']` matches `response.newXp`.
      globalXP.value = response.newXp;
      await prefs.setInt('gm_xp', response.newXp);
      await prefs.setInt('cache_gm_xp', response.newXp);
      await LocalRepository.removePendingKey('gm_xp');
      await _backend.refreshAuthSession();

      // Persist updated ownership set
      final Set<String> updatedOwned = <String>{
        ...globalOwnedAvatarIds.value,
        response.avatarId,
      };
      globalOwnedAvatarIds.value = Set<String>.unmodifiable(updatedOwned);
      await prefs.setStringList(_ownedIdsKey, updatedOwned.toList());

      if (response.alreadyOwned) {
        return AvatarAcquireResult.failure(AvatarErrorCode.alreadyOwned);
      }

      return AvatarAcquireResult.success(
        avatarId: response.avatarId,
        newXp: response.newXp,
        pricePaid: response.pricePaid,
        alreadyOwned: false,
      );
    } on PostgrestException catch (pgErr) {
      return _mapPostgrestAcquireError(pgErr, item);
    } on AuthException {
      return AvatarAcquireResult.failure(AvatarErrorCode.sessionExpired);
    } on TimeoutException {
      return AvatarAcquireResult.failure(AvatarErrorCode.network);
    } on SocketException {
      return AvatarAcquireResult.failure(AvatarErrorCode.network);
    } catch (_) {
      return AvatarAcquireResult.failure(AvatarErrorCode.serverError);
    } finally {
      _isAcquiring = false;
    }
  }

  /// Selects an already-owned avatar (or `null` to revert to initials fallback).
  ///
  /// Enforces ownership locally AND via server-side `select_avatar` RPC.
  Future<AvatarSelectResult> selectAvatar(String? avatarId) async {
    final String? normalizedId = _normalizeAvatarId(avatarId);

    // Ownership guard (null is always allowed to revert to initials)
    if (normalizedId != null) {
      if (_findItemInCatalog(normalizedId) == null) {
        return AvatarSelectResult.failure(AvatarErrorCode.notFound);
      }
      if (!globalOwnedAvatarIds.value.contains(normalizedId)) {
        return AvatarSelectResult.failure(AvatarErrorCode.notOwned);
      }
    }

    final prefs = await SharedPreferences.getInstance();

    // Update local state immediately for snappy UI
    globalAvatarId.value = normalizedId;
    await _writeSelectedAvatarLocal(prefs, normalizedId);

    if (_isDevSessionCheck()) {
      return AvatarSelectResult.success(
        selectedAvatarId: normalizedId,
        syncedToServer: false,
      );
    }

    final bool isOnline = await _isOnlineCheck();
    if (!isOnline || !_backend.hasActiveSession) {
      // Remember pending selection for owned avatar so it syncs once back online
      await prefs.setString(
        _pendingSelectionKey,
        normalizedId ?? _clearMarker,
      );
      return AvatarSelectResult.success(
        selectedAvatarId: normalizedId,
        syncedToServer: false,
      );
    }

    try {
      final String? serverSelected = await _backend.selectAvatar(normalizedId);
      final String? verified = _normalizeAvatarId(serverSelected);
      globalAvatarId.value = verified;
      await _writeSelectedAvatarLocal(prefs, verified);
      await prefs.remove(_pendingSelectionKey);

      return AvatarSelectResult.success(
        selectedAvatarId: verified,
        syncedToServer: true,
      );
    } on PostgrestException catch (pgErr) {
      final String msg = pgErr.message.toUpperCase();
      if (msg.contains('AVATAR_NOT_OWNED')) {
        // Revert invalid local selection
        await loadAvatarState(forceRefresh: true);
        return AvatarSelectResult.failure(AvatarErrorCode.notOwned);
      }
      if (msg.contains('AUTH_REQUIRED')) {
        return AvatarSelectResult.failure(AvatarErrorCode.sessionExpired);
      }
      await prefs.setString(
        _pendingSelectionKey,
        normalizedId ?? _clearMarker,
      );
      return AvatarSelectResult.success(
        selectedAvatarId: normalizedId,
        syncedToServer: false,
      );
    } on AuthException {
      return AvatarSelectResult.failure(AvatarErrorCode.sessionExpired);
    } on TimeoutException {
      await prefs.setString(
        _pendingSelectionKey,
        normalizedId ?? _clearMarker,
      );
      return AvatarSelectResult.success(
        selectedAvatarId: normalizedId,
        syncedToServer: false,
      );
    } on SocketException {
      await prefs.setString(
        _pendingSelectionKey,
        normalizedId ?? _clearMarker,
      );
      return AvatarSelectResult.success(
        selectedAvatarId: normalizedId,
        syncedToServer: false,
      );
    } catch (_) {
      return AvatarSelectResult.failure(AvatarErrorCode.unknown);
    }
  }

  /// Syncs a pending owned-avatar selection if the user changed their avatar while offline.
  Future<void> _syncPendingSelectionIfNeeded(SharedPreferences prefs) async {
    final String? pending = prefs.getString(_pendingSelectionKey);
    if (pending == null) return;

    final String? targetId = pending == _clearMarker ? null : pending;
    try {
      await _backend.selectAvatar(targetId);
      await prefs.remove(_pendingSelectionKey);
    } on PostgrestException catch (pgErr) {
      if (pgErr.message.toUpperCase().contains('AVATAR_NOT_OWNED')) {
        await prefs.remove(_pendingSelectionKey);
      }
    } catch (_) {
      // Keep pending marker for next sync opportunity
    }
  }

  AvatarAcquireResult _mapPostgrestAcquireError(
    PostgrestException pgErr,
    AvatarItem item,
  ) {
    final String msg = pgErr.message;
    final String upper = msg.toUpperCase();

    if (upper.contains('INSUFFICIENT_XP')) {
      int? firstNum;
      int? secondNum;
      final parts = msg.split(':');
      if (parts.length >= 3) {
        firstNum = int.tryParse(parts[1].trim());
        secondNum = int.tryParse(parts[2].trim());
      }

      int? available;
      int? required;
      if (firstNum != null && secondNum != null) {
        // Support both `INSUFFICIENT_XP:<available>:<required>` (SQL RPC)
        // and `<required>:<available>` orderings unambiguously:
        // when insufficient, available XP is strictly less than required XP.
        if (firstNum <= secondNum) {
          available = firstNum;
          required = secondNum;
        } else {
          available = secondNum;
          required = firstNum;
        }
      }

      // Sync globalXP with authoritative server balance if reported
      if (available != null && available >= 0) {
        globalXP.value = available;
      }

      return AvatarAcquireResult.failure(
        AvatarErrorCode.insufficientXp,
        availableXp: available ?? globalXP.value,
        requiredXp: required ?? item.priceXp,
      );
    }
    if (upper.contains('MIRAI_UNITS_INCOMPLETE')) {
      return AvatarAcquireResult.failure(
        AvatarErrorCode.miraiAchievementRequired,
      );
    }
    if (upper.contains('ALREADY_OWNED') || pgErr.code == '23505') {
      return AvatarAcquireResult.failure(AvatarErrorCode.alreadyOwned);
    }
    if (upper.contains('AUTH_REQUIRED') ||
        upper.contains('JWT') ||
        pgErr.code == '42501' ||
        pgErr.code == 'PGRST301') {
      return AvatarAcquireResult.failure(AvatarErrorCode.sessionExpired);
    }
    if (upper.contains('AVATAR_NOT_FOUND') || pgErr.code == 'P0002') {
      return AvatarAcquireResult.failure(AvatarErrorCode.notFound);
    }
    return AvatarAcquireResult.failure(AvatarErrorCode.serverError);
  }

  /// Checks whether the user has completed all 4 Learning Path unit tests (`u1`–`u4_test_stars >= 1`).
  static bool hasCompletedAllLearningUnits(SharedPreferences prefs) {
    int readStars(String key) =>
        prefs.getInt(key) ?? prefs.getInt('cache_$key') ?? 0;
    return readStars('u1_test_stars') >= 1 &&
        readStars('u2_test_stars') >= 1 &&
        readStars('u3_test_stars') >= 1 &&
        readStars('u4_test_stars') >= 1;
  }

  bool _hasCompletedAllUnits(SharedPreferences prefs) =>
      hasCompletedAllLearningUnits(prefs);

  /// Unlocks the Mirai-tier avatar (`premium1`) upon claiming the Mirai Achievement.
  /// Grants ownership locally immediately (offline-first) and syncs with Supabase RPC when online.
  Future<void> unlockMiraiAchievementAvatar() async {
    const String miraiAvatarId = AvatarCatalog.miraiAchievementAvatarId;
    final prefs = await SharedPreferences.getInstance();

    final Set<String> updatedOwned = <String>{
      ...globalOwnedAvatarIds.value,
      miraiAvatarId,
    };
    globalOwnedAvatarIds.value = Set<String>.unmodifiable(updatedOwned);
    await prefs.setStringList(_ownedIdsKey, updatedOwned.toList());

    if (_isDevSessionCheck() || !_backend.hasActiveSession) return;
    final bool isOnline = await _isOnlineCheck();
    if (!isOnline) return;

    try {
      await _flushQueue();
      await _backend.acquireAvatar(miraiAvatarId);
    } catch (_) {
      // Ownership is already persisted locally and tied to ach_mirai
    }
  }

  AvatarItem? _findItemInCatalog(String id) {
    for (final item in _cachedCatalog) {
      if (item.id == id) return item;
    }
    return AvatarCatalog.findById(id);
  }

  String? _normalizeAvatarId(String? value) {
    if (value == null) return null;
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _writeSelectedAvatarLocal(
    SharedPreferences prefs,
    String? avatarId,
  ) async {
    if (avatarId == null) {
      await prefs.remove(_selectedIdKey);
      await prefs.remove('cache_avatar_id');
    } else {
      await prefs.setString(_selectedIdKey, avatarId);
      await prefs.setString('cache_avatar_id', avatarId);
    }
  }

  List<AvatarItem> _readCachedCatalog(SharedPreferences prefs) {
    final String? raw = prefs.getString(_catalogCacheKey);
    if (raw == null || raw.isEmpty) return AvatarCatalog.defaultItems;
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      final List<AvatarItem> parsed = decoded
          .whereType<Map<String, dynamic>>()
          .map(AvatarItem.fromMap)
          .where((item) => item.id.isNotEmpty && item.assetPath.isNotEmpty)
          .toList();
      return parsed.isNotEmpty
          ? AvatarCatalog.sorted(parsed)
          : AvatarCatalog.defaultItems;
    } catch (_) {
      return AvatarCatalog.defaultItems;
    }
  }

  Future<void> _writeCachedCatalog(
    SharedPreferences prefs,
    List<AvatarItem> items,
  ) async {
    try {
      await prefs.setString(
        _catalogCacheKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }
}
