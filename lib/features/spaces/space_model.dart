import '../../core/supabase/supabase_schema.dart';
import '../../core/utils/currency.dart';

/// Membership roles (FR-SPC-02): owner and editor both have full CRUD
/// rights — the one place the role strings are spelled.
const kRoleOwner = 'owner';
const kRoleEditor = 'editor';

/// A Space (shared workspace) — FR-SPC-01…05.
class Space {
  const Space({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.role,
    this.inviteCode,
    this.currency = kCurrencyEgp,
  });

  final String id;
  final String name;
  final String ownerId;

  /// [kRoleOwner] | [kRoleEditor] — both have full CRUD rights (FR-SPC-02).
  final String role;

  /// 6-character invite code; only meaningful for owners (FR-SPC-03).
  final String? inviteCode;

  /// Per-space currency: EGP | SAR | USD (NFR-02).
  final String currency;

  bool get isOwner => role == kRoleOwner;

  factory Space.fromMap(Map<String, dynamic> map) => Space(
        id: map[kColId] as String,
        name: map[kColName] as String,
        ownerId: map[kColOwnerId] as String,
        role: map[kColRole] as String,
        inviteCode: map[kColInviteCode] as String?,
        currency: map[kColCurrency] as String? ?? kCurrencyEgp,
      );

  Map<String, dynamic> toMap() => {
        kColId: id,
        kColName: name,
        kColOwnerId: ownerId,
        kColRole: role,
        kColInviteCode: inviteCode,
        kColCurrency: currency,
      };
}

/// One membership row + the member's basic profile (member management UI).
class SpaceMember {
  const SpaceMember({
    required this.userId,
    required this.role,
    this.email,
    this.displayName,
    this.joinedAt,
  });

  final String userId;

  /// [kRoleOwner] | [kRoleEditor] (same check as the DB column).
  final String role;
  final String? email;
  final String? displayName;
  final DateTime? joinedAt;

  bool get isOwner => role == kRoleOwner;

  factory SpaceMember.fromMap(Map<String, dynamic> m) => SpaceMember(
        userId: m[kColUserId] as String,
        role: m[kColRole] as String,
        email: m[kColEmail] as String?,
        displayName: m[kColDisplayName] as String?,
        joinedAt: m[kColJoinedAt] == null
            ? null
            : DateTime.parse(m[kColJoinedAt] as String),
      );
}
