/// One user in the profiles table.
///
/// `status` is the admin-approval state: 'pending' until the admin
/// approves the signup, 'approved' once they can sign in, 'rejected'
/// when the admin turns the signup down. Rows created before the
/// status column existed read as 'approved'.
class Profile {
  final String id;
  final String email;
  final String name;
  final String role;
  final String status;

  const Profile({
    required this.id,
    this.email = '',
    this.name = '',
    this.role = 'staff',
    this.status = 'approved',
  });

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id']?.toString() ?? '',
      email: map['email'] as String? ?? '',
      name: map['name'] as String? ?? '',
      role: map['role'] as String? ?? 'staff',
      status: map['status'] as String? ?? 'approved',
    );
  }

  Profile copyWith({String? role, String? status}) {
    return Profile(
      id: id,
      email: email,
      name: name,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }
}
