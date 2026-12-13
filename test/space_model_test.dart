import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/features/spaces/space_model.dart';
import 'package:rukn/features/spaces/spaces_providers.dart';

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

  test('SpaceMember.fromMap joins profile fields', () {
    final member = SpaceMember.fromMap({
      'user_id': 'u9',
      'role': 'editor',
      'joined_at': '2026-11-30T10:00:00.000Z',
      'email': 'partner@example.com',
      'display_name': 'Partner',
    });

    expect(member.userId, 'u9');
    expect(member.role, 'editor');
    expect(member.isOwner, isFalse);
    expect(member.email, 'partner@example.com');
    expect(member.displayName, 'Partner');
    expect(member.joinedAt, isNotNull);
  });

  test('SpaceMember tolerates a missing profile (RLS-hidden or purged)', () {
    final member = SpaceMember.fromMap({'user_id': 'u1', 'role': 'owner'});
    expect(member.isOwner, isTrue);
    expect(member.email, isNull);
    expect(member.displayName, isNull);
  });

  test('resolveActiveSpaceId prefers the stored id while it exists', () {
    const spaces = [
      Space(id: 'a', name: 'A', ownerId: 'u', role: kRoleOwner),
      Space(id: 'b', name: 'B', ownerId: 'u', role: kRoleEditor),
    ];
    expect(resolveActiveSpaceId(spaces, 'b'), 'b');
  });

  test('resolveActiveSpaceId falls back to the first space when stale', () {
    const spaces = [
      Space(id: 'a', name: 'A', ownerId: 'u', role: kRoleOwner),
    ];
    expect(resolveActiveSpaceId(spaces, 'gone'), 'a');
    expect(resolveActiveSpaceId(spaces, ''), 'a');
    expect(resolveActiveSpaceId(const [], 'anything'), '');
  });
}
