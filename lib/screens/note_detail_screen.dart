import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class NoteDetailScreen extends StatefulWidget {
  final NoteModel note;
  final UserModel user; // <--- 1. TAMBAHKAN VARIABLE INI

  // 2. WAJIBKAN DI CONSTRUCTOR
  const NoteDetailScreen({super.key, required this.note, required this.user});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _bodyController;

  bool _isEditing = false;
  bool _isLoading = false;
  String? _reminderMessage;
  String _hiddenCategoryTag = "";

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);

    String fullBody = widget.note.body;
    final regex = RegExp(r'\n\n\[Kategori: .*\]');
    final match = regex.firstMatch(fullBody);

    if (match != null) {
      _hiddenCategoryTag = match.group(0) ?? "";
      _bodyController = TextEditingController(
          text: fullBody.replaceAll(_hiddenCategoryTag, ""));
    } else {
      _bodyController = TextEditingController(text: fullBody);
    }

    _loadReminder();
  }

  void _loadReminder() async {
    // Masukkan widget.user.id ke dalam parameter
    final reminders = await ApiService.getReminders(widget.user.id);
    
    try {
      final match = reminders.firstWhere((r) => r.noteId == widget.note.id);
      if (mounted) setState(() => _reminderMessage = match.message);
    } catch (_) {}
  }

  void _saveChanges() async {
    setState(() => _isLoading = true);
    
    // Gabungkan kembali tag kategori (agar tidak hilang)
    String finalBodyToSend = _bodyController.text + _hiddenCategoryTag;

    final success = await ApiService.updateNote(
      widget.note.id, 
      _titleController.text, 
      finalBodyToSend
    );
    
    if (mounted) {
      setState(() => _isLoading = false);
      
      if (success) {
        // Tampilkan pesan sukses sebentar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Catatan berhasil diupdate!"))
        );

        // INI KUNCINYA:
        // Kembali ke Home (pop) dan kirim nilai 'true'
        // Nilai 'true' ini akan ditangkap Home untuk memicu _loadData()
        Navigator.pop(context, true); 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal Update!"))
        );
      }
    }
  }

  void _deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10)),
        title: Text("Hapus Catatan?",
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, color: Colors.white)),
        content: Text("Catatan ini akan hilang selamanya.",
            style: GoogleFonts.inter(color: Colors.grey.shade400)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text("Batal", style: TextStyle(color: Colors.grey.shade600))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent.withOpacity(0.1),
                foregroundColor: Colors.redAccent,
                elevation: 0,
                side: const BorderSide(color: Colors.redAccent),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      await ApiService.deleteNote(widget.note.id);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? "Edit Mode" : "Detail",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          // 1. JIKA SEDANG EDIT: Munculkan Tombol SAVE Saja
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF2962FF), size: 28),
              onPressed: _saveChanges,
            ),

          // 2. JIKA TIDAK EDIT: Munculkan Tombol EDIT, DELETE, & MENU
          if (!_isEditing) ...[
            // Tombol Edit
            IconButton(
              icon: const Icon(Icons.edit_note_rounded, color: Colors.white70, size: 28),
              onPressed: () => setState(() => _isEditing = true),
            ),
            
            // Tombol Delete (Langsung Hapus Permanen / Confirm)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.white30),
              onPressed: _deleteNote, 
            ),

            // Tombol Titik Tiga (Menu Arsip & Sampah)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white70),
              color: const Color(0xFF1A1A1A), // Background Dark Mode
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.white10)
              ),
              onSelected: (value) async {
                if (value == 'archive') {
                   // Pindahkan ke Arsip
                   await ApiService.updateNoteStatus(widget.note.id, 'archive');
                   if (mounted) {
                     Navigator.pop(context, true); // Balik ke Home & Refresh
                     ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text("Catatan diarsipkan!"))
                     );
                   }
                } else if (value == 'trash') {
                   // Pindahkan ke Sampah
                   await ApiService.updateNoteStatus(widget.note.id, 'trash');
                   if (mounted) {
                     Navigator.pop(context, true);
                     ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text("Catatan dipindahkan ke sampah!"))
                     );
                   }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      const Icon(Icons.archive_outlined, color: Colors.greenAccent, size: 20),
                      const SizedBox(width: 10),
                      Text("Arsipkan", style: GoogleFonts.poppins(color: Colors.white)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'trash',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent, size: 20),
                      const SizedBox(width: 10),
                      Text("Ke Tong Sampah", style: GoogleFonts.poppins(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ],
          
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2962FF)))
          : Column(
              children: [
                if (_reminderMessage != null) _buildReminderBanner(),
                Expanded(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_hiddenCategoryTag.isNotEmpty) _buildCategoryChip(),
                        const SizedBox(height: 20),
                        
                        // TITLE INPUT
                        TextField(
                          controller: _titleController,
                          enabled: _isEditing,
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: "Judul Catatan",
                            hintStyle: TextStyle(color: Colors.grey.shade800),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        Container(height: 1, color: Colors.white.withOpacity(0.05)),
                        const SizedBox(height: 24),

                        // BODY INPUT
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: _isEditing ? const EdgeInsets.all(16) : EdgeInsets.zero,
                          decoration: BoxDecoration(
                            color: _isEditing ? const Color(0xFF1A1A1A) : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: _isEditing ? Colors.white10 : Colors.transparent),
                          ),
                          child: TextField(
                            controller: _bodyController,
                            enabled: _isEditing,
                            maxLines: null,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.grey.shade400,
                              height: 1.7,
                            ),
                            decoration: InputDecoration(
                              hintText: "Tulis isi catatan...",
                              border: InputBorder.none,
                              hintStyle: TextStyle(color: Colors.grey.shade800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildReminderBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2962FF).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF2962FF).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active_rounded,
              color: Color(0xFF2962FF), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _reminderMessage!,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip() {
    String categoryName = _hiddenCategoryTag
        .replaceAll('\n\n[Kategori: ', '')
        .replaceAll(']', '');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Text(
        categoryName.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF2962FF),
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}