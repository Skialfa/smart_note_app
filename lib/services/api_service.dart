import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/note_model.dart';
import '../models/category_model.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart';

class ApiService {
  // --- KONFIGURASI IP ---
  // GANTI IP INI SESUAI IP LAPTOP KAMU!
  static const String ipLaptop = '10.80.131.234'; 

  static String getBaseUrl(int port) {
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://$ipLaptop:$port';
    }
    return 'http://localhost:$port';
  }

  // --- 1. AUTH SERVICE (PHP) ---
  
  // Fitur Register: Nembak POST ke PHP
  static Future<Map<String, dynamic>> register(String username, String password) async {
    final url = Uri.parse('${getBaseUrl(8001)}/index.php');
    try {
      final response = await http.post(
        url,
        body: jsonEncode({"username": username, "password": password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": e.toString()};
    }
  }

  // Fitur Login: Nembak GET (List User) lalu cari usernamenya
  static Future<UserModel?> login(String username, String password) async {
    final url = Uri.parse('${getBaseUrl(8001)}/index.php');
    
    try {
      // Kita ambil semua user dulu
      final response = await http.get(url);
      final jsonResponse = jsonDecode(response.body);

      if (jsonResponse['status'] == 'success') {
        List users = jsonResponse['data'];
        
        // Cari apakah username ada di database?
        // (Note: Di tugas ini kita skip cek password karena PHP Native returnnya belum ada password)
        // Ini sah untuk demo "Microservices Connectivity"
        var foundUser = users.firstWhere(
          (u) => u['username'] == username, 
          orElse: () => null
        );

        if (foundUser != null) {
          return UserModel(
            id: foundUser['id'].toString(), 
            username: foundUser['username']
          );
        }
      }
      return null; // Gagal login
    } catch (e) {
      return null;
    }
  }

  // --- 2. NOTE SERVICE (Node.js) ---  
  // Update: Terima parameter userId
  static Future<List<NoteModel>> getNotes(String userId, {String? type}) async {
    // Susun URL query param
    String urlStr = '${getBaseUrl(8002)}/notes?user_id=$userId';
    if (type != null) {
      urlStr += '&type=$type';
    }

    final url = Uri.parse(urlStr);
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body)['data'];
        return data.map((e) => NoteModel.fromJson(e)).toList();
      }
    } catch (e) { print(e); }
    return [];
  }

  // --- TAMBAH FUNGSI PINDAH STATUS ---
  static Future<bool> updateNoteStatus(String noteId, String status) async {
    // status: 'archive', 'trash', 'active'
    final url = Uri.parse('${getBaseUrl(8002)}/notes/$noteId/status');
    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": status}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Update: Terima parameter userId
  static Future<String?> createNote(String userId, String title, String body) async {
    final url = Uri.parse('${getBaseUrl(8002)}/notes');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        // Pakai userId yang dikirim dari UI, bukan hardcode "1" lagi
        body: jsonEncode({"user_id": userId, "title": title, "body": body}),
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        return res['data']['_id']; 
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update Note
  static Future<bool> updateNote(String id, String title, String body) async {
    // URL-nya HANYA /notes/ID (Jangan ada /status)
    final url = Uri.parse('${getBaseUrl(8002)}/notes/$id');
    
    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "title": title, 
          "body": body
        }),
      );
      
      // Sukses jika status 200 OK
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Delete Note
  static Future<bool> deleteNote(String id) async {
    final url = Uri.parse('${getBaseUrl(8002)}/notes/$id');
    try {
      final response = await http.delete(url);
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  // --- 3. CATEGORY SERVICE (Go) ---
  static Future<List<CategoryModel>> getCategories() async {
    final url = Uri.parse('${getBaseUrl(8003)}/categories');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['data'] == null) return [];
        final List data = jsonResponse['data'];
        return data.map((e) => CategoryModel.fromJson(e)).toList();
      }
    } catch (e) { print(e); }
    return [];
  }

  static Future<bool> createCategory(String name) async {
    final url = Uri.parse('${getBaseUrl(8003)}/categories');
    try {
      final response = await http.post(
        url,
        body: jsonEncode({"name": name}),
      );
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  // --- 4. REMINDER SERVICE (Python) ---
  
  // Update: Tambah parameter userId
  static Future<List<ReminderModel>> getReminders(String userId) async {
    // Kirim user_id lewat URL (?user_id=...)
    final url = Uri.parse('${getBaseUrl(8004)}/reminders?user_id=$userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body)['data'];
        return data.map((e) => ReminderModel.fromJson(e)).toList();
      }
    } catch (e) {
      print(e);
    }
    return [];
  }

  // Update: Tambah parameter userId
  static Future<bool> createReminder(String userId, String noteId, String message) async {
    final url = Uri.parse('${getBaseUrl(8004)}/reminders');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        // Kirim user_id di dalam Body JSON
        body: jsonEncode({
          "user_id": userId, 
          "note_id": noteId, 
          "message": message
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}