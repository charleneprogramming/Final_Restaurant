class User {
  final String userEmail;
  final String? password;
  final String usercode;

  User({
    required this.userEmail,
    this.password,
    required this.usercode,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userEmail: map['userEmail'] ?? '',
      password: map['password'],
      usercode: map['usercode'] ?? '',
    );
  }
}
