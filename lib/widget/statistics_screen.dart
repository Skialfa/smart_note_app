import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note_model.dart';

class StatisticsScreen extends StatelessWidget {
  final List<NoteModel> notes;

  const StatisticsScreen({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    // 1. Hitung Logika Statistik
    int totalNotes = notes.length;
    
    // Hitung berapa note yang punya kategori tertentu
    // Kita cari string "[Kategori: ...]" di dalam body
    Map<String, int> catCount = {};
    int uncategorized = 0;

    for (var note in notes) {
      final regex = RegExp(r'\[Kategori: (.*?)\]');
      final match = regex.firstMatch(note.body);
      if (match != null) {
        String catName = match.group(1) ?? "Lainnya";
        catCount[catName] = (catCount[catName] ?? 0) + 1;
      } else {
        uncategorized++;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Statistik", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: const BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KARTU TOTAL
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2962FF), Color(0xFF0039CB)]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: const Color(0xFF2962FF).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5))],
              ),
              child: Column(
                children: [
                  Text("Total Catatan", style: GoogleFonts.inter(color: Colors.white70)),
                  const SizedBox(height: 10),
                  Text("$totalNotes", style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  Text("Keep writing!", style: GoogleFonts.inter(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text("Per Kategori", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),

            // LIST GRID KATEGORI
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                ...catCount.entries.map((e) => _buildStatCard(e.key, e.value, Colors.orangeAccent)),
                if (uncategorized > 0) _buildStatCard("Tanpa Kategori", uncategorized, Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("$count", style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 12)),
        ],
      ),
    );
  }
}