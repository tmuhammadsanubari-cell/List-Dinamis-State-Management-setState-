// lib/widgets/tugas_card.dart

import 'package:flutter/material.dart';
import '../models/tugas_model.dart';

class TugasCard extends StatelessWidget {
  final TugasModel tugas;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const TugasCard({
    super.key,
    required this.tugas,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  Color _deadlineColor() {
    try {
      final parts = tugas.deadline.split('-');
      if (parts.length != 3) return Colors.grey;
      final deadlineDate = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      final now = DateTime.now();
      final diff = deadlineDate.difference(now).inDays;
      if (tugas.isSelesai) return Colors.green;
      if (diff < 0) return Colors.red;
      if (diff <= 3) return Colors.orange;
      return Colors.blue;
    } catch (_) {
      return Colors.grey;
    }
  }

  String _deadlineLabel() {
    try {
      final parts = tugas.deadline.split('-');
      if (parts.length != 3) return tugas.deadline;
      final deadlineDate = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      final now = DateTime.now();
      final diff = deadlineDate.difference(now).inDays;
      if (tugas.isSelesai) return '✓ Selesai';
      if (diff < 0) return 'Terlambat ${diff.abs()} hari';
      if (diff == 0) return 'Hari ini!';
      if (diff == 1) return 'Besok!';
      return '${diff} hari lagi';
    } catch (_) {
      return tugas.deadline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _deadlineColor();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: tugas.isSelesai ? Colors.green.withOpacity(0.4) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tugas.isSelesai ? Colors.green : Colors.grey.shade200,
              border: Border.all(
                color: tugas.isSelesai ? Colors.green : Colors.grey.shade400,
                width: 2,
              ),
            ),
            child: tugas.isSelesai
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        ),
        title: Text(
          tugas.namaTugas,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            decoration: tugas.isSelesai ? TextDecoration.lineThrough : null,
            color: tugas.isSelesai ? Colors.grey : Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3),
            Row(
              children: [
                const Icon(Icons.book_outlined, size: 13, color: Colors.indigo),
                const SizedBox(width: 4),
                Text(
                  tugas.mataKuliah,
                  style: const TextStyle(fontSize: 12, color: Colors.indigo),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 13, color: color),
                const SizedBox(width: 4),
                Text(
                  '${tugas.deadline}  •  ${_deadlineLabel()}',
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
              onPressed: onEdit,
              tooltip: 'Edit',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
              onPressed: onDelete,
              tooltip: 'Hapus',
            ),
          ],
        ),
      ),
    );
  }
}
