/// Four rarity tiers ordered from common to the signature brand tier (`mirai`).
enum AvatarTier {
  common,
  rare,
  epic,
  mirai;

  /// Rank order used for grid sorting (common -> rare -> epic -> mirai).
  int get rank => switch (this) {
        AvatarTier.common => 0,
        AvatarTier.rare => 1,
        AvatarTier.epic => 2,
        AvatarTier.mirai => 3,
      };

  static AvatarTier? tryParse(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'common':
        return AvatarTier.common;
      case 'rare':
        return AvatarTier.rare;
      case 'epic':
        return AvatarTier.epic;
      case 'mirai':
        return AvatarTier.mirai;
      default:
        return null;
    }
  }

  static AvatarTier fromString(
    String? value, {
    AvatarTier fallback = AvatarTier.common,
  }) {
    return tryParse(value) ?? fallback;
  }
}

/// Immutable catalog entry representing one collectible mascot avatar.
class AvatarItem {
  final String id;
  final String nameId;
  final String nameEn;
  final AvatarTier tier;
  final int priceXp;
  final String assetPath;
  final int sortOrder;
  final bool isActive;

  const AvatarItem({
    required this.id,
    required this.nameId,
    required this.nameEn,
    required this.tier,
    required this.priceXp,
    required this.assetPath,
    required this.sortOrder,
    this.isActive = true,
  });

  /// True for the Mirai achievement-exclusive avatar (`premium1.png`, tier `mirai`),
  /// which is unlocked only by completing all 4 Learning Path units and claiming
  /// the Mirai achievement on the Profile screen.
  bool get isMiraiAchievementReward => tier == AvatarTier.mirai;

  /// True for the starter free avatar (`free1.png`), which can be claimed directly
  /// in the Avatar Gallery for 0 XP once per account.
  bool get isFree => priceXp <= 0 && !isMiraiAchievementReward;

  String localizedName(String langCode) => langCode == 'id' ? nameId : nameEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_id': nameId,
        'name_en': nameEn,
        'tier': tier.name,
        'price_xp': priceXp,
        'asset_path': assetPath,
        'sort_order': sortOrder,
        'is_active': isActive,
      };

  factory AvatarItem.fromMap(Map<String, dynamic> map) {
    final String id = (map['id'] as String? ?? '').trim();
    final AvatarItem? fallback = AvatarCatalog.findById(id);
    final String rawAsset = (map['asset_path'] as String? ?? '').trim();
    final String resolvedAsset = AvatarCatalog.isValidLocalAssetPath(rawAsset)
        ? rawAsset
        : (fallback?.assetPath ?? '');

    // Enforce the authoritative 4-tier mapping by asset file so legacy cached
    // or pre-migration DB rows automatically upgrade to the 4-tier system.
    final AvatarTier resolvedTier =
        AvatarCatalog.tierForAssetPath(resolvedAsset) ??
            AvatarTier.fromString(
              map['tier'] as String?,
              fallback: fallback?.tier ?? AvatarTier.common,
            );

    // For the 6 bundled avatars, use the centralized localized names so
    // renames apply immediately even against legacy cached or pre-migration rows.
    // Price remains server-authoritative for XP-priced tiers so displayed prices
    // always match what `acquire_avatar` deducts on Supabase.
    return AvatarItem(
      id: id,
      nameId: fallback?.nameId ??
          ((map['name_id'] as String?)?.trim().isNotEmpty == true
              ? (map['name_id'] as String).trim()
              : id),
      nameEn: fallback?.nameEn ??
          ((map['name_en'] as String?)?.trim().isNotEmpty == true
              ? (map['name_en'] as String).trim()
              : id),
      tier: resolvedTier,
      priceXp: resolvedTier == AvatarTier.mirai
          ? 0
          : ((map['price_xp'] as num?)?.toInt() ?? fallback?.priceXp ?? 0),
      assetPath: resolvedAsset,
      sortOrder:
          (map['sort_order'] as num?)?.toInt() ?? fallback?.sortOrder ?? 99,
      isActive: map['is_active'] as bool? ?? true,
    );
  }
}

/// Single centralized client configuration & offline fallback catalog for MIRAIku avatars.
///
/// Ordered by rarity tier (`common` -> `rare` -> `epic` -> `mirai`), then by
/// ascending `priceXp`:
/// - `common`: `free1.png` (Matcha Mochi, 0 XP / Free) & `premium5.png` (Onsen Mochi, 100 XP)
/// - `rare`: `premium3.png` (Gold Mochi, 250 XP)
/// - `epic`: `premium2.png` (Sakura Mochi, 500 XP) & `premium4.png` (Ninja Mochi, 500 XP)
/// - `mirai`: `premium1.png` (Shogun Mochi, 0 XP — Exclusive reward for completing all 4 Learning Path units / Mirai Achievement)
class AvatarCatalog {
  AvatarCatalog._();

