import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/features/categories/categories_providers.dart';
import 'package:rukn/features/categories/category.dart';

void main() {
  final groceries = Category.fromMap({
    'id': 'c1',
    'space_id': 's1',
    'name': 'Groceries',
    'icon': 'shopping_basket',
    'color': '#3D5A80',
    'is_default': true,
  });

  test('Category.fromMap parses seeded defaults', () {
    expect(groceries.name, 'Groceries');
    expect(groceries.isDefault, isTrue);
    expect(groceries.icon, 'shopping_basket');
  });

  test('custom category falls back on missing optional columns', () {
    final custom = Category.fromMap({
      'id': 'c2',
      'space_id': 's1',
      'name': 'Pet supplies',
    });
    expect(custom.isDefault, isFalse);
    expect(custom.icon, 'category');
    expect(custom.color, '#3D5A80');
  });

  test('categoryLabel resolves known ids, unknown/null → Uncategorized', () {
    final categories = [groceries];
    expect(categoryLabel(categories, 'c1'), 'Groceries');
    expect(categoryLabel(categories, 'deleted-id'), 'Uncategorized');
    expect(categoryLabel(categories, null), 'Uncategorized');
    expect(categoryLabel(const [], 'c1'), 'Uncategorized');
  });
}
