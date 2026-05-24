// lib/services/hive_service.dart

import 'package:hive/hive.dart';
import '../models/tugas_model.dart';

class HiveService {
  static const String boxName = 'tugasBox';
  final Box _myBox = Hive.box(boxName);

  // CREATE: Tambah tugas baru
  void createTugas(TugasModel tugas) {
    _myBox.add(tugas.toMap());
  }

  // READ: Ambil semua daftar tugas
  List<TugasModel> readTugas() {
    return _myBox.values
        .map((e) => TugasModel.fromMap(e as Map))
        .toList();
  }

  // UPDATE: Edit tugas
  void updateTugas(int index, TugasModel tugasBaru) {
    _myBox.putAt(index, tugasBaru.toMap());
  }

  // DELETE: Hapus tugas
  void deleteTugas(int index) {
    _myBox.deleteAt(index);
  }

  // Toggle status selesai
  void toggleSelesai(int index) {
    final tugas = TugasModel.fromMap(_myBox.getAt(index) as Map);
    tugas.isSelesai = !tugas.isSelesai;
    _myBox.putAt(index, tugas.toMap());
  }

  // Statistik
  int totalTugas() => _myBox.length;

  int totalSelesai() {
    return readTugas().where((t) => t.isSelesai).length;
  }

  int totalBelumSelesai() {
    return readTugas().where((t) => !t.isSelesai).length;
  }
}
