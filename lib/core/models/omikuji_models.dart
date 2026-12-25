import 'dart:math' as math;

/// The four Daily Omikuji fortune tiers (all positive; no negative outcomes).
enum OmikujiTier {
  daikichi,
  chukichi,
  shokichi,
  suekichi;

  /// Canonical database / RPC code.
  String get code => name;

  /// Authentic Japanese Kanji label.
  String get kanji => switch (this) {
        OmikujiTier.daikichi => '大吉',
        OmikujiTier.chukichi => '中吉',
        OmikujiTier.shokichi => '小吉',
        OmikujiTier.suekichi => '末吉',
      };

  /// Standard Hepburn romanized reading.
  String get reading => switch (this) {
        OmikujiTier.daikichi => 'Dai-kichi',
        OmikujiTier.chukichi => 'Chū-kichi',
        OmikujiTier.shokichi => 'Shō-kichi',
        OmikujiTier.suekichi => 'Sue-kichi',
      };

  /// Fixed XP reward granted for this tier.
  int get xpReward => switch (this) {
        OmikujiTier.daikichi => 100,
        OmikujiTier.chukichi => 85,
        OmikujiTier.shokichi => 70,
        OmikujiTier.suekichi => 50,
      };

  /// Honest slice count out of 8 on the wheel.
  int get sliceCount => switch (this) {
        OmikujiTier.daikichi => 1,
        OmikujiTier.chukichi => 2,
        OmikujiTier.shokichi => 2,
        OmikujiTier.suekichi => 3,
      };

  /// Exact probability percentage matching the 8-slice wheel.
  double get probabilityPercent =>
      (sliceCount / OmikujiWheelConfig.sliceCount) * 100.0;

  static OmikujiTier? tryParse(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'daikichi':
        return OmikujiTier.daikichi;
      case 'chukichi':
        return OmikujiTier.chukichi;
      case 'shokichi':
        return OmikujiTier.shokichi;
      case 'suekichi':
        return OmikujiTier.suekichi;
      default:
        return null;
    }
  }
}

/// One slice on the 8-slice Omikuji wheel.
class OmikujiSlice {
  final int index;
  final OmikujiTier tier;

  const OmikujiSlice({
    required this.index,
    required this.tier,
  });
}

/// Authoritative 8-slice layout and deterministic wheel angle math.
///
/// Slice distribution (100% honest visual odds):
/// - 大吉 (daikichi): 1 slice  (12.5%), +100 XP
/// - 中吉 (chukichi): 2 slices (25.0%), +85 XP
/// - 小吉 (shokichi): 2 slices (25.0%), +70 XP
/// - 末吉 (suekichi): 3 slices (37.5%), +50 XP
/// Expected Value = (100 + 2*85 + 2*70 + 3*50) / 8 = 70.0 XP/day.
///
/// Alternating arrangement ensures no two adjacent slices share the same tier.
class OmikujiWheelConfig {
  OmikujiWheelConfig._();

  static const int sliceCount = 8;
  static const double fullCircleRad = 2.0 * math.pi;
  static const double sliceAngleRad = fullCircleRad / sliceCount;

  static const List<OmikujiSlice> slices = <OmikujiSlice>[
    OmikujiSlice(index: 0, tier: OmikujiTier.daikichi),
    OmikujiSlice(index: 1, tier: OmikujiTier.suekichi),
    OmikujiSlice(index: 2, tier: OmikujiTier.chukichi),
    OmikujiSlice(index: 3, tier: OmikujiTier.shokichi),
    OmikujiSlice(index: 4, tier: OmikujiTier.suekichi),
    OmikujiSlice(index: 5, tier: OmikujiTier.chukichi),
    OmikujiSlice(index: 6, tier: OmikujiTier.shokichi),
    OmikujiSlice(index: 7, tier: OmikujiTier.suekichi),
  ];

  /// Mathematical expected value in XP per spin (70.0 XP).
  static double get expectedValueXp {
    int total = 0;
    for (final slice in slices) {
      total += slice.tier.xpReward;
    }
    return total / sliceCount;
  }

  /// Returns all slice indices matching [tier].
  static List<int> sliceIndicesForTier(OmikujiTier tier) {
    return <int>[
      for (final slice in slices)
        if (slice.tier == tier) slice.index,
    ];
  }

  /// Picks a slice index matching [tier] (using [random] if multiple exist).
  static int pickSliceIndexForTier(OmikujiTier tier, {math.Random? random}) {
    final List<int> candidates = sliceIndicesForTier(tier);
    if (candidates.length == 1) return candidates.first;
    final rng = random ?? math.Random();
    return candidates[rng.nextInt(candidates.length)];
  }

