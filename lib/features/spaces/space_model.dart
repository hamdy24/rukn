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
        id: map['id'] as String,
        name: map['name'] as String,
        ownerId: map['owner_id'] as String,
        role: map['role'] as String,
        inviteCode: map['invite_code'] as String?,
        currency: map['currency'] as String? ?? kCurrencyEgp,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'owner_id': ownerId,
        'role': role,
        'invite_code': inviteCode,
        'currency': currency,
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
        userId: m['user_id'] as String,
        role: m['role'] as String,
        email: m['email'] as String?,
        displayName: m['display_name'] as String?,
        joinedAt: m['joined_at'] == null
            ? null
            : DateTime.parse(m['joined_at'] as String),
      );
}
