import 'package:flutter/material.dart';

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

/// Stored icon name → glyph. Keys cover the migration-0003 seeds
/// (`shopping_basket` … `local_pharmacy`) plus the B4 category sheet's
/// disc set; `nutrition` maps to the classic `restaurant` glyph (Material
/// Symbols' `nutrition` has no `Icons` entry).
const Map<String, IconData> kCategoryIcons = <String, IconData>{
  'shopping_basket': Icons.shopping_basket,
  'nutrition': Icons.restaurant,
  'set_meal': Icons.set_meal,
  'egg_alt': Icons.egg_alt,
  'cleaning_services': Icons.cleaning_services,
  'spa': Icons.spa,
  'local_pharmacy': Icons.local_pharmacy,
  'category': Icons.category,
  'kitchen': Icons.kitchen,
  'bakery_dining': Icons.bakery_dining,
  'eco': Icons.eco,
  'local_cafe': Icons.local_cafe,
};

/// Glyph for a stored icon name — unknown/legacy names fall back to
/// [Icons.category] (the column's own default) so a row never breaks.
IconData categoryIconOf(String icon) => kCategoryIcons[icon] ?? Icons.category;

/// Category color choices for the J-15 picker — the design token palette
/// (primary / secondary / tertiary / success / warning / info / error /
/// accent), byte-verified from the per-screen Tailwind config (D-012
/// source, DECISIONS.md).
const kCategoryPalette = <String>[
  '#1A6B51', // primary
  '#994615', // secondary
  '#773632', // tertiary
  '#1F6E4A', // success
  '#945408', // warning
  '#2A5C6B', // info
  '#BA1A1A', // error
  '#C8703C', // accent
];

/// Stored `#RRGGBB` (or `RRGGBB`) hex → [Color]; malformed values fall
/// back to the column default `#3D5A80`.
Color categoryColorOf(String hex) {
  final value = hex.replaceFirst('#', '');
  final parsed = int.tryParse(
    value.length == 6 ? 'FF$value' : value,
    radix: 16,
  );
  return parsed == null ? const Color(0xFF3D5A80) : Color(parsed);
}
