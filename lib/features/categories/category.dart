/// A space-scoped category (FR-CAT-01 seeds defaults, FR-CAT-02 allows
/// custom ones). Row shape matches migration 0003.
class Category {
  const Category({
    required this.id,
    required this.spaceId,
    required this.name,
    this.icon = 'category',
    this.color = '#3D5A80',
    this.isDefault = false,
  });

  final String id;
  final String spaceId;
  final String name;
  final String icon;
  final String color;
  final bool isDefault;

  factory Category.fromMap(Map<String, dynamic> m) => Category(
        id: m['id'] as String,
        spaceId: m['space_id'] as String,
        name: m['name'] as String,
        icon: m['icon'] as String? ?? 'category',
        color: m['color'] as String? ?? '#3D5A80',
        isDefault: m['is_default'] as bool? ?? false,
      );
}
