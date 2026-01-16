import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note_model.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import 'add_note_screen.dart';
import 'note_detail_screen.dart';
import 'login_screen.dart';
import 'package:smart_note_app/widget/calendar_screen.dart'; // Import ini
import 'package:smart_note_app/widget/statistics_screen.dart';   // Import ini
import 'package:smart_note_app/widget/placeholder_screen.dart'; // Import ini

class HomeScreen extends StatefulWidget {
  final UserModel user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<NoteModel> allNotes = [];
  List<NoteModel> filteredNotes = [];
  List<CategoryModel> categories = [];
  String selectedCategoryName = "Semua";
  bool isLoading = true;

  Widget _buildQuickMenu() {
    // Data Menu
    final List<Map<String, dynamic>> menuItems = [
      {
        "icon": Icons.bar_chart_rounded,
        "label": "Statistik",
        "color": Colors.purpleAccent,
        "action": () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => StatisticsScreen(notes: allNotes)));
        }
      },
      {
        "icon": Icons.calendar_month_rounded,
        "label": "Jadwal",
        "color": Colors.orangeAccent,
        "action": () {
          // PERUBAHAN DISINI: Kirim 'widget.user' ke CalendarScreen
          Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarScreen(user: widget.user)));
        }
      },
      {
        "icon": Icons.archive_rounded,
        "label": "Arsip",
        "color": Colors.greenAccent,
        "action": () async {
          // Buka Folder Arsip
          await Navigator.push(context, MaterialPageRoute(builder: (_) => FolderScreen(
            user: widget.user, 
            type: 'archive', 
            title: "Arsip Catatan"
          )));
          _loadData(); // Refresh Home pas balik
        }
      },
      {
        "icon": Icons.delete_outline_rounded,
        "label": "Sampah",
        "color": Colors.redAccent,
        "action": () async {
          // Buka Folder Sampah
          await Navigator.push(context, MaterialPageRoute(builder: (_) => FolderScreen(
            user: widget.user, 
            type: 'trash', 
            title: "Tong Sampah"
          )));
          _loadData(); // Refresh Home pas balik
        }
      },
    ];

    return Container(
      // Margin luar (jarak dari pinggir layar)
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      // Padding dalam (jarak isi ke border kotak) - KITA KURANGI SEDIKIT BIAR MUAT
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10), 
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        // INI KUNCINYA: Ganti spaceBetween jadi spaceAround biar rata tengah
        mainAxisAlignment: MainAxisAlignment.spaceAround, 
        children: menuItems.map((item) {
          return InkWell(
            onTap: item['action'] as VoidCallback,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                Container(
                  width: 45, // Perkecil dikit biar proporsional
                  height: 45,
                  decoration: BoxDecoration(
                    color: (item['color'] as Color).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item['icon'] as IconData, 
                    color: item['color'] as Color,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item['label'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 11, // Font size pas
                    color: Colors.grey.shade400, 
                    fontWeight: FontWeight.w500
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    setState(() => isLoading = true);
    final notesData = await ApiService.getNotes(widget.user.id);
    final catsData = await ApiService.getCategories();
    if (!mounted) return;
    setState(() {
      allNotes = notesData;
      categories = catsData;
      _filterNotes();
      isLoading = false;
    });
  }

  void _filterNotes() {
    if (selectedCategoryName == "Semua") {
      filteredNotes = List.from(allNotes);
    } else {
      filteredNotes = allNotes.where((note) {
        return note.body.contains("[Kategori: $selectedCategoryName]");
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D), // Background Hitam Pekat
      body: Stack(
        children: [
          // Background Glow Effect
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2962FF).withOpacity(0.05),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                
                // === SISIPKAN DI SINI BRO ===
                _buildQuickMenu(), 
                // ============================
                
                _buildCategorySection(),
                Expanded(
                  child: isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: Color(0xFF2962FF)))
                      : _buildNotesList(),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildPremiumFAB(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Halo, ${widget.user.username}!",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
              Text(
                "My Notes",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded,
                  color: Colors.white70, size: 20),
              onPressed: () => _handleLogout(),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategorySection() {
    return Container(
      height: 45,
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          String name = index == 0 ? "Semua" : categories[index - 1].name;
          bool isSelected = selectedCategoryName == name;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategoryName = name;
                _filterNotes();
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF2962FF)
                    : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.white10,
                ),
              ),
              child: Text(
                name,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isSelected ? Colors.white : Colors.grey.shade400,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // === BAGIAN INI YANG DIUBAH JADI GRID 2 KOLOM ===
  Widget _buildNotesList() {
    if (filteredNotes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notes_rounded, size: 60, color: Colors.grey.shade800),
            const SizedBox(height: 16),
            Text("No notes found",
                style: GoogleFonts.inter(
                    color: Colors.grey.shade600, fontSize: 14)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 Kolom
        crossAxisSpacing: 16, // Jarak horizontal antar kartu
        mainAxisSpacing: 16, // Jarak vertikal antar kartu
        childAspectRatio: 0.85, // Mengatur tinggi kartu (makin kecil makin tinggi)
      ),
      itemCount: filteredNotes.length,
      itemBuilder: (context, index) {
        final note = filteredNotes[index];
        final cleanBody =
            note.body.replaceAll(RegExp(r'\n\n\[Kategori: .*\]'), '');

        // Ganti ListTile dengan Layout Column agar cocok di Grid
        return GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note, user: widget.user)),
            );
            if (result == true) _loadData();
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Text(
                    cleanBody,
                    maxLines: 6,
                    overflow: TextOverflow.fade,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPremiumFAB() {
    return FloatingActionButton(
      backgroundColor: const Color(0xFF2962FF),
      elevation: 10,
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddNoteScreen(user: widget.user)),
        );
        _loadData();
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
    );
  }

  void _handleLogout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }
}