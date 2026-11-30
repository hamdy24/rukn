/// A Space (shared workspace) — FR-SPC-01…05.
class Space {
  const Space({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.role,
    this.inviteCode,
    this.currency = 'EGP',
  });

  final String id;
  final String name;
  final String ownerId;

  /// 'owner' | 'editor' — both have full CRUD rights (FR-SPC-02).
  final String role;

  /// 6-character invite code; only meaningful for owners (FR-SPC-03).
  final String? inviteCode;

  /// Per-space currency: EGP | SAR | USD (NFR-02).
  final String currency;

  bool get isOwner => role == 'owner';

  factory Space.fromMap(Map<String, dynamic> map) => Space(
        id: map['id'] as String,
        name: map['name'] as String,
        ownerId: map['owner_id'] as String,
        role: map['role'] as String,
        inviteCode: map['invite_code'] as String?,
        currency: map['currency'] as String? ?? 'EGP',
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
