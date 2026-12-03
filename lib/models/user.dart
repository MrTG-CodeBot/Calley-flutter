/// Authenticated Calley user returned by `/auth/login`.
class User {
  final String id;
  final String username;
  final String email;
  final String? phone;

  const User({
    required this.id,
    required this.username,
    required this.email,
    this.phone,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      username: (json['username'] ?? json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
      'email': email,
      if (phone != null) 'phone': phone,
    };
  }
}