  static const String miraiAchievementAvatarId = 'premium1';

  static const List<AvatarItem> defaultItems = <AvatarItem>[
    // 1. COMMON: free1.png (0 XP / Free) & premium5.png (100 XP)
    AvatarItem(
      id: 'free1',
      nameId: 'Mochi Matcha',
      nameEn: 'Matcha Mochi',
      tier: AvatarTier.common,
      priceXp: 0,
      assetPath: 'assets/images/free1.png',
      sortOrder: 1,
    ),
    AvatarItem(
      id: 'premium5',
      nameId: 'Mochi Onsen',
      nameEn: 'Onsen Mochi',
      tier: AvatarTier.common,
      priceXp: 100,
      assetPath: 'assets/images/premium5.png',
      sortOrder: 2,
    ),
    // 2. RARE: premium3.png (250 XP)
    AvatarItem(
      id: 'premium3',
      nameId: 'Mochi Emas',
      nameEn: 'Gold Mochi',
      tier: AvatarTier.rare,
      priceXp: 250,
      assetPath: 'assets/images/premium3.png',
      sortOrder: 3,
    ),
    // 3. EPIC: premium2.png (500 XP) & premium4.png (500 XP)
    AvatarItem(
      id: 'premium2',
      nameId: 'Mochi Sakura',
      nameEn: 'Sakura Mochi',
      tier: AvatarTier.epic,
      priceXp: 500,
      assetPath: 'assets/images/premium2.png',
      sortOrder: 4,
    ),
    AvatarItem(
      id: 'premium4',
      nameId: 'Mochi Ninja',
      nameEn: 'Ninja Mochi',
      tier: AvatarTier.epic,
      priceXp: 500,
      assetPath: 'assets/images/premium4.png',
      sortOrder: 5,
    ),
    // 4. MIRAI: premium1.png (Exclusive reward from Mirai Achievement: Complete Unit 1–4)
    AvatarItem(
      id: 'premium1',
      nameId: 'Mochi Shogun',
      nameEn: 'Shogun Mochi',
      tier: AvatarTier.mirai,
      priceXp: 0,
      assetPath: 'assets/images/premium1.png',
      sortOrder: 6,
    ),
  ];

  static final Map<String, AvatarItem> _byId = {
    for (final item in defaultItems) item.id: item,
  };

  static final Set<String> _knownAssetPaths = {
    for (final item in defaultItems) item.assetPath,
  };

  static final Map<String, AvatarTier> _tierByAssetPath = {
    'assets/images/free1.png': AvatarTier.common,
    'assets/images/premium5.png': AvatarTier.common,
    'assets/images/premium3.png': AvatarTier.rare,
    'assets/images/premium2.png': AvatarTier.epic,
    'assets/images/premium4.png': AvatarTier.epic,
    'assets/images/premium1.png': AvatarTier.mirai,
  };

  /// Authoritative comparator: sort by tier (`common`, `rare`, `epic`, `mirai`),
  /// then by ascending `priceXp`, then by `sortOrder`.
  static int compareByTierThenPrice(AvatarItem a, AvatarItem b) {
    final int tierCmp = a.tier.rank.compareTo(b.tier.rank);
    if (tierCmp != 0) return tierCmp;
    final int priceCmp = a.priceXp.compareTo(b.priceXp);
    if (priceCmp != 0) return priceCmp;
    return a.sortOrder.compareTo(b.sortOrder);
  }

  /// Returns a new list sorted by [compareByTierThenPrice].
  static List<AvatarItem> sorted(Iterable<AvatarItem> items) {
    final List<AvatarItem> list = List<AvatarItem>.from(items);
    list.sort(compareByTierThenPrice);
    return list;
  }

  static AvatarTier? tierForAssetPath(String? assetPath) {
    if (assetPath == null) return null;
    return _tierByAssetPath[assetPath.trim()];
  }

  static AvatarItem? findById(String? avatarId) {
    if (avatarId == null) return null;
    final String key = avatarId.trim();
    if (key.isEmpty) return null;
    return _byId[key];
  }

  /// Resolves a validated bundled asset path for [avatarId], or `null` if unknown.
  static String? resolveAssetPath(String? avatarId) {
    return findById(avatarId)?.assetPath;
  }

  static bool isValidLocalAssetPath(String path) {
    return _knownAssetPaths.contains(path);
  }
}
