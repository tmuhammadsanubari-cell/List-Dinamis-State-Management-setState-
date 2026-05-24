// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/tugas_model.dart';
import '../services/hive_service.dart';
import '../services/session_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/tugas_card.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HiveService _hiveService = HiveService();
  List<TugasModel> _daftarTugas = [];
  String _nimUser = '';

  // Filter: 'semua', 'belum', 'selesai'
  String _filter = 'semua';

  @override
  void initState() {
    super.initState();
    _loadTugas();
    _loadNim();
  }

  void _loadTugas() {
    setState(() {
      _daftarTugas = _hiveService.readTugas();
    });
  }

  Future<void> _loadNim() async {
    final nim = await SessionService.getNim();
    setState(() => _nimUser = nim);
  }

  List<TugasModel> get _filteredTugas {
    if (_filter == 'selesai') return _daftarTugas.where((t) => t.isSelesai).toList();
    if (_filter == 'belum') return _daftarTugas.where((t) => !t.isSelesai).toList();
    return _daftarTugas;
  }

  // ============================================================
  //  FORM DIALOG (Create & Update)
  // ============================================================
  void _showForm(BuildContext context, int? index) {
    final namaTugasCtrl = TextEditingController();
    final mataKuliahCtrl = TextEditingController();
    final deadlineCtrl = TextEditingController();

    if (index != null) {
      final t = _daftarTugas[index];
      namaTugasCtrl.text = t.namaTugas;
      mataKuliahCtrl.text = t.mataKuliah;
      deadlineCtrl.text = t.deadline;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(
              index == null ? Icons.add_task : Icons.edit_note,
              color: const Color(0xFF3F51B5),
            ),
            const SizedBox(width: 8),
            Text(
              index == null ? 'Tambah Tugas' : 'Edit Tugas',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField(namaTugasCtrl, 'Nama Tugas', Icons.assignment_outlined,
                  hint: 'Misal: Review Jurnal K3'),
              const SizedBox(height: 12),
              _buildDialogField(mataKuliahCtrl, 'Mata Kuliah', Icons.book_outlined,
                  hint: 'Misal: Pemrograman Mobile'),
              const SizedBox(height: 12),
              // Deadline picker
              TextField(
                controller: deadlineCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Deadline',
                  hintText: 'Pilih tanggal deadline',
                  prefixIcon: const Icon(Icons.calendar_today, color: Color(0xFF3F51B5)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF3F51B5)),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8F9FF),
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2030),
                    builder: (context, child) => Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(primary: Color(0xFF3F51B5)),
                      ),
                      child: child!,
                    ),
                  );
                  if (picked != null) {
                    deadlineCtrl.text =
                        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F51B5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              if (namaTugasCtrl.text.isEmpty ||
                  mataKuliahCtrl.text.isEmpty ||
                  deadlineCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Semua field harus diisi!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              final tugas = TugasModel(
                namaTugas: namaTugasCtrl.text.trim(),
                mataKuliah: mataKuliahCtrl.text.trim(),
                deadline: deadlineCtrl.text.trim(),
                isSelesai: index != null ? _daftarTugas[index].isSelesai : false,
              );
              if (index == null) {
                _hiveService.createTugas(tugas);
              } else {
                _hiveService.updateTugas(index, tugas);
              }
              _loadTugas();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(index == null ? 'Tugas berhasil ditambahkan!' : 'Tugas berhasil diperbarui!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogField(
      TextEditingController ctrl, String label, IconData icon,
      {String hint = ''}) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF3F51B5)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF3F51B5)),
        ),
        filled: true,
        fillColor: const Color(0xFFF8F9FF),
      ),
    );
  }

  // ============================================================
  //  DELETE DIALOG
  // ============================================================
  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Tugas?'),
        content: Text('Yakin ingin menghapus "${_daftarTugas[index].namaTugas}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              _hiveService.deleteTugas(index);
              _loadTugas();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tugas dihapus.'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  //  LOGOUT
  // ============================================================
  void _doLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout?'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await SessionService.logout();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  // ============================================================
  //  BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final total = _hiveService.totalTugas();
    final selesai = _hiveService.totalSelesai();
    final belum = _hiveService.totalBelumSelesai();
    final filtered = _filteredTugas;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3F51B5),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daftar Tugas',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (_nimUser.isNotEmpty)
              Text(
                'NIM: $_nimUser',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _doLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // ---- Statistik Header ----
          Container(
            color: const Color(0xFF3F51B5),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Row(
              children: [
                StatCard(label: 'Total Tugas', value: total, color: Colors.white, icon: Icons.list_alt),
                const SizedBox(width: 8),
                StatCard(label: 'Selesai', value: selesai, color: Colors.greenAccent, icon: Icons.check_circle_outline),
                const SizedBox(width: 8),
                StatCard(label: 'Belum', value: belum, color: Colors.orangeAccent, icon: Icons.hourglass_empty),
              ],
            ),
          ),

          // ---- Filter Tabs ----
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _filterChip('Semua', 'semua', total),
                const SizedBox(width: 8),
                _filterChip('Belum', 'belum', belum),
                const SizedBox(width: 8),
                _filterChip('Selesai', 'selesai', selesai),
              ],
            ),
          ),

          // ---- List Tugas ----
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _filter == 'selesai'
                              ? Icons.emoji_events_outlined
                              : Icons.assignment_outlined,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _filter == 'selesai'
                              ? 'Belum ada tugas selesai.'
                              : _filter == 'belum'
                                  ? 'Semua tugas sudah selesai! 🎉'
                                  : 'Tidak ada tugas saat ini.\nTambahkan tugas baru!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 90),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      // Cari index asli dari _daftarTugas
                      final realIndex = _daftarTugas.indexOf(filtered[i]);
                      return TugasCard(
                        tugas: filtered[i],
                        onEdit: () => _showForm(context, realIndex),
                        onDelete: () => _confirmDelete(realIndex),
                        onToggle: () {
                          _hiveService.toggleSelesai(realIndex);
                          _loadTugas();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                filtered[i].isSelesai
                                    ? '${filtered[i].namaTugas} ditandai belum selesai.'
                                    : '${filtered[i].namaTugas} selesai! 🎉',
                              ),
                              backgroundColor:
                                  filtered[i].isSelesai ? Colors.orange : Colors.green,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF3F51B5),
        foregroundColor: Colors.white,
        onPressed: () => _showForm(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }

  Widget _filterChip(String label, String value, int count) {
    final isActive = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF3F51B5) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? const Color(0xFF3F51B5) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey.shade600,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
