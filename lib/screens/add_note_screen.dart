import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AddNoteScreen extends StatefulWidget {
  final UserModel user;
  const AddNoteScreen({super.key, required this.user});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  List<CategoryModel> categories = [];
  CategoryModel? selectedCategory;

  bool isReminderOn = false;
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() async {
    print("DEBUG: Sedang mengambil kategori..."); // Cek 1
    final data = await ApiService.getCategories();
    
    print("DEBUG: Data didapat: ${data.length} item"); // Cek 2
    
    if (mounted) {
      setState(() => categories = data);
    }
  }

  void _showAddCategoryDialog() {
    final catController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10)),
        title: Text("Kategori Baru",
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, color: Colors.white)),
        content: TextField(
          controller: catController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Contoh: Pekerjaan",
            hintStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
            enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white10)),
            focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF2962FF))),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Batal",
                style: GoogleFonts.poppins(color: Colors.grey.shade500)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2962FF),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              if (catController.text.isNotEmpty) {
                await ApiService.createCategory(catController.text);
                if (!mounted) return;
                Navigator.pop(ctx);
                _loadCategories();
              }
            },
            child: Text("Simpan",
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _saveAll() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Judul tidak boleh kosong")),
      );
      return;
    }

    String finalBody = _bodyController.text;
    if (selectedCategory != null) {
      finalBody += "\n\n[Kategori: ${selectedCategory!.name}]";
    }

    final String? newNoteId = await ApiService.createNote(
      widget.user.id,
      _titleController.text,
      finalBody,
    );

    if (newNoteId != null) {
      if (isReminderOn) {
        String dateStr = selectedDate.toLocal().toString().split(' ')[0];
        String timeStr = selectedTime.format(context);
        String message = "Ingatkan: ${_titleController.text} pada $dateStr pukul $timeStr";
        
        // PERUBAHAN DISINI: Masukkan widget.user.id sebagai parameter pertama
        await ApiService.createReminder(widget.user.id, newNoteId, message); 
      }
      if (mounted) Navigator.pop(context);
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
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "NEW NOTE",
          style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: 2),
        ),
        actions: [
          IconButton(
            onPressed: _saveAll,
            icon: const Icon(Icons.check_circle_rounded,
                color: Color(0xFF2962FF), size: 28),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TITLE INPUT
            TextField(
              controller: _titleController,
              style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
              decoration: InputDecoration(
                hintText: "Judul Catatan",
                hintStyle: TextStyle(color: Colors.grey.shade800),
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 10),
            
            // BODY INPUT
            TextField(
              controller: _bodyController,
              maxLines: null,
              minLines: 10,
              style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.grey.shade400,
                  height: 1.6),
              decoration: InputDecoration(
                hintText: "Mulai menulis sesuatu yang luar biasa...",
                hintStyle: TextStyle(color: Colors.grey.shade800),
                border: InputBorder.none,
              ),
            ),

            const SizedBox(height: 30),
            Text("SETTING",
                style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2962FF),
                    letterSpacing: 2)),
            const SizedBox(height: 15),

            // SETTINGS CARD
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.category_outlined,
                        color: Colors.white70),
                    title: Text("Kategori",
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontSize: 14)),
                    trailing: TextButton(
                      onPressed: _showAddCategoryDialog,
                      child: const Text("+ Baru",
                          style: TextStyle(color: Color(0xFF2962FF))),
                    ),
                    // ... di dalam subtitle ListTile ...
                    subtitle: DropdownButtonHideUnderline(
                      child: DropdownButton<CategoryModel>(
                        value: selectedCategory,
                        dropdownColor: const Color(0xFF1A1A1A),
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white24),
                        
                        // UBAH BAGIAN HINT INI:
                        hint: Text(
                          categories.isEmpty ? "Loading / Kosong..." : "Pilih Kategori",
                          style: TextStyle(color: categories.isEmpty ? Colors.red : Colors.grey.shade600)
                        ),
                        
                        // Pastikan items tidak null
                        items: categories.map((cat) {
                          return DropdownMenuItem(
                              value: cat,
                              child: Text(cat.name,
                                  style: GoogleFonts.poppins(color: Colors.white)));
                        }).toList(),
                        
                        // Kunci agar tidak error saat list kosong
                        onChanged: categories.isEmpty ? null : (val) => // Disable jika kosong
                            setState(() => selectedCategory = val),
                      ),
                    ),
                  ),
                  const Divider(color: Colors.white10, indent: 20, endIndent: 20),
                  SwitchListTile(
                    secondary: const Icon(Icons.alarm_on_rounded,
                        color: Colors.white70),
                    title: Text("Ingatkan Saya",
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontSize: 14)),
                    activeColor: const Color(0xFF2962FF),
                    value: isReminderOn,
                    onChanged: (val) => setState(() => isReminderOn = val),
                  ),
                  if (isReminderOn)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(
                        children: [
                          _buildDateTimePickerBtn(
                            icon: Icons.calendar_today_rounded,
                            label:
                                "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                            onTap: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2030),
                              );
                              if (d != null) setState(() => selectedDate = d);
                            },
                          ),
                          const SizedBox(width: 10),
                          _buildDateTimePickerBtn(
                            icon: Icons.access_time_filled_rounded,
                            label: selectedTime.format(context),
                            onTap: () async {
                              final t = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now());
                              if (t != null) setState(() => selectedTime = t);
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 100), // Spasi bawah agar tidak mentok
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimePickerBtn(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: const Color(0xFF2962FF)),
              const SizedBox(width: 8),
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: Colors.grey.shade400)),
            ],
          ),
        ),
      ),
    );
  }
}