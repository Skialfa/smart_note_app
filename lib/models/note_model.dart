class NoteModel {
  final String id;
  final String title;
  final String body;
  final bool isArchived;
  final bool isDeleted;

  NoteModel({required this.id, required this.title, required this.body, this.isArchived = false, this.isDeleted = false,});

  // Mengubah JSON dari Node.js ke Object Dart
  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      isArchived: json['is_archived'] ?? false,
      isDeleted: json['is_deleted'] ?? false,
    );
  }
}