  /// Computes the final clockwise wheel rotation angle (in radians) so that
  /// slice [targetSliceIndex] stops under the fixed 12-o'clock top pointer
  /// after [fullSpins] full clockwise revolutions.
  ///
  /// [jitterFraction] optionally shifts the landing point slightly off dead
  /// center for natural feel, clamped strictly to `[-0.28, 0.28]` of a slice
  /// so the pointer never lands ambiguously near a border.
  static double targetRotationRad(
    int targetSliceIndex, {
    int fullSpins = 5,
    double jitterFraction = 0.0,
  }) {
    assert(targetSliceIndex >= 0 && targetSliceIndex < sliceCount);
    final double clampedJitter = jitterFraction.clamp(-0.28, 0.28);
    final double baseTarget =
        (fullCircleRad - (targetSliceIndex * sliceAngleRad)) % fullCircleRad;
    return (fullSpins * fullCircleRad) +
        baseTarget +
        (clampedJitter * sliceAngleRad);
  }

  /// Inverse mapping: returns which slice index (0..7) is currently positioned
  /// beneath the fixed 12-o'clock top pointer for a given clockwise [rotationRad].
  static int sliceIndexAtRotation(double rotationRad) {
    final double normalized =
        ((-rotationRad + (sliceAngleRad / 2.0)) % fullCircleRad +
                fullCircleRad) %
            fullCircleRad;
    return (normalized / sliceAngleRad).floor() % sliceCount;
  }

  /// Returns the [OmikujiTier] currently beneath the top pointer at [rotationRad].
  static OmikujiTier tierAtRotation(double rotationRad) {
    return slices[sliceIndexAtRotation(rotationRad)].tier;
  }
}

/// Today's Daily Omikuji status (server `00:00 UTC` date or ephemeral Dev).
class OmikujiTodayStatus {
  final String serverDate;
  final bool claimed;
  final OmikujiTier? tier;
  final int xpAwarded;
  final DateTime? serverNow;
  final DateTime? nextResetAt;
  final bool isFromCache;

  const OmikujiTodayStatus({
    required this.serverDate,
    required this.claimed,
    this.tier,
    this.xpAwarded = 0,
    this.serverNow,
    this.nextResetAt,
    this.isFromCache = false,
  });

  factory OmikujiTodayStatus.fromMap(
    Map<String, dynamic> map, {
    bool isFromCache = false,
  }) {
    final bool claimed = map['claimed'] as bool? ?? false;
    final OmikujiTier? parsedTier = OmikujiTier.tryParse(
      map['tier'] as String?,
    );
    final DateTime? parsedServerNow = _tryParseUtcTimestamp(
      map['server_now'],
    );
    final DateTime? parsedNextResetAt = _tryParseUtcTimestamp(
      map['next_reset_at'],
    );
    return OmikujiTodayStatus(
      serverDate: (map['server_date'] as String? ?? '').trim(),
      claimed: claimed && parsedTier != null,
      tier: parsedTier,
      xpAwarded: (map['xp_awarded'] as num?)?.toInt() ??
          (parsedTier?.xpReward ?? 0),
      serverNow: parsedServerNow,
      nextResetAt: parsedNextResetAt,
      isFromCache: isFromCache,
    );
  }
}

/// Result record returned by `claim_daily_omikuji()` RPC.
class OmikujiClaimRecord {
  final String claimDate;
  final OmikujiTier tier;
  final int xpAwarded;
  final int newXp;
  final bool alreadyClaimed;
  final DateTime? serverNow;
  final DateTime? nextResetAt;

  const OmikujiClaimRecord({
    required this.claimDate,
    required this.tier,
    required this.xpAwarded,
    required this.newXp,
    required this.alreadyClaimed,
    this.serverNow,
    this.nextResetAt,
  });

  factory OmikujiClaimRecord.fromMap(Map<String, dynamic> map) {
    final OmikujiTier tier =
        OmikujiTier.tryParse(map['tier'] as String?) ?? OmikujiTier.suekichi;
    return OmikujiClaimRecord(
      claimDate: (map['claim_date'] as String? ?? '').trim(),
      tier: tier,
      xpAwarded: (map['xp_awarded'] as num?)?.toInt() ?? tier.xpReward,
      newXp: (map['new_xp'] as num?)?.toInt() ?? 0,
      alreadyClaimed: map['already_claimed'] as bool? ?? false,
      serverNow: _tryParseUtcTimestamp(map['server_now']),
      nextResetAt: _tryParseUtcTimestamp(map['next_reset_at']),
    );
  }
}

DateTime? _tryParseUtcTimestamp(Object? raw) {
  if (raw is DateTime) return raw.toUtc();
  if (raw is String && raw.trim().isNotEmpty) {
    return DateTime.tryParse(raw.trim())?.toUtc();
  }
  return null;
}

enum OmikujiErrorCode {
  offline,
  sessionExpired,
  networkTimeout,
  serverError,
  alreadyInProgress,
  unknown,
}

class OmikujiClaimResult {
  final bool isSuccess;
  final OmikujiClaimRecord? record;
  final OmikujiErrorCode? errorCode;

  const OmikujiClaimResult._({
    required this.isSuccess,
    this.record,
    this.errorCode,
  });

  factory OmikujiClaimResult.success(OmikujiClaimRecord record) {
    return OmikujiClaimResult._(
      isSuccess: true,
      record: record,
    );
  }

  factory OmikujiClaimResult.failure(OmikujiErrorCode errorCode) {
    return OmikujiClaimResult._(
      isSuccess: false,
      errorCode: errorCode,
    );
  }
}
