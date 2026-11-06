// Model User: data profil user dari REST API (dummyjson.com).
// fromJson membaca JSON respons API menjadi objek Dart.
class User {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String image; // URL foto profil (boleh kosong)

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.image,
  });

  // Factory fromJson: ubah satu objek JSON dari API menjadi objek User.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      image: json['image'] ?? '',
    );
  }

  // nama lengkap untuk sapaan di halaman
  String get fullName => '$firstName $lastName'.trim();
}
