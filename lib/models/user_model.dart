class UserModel {
  final String id;
  final String username;
  final String? token; // Opsional kalau nanti pakai JWT

  UserModel({required this.id, required this.username, this.token});

  // Factory untuk mengubah JSON dari PHP menjadi Object Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      // Pastikan key-nya sesuai dengan output JSON PHP kamu nanti
      id: json['id']?.toString() ?? '0', 
      username: json['username'] ?? 'Guest',
      token: json['token'],
    );
  }
}