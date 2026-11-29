import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/features/spaces/space_model.dart';

void main() {
  test('Space.fromMap parses role from embedded member row', () {
    final space = Space.fromMap({
      'id': 's1',
      'name': 'Our Home',
      'owner_id': 'u1',
      'role': 'owner',
      'invite_code': 'ABC123',
    });

    expect(space.id, 's1');
    expect(space.name, 'Our Home');
    expect(space.role, 'owner');
    expect(space.isOwner, isTrue);
    expect(space.inviteCode, 'ABC123');
  });

  test('editor role is not owner', () {
    final space = Space.fromMap({
      'id': 's2',
      'name': 'Personal',
      'owner_id': 'u2',
      'role': 'editor',
    });

    expect(space.isOwner, isFalse);
    expect(space.inviteCode, isNull);
  });
}
