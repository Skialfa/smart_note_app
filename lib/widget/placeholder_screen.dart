import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class FolderScreen extends StatefulWidget {
  final UserModel user;
  final String type; // 'archive' atau 'trash'
  final String title;

  const FolderScreen({super.key, required this.user, required this.type, required this.title});

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  List<NoteModel> notes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    setState(() => isLoading = true);
    // Panggil API dengan parameter type ('archive' atau 'trash')
    final data = await ApiService.getNotes(widget.user.id, type: widget.type);
    if (mounted) {
      setState(() {
        notes = data;
        isLoading = false;
      });
    }
  }

  // Fungsi Restore (Kembalikan ke Home)
  void _restoreNote(String id) async {
    await ApiService.updateNoteStatus(id, 'active');
    _loadData(); // Refresh list
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Catatan dikembalikan ke Home")));
  }

  // Fungsi Hapus Permanen (Khusus Sampah)
  void _deletePermanent(String id) async {
    await ApiService.deleteNote(id);
    _loadData();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dihapus selamanya!")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(widget.title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: const BackButton(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
              ? Center(child: Text("Folder ini kosong", style: GoogleFonts.inter(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Card(
                      color: const Color(0xFF1A1A1A),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(note.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          note.body.replaceAll(RegExp(r'\n\n\[Kategori: .*\]'), ''), 
                          maxLines: 1, 
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade500)
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Tombol Restore (Panah Balik)
                            IconButton(
                              icon: const Icon(Icons.restore, color: Colors.green),
                              onPressed: () => _restoreNote(note.id),
                            ),
                            // Jika di Sampah, muncul tombol Hapus Permanen
                            if (widget.type == 'trash')
                              IconButton(
                                icon: const Icon(Icons.delete_forever, color: Colors.red),
                                onPressed: () => _deletePermanent(note.id),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}