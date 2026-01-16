import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart'; 

class CalendarScreen extends StatefulWidget {
  final UserModel user; // Tambahkan variable user
  
  // Wajibkan user dikirim saat dipanggil
  const CalendarScreen({super.key, required this.user});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  List<ReminderModel> reminders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  void _loadReminders() async {
    // Panggil API pakai ID User yang sedang login
    final data = await ApiService.getReminders(widget.user.id);
    if (mounted) {
      setState(() {
        reminders = data;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Jadwal Pengingat", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: const BackButton(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2962FF)))
          : reminders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.event_busy, size: 60, color: Colors.white24),
                      const SizedBox(height: 16),
                      Text("Belum ada jadwal", style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: reminders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final rem = reminders[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.alarm, color: Colors.orange),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              rem.message,
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}