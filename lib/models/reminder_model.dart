class ReminderModel {
  final String message;
  final String noteId;

  ReminderModel({required this.message, required this.noteId});

  // Mengubah JSON dari Python ke Object Dart
  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      message: json['message'] ?? '',
      noteId: json['note_id'] ?? '',
    );
  }
}