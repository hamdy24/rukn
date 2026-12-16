import '../../core/supabase/supabase_schema.dart';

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
    id: m[kColId] as String,
    spaceId: m[kColSpaceId] as String,
    name: m[kColName] as String,
    icon: m[kColIcon] as String? ?? 'category',
    color: m[kColColor] as String? ?? '#3D5A80',
    isDefault: m[kColIsDefault] as bool? ?? false,
  );
}
