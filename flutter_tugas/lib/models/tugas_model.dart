// lib/models/tugas_model.dart

class TugasModel {
  String namaTugas;
  String mataKuliah;
  String deadline;
  bool isSelesai;

  TugasModel({
    required this.namaTugas,
    required this.mataKuliah,
    required this.deadline,
    this.isSelesai = false,
  });

  // Konversi dari Map (untuk disimpan ke Hive sebagai Map)
  Map<String, dynamic> toMap() {
    return {
      'namaTugas': namaTugas,
      'mataKuliah': mataKuliah,
      'deadline': deadline,
      'isSelesai': isSelesai,
    };
  }

  // Konversi dari Map ke TugasModel
  factory TugasModel.fromMap(Map<dynamic, dynamic> map) {
    return TugasModel(
      namaTugas: map['namaTugas'] ?? '',
      mataKuliah: map['mataKuliah'] ?? '',
      deadline: map['deadline'] ?? '',
      isSelesai: map['isSelesai'] ?? false,
    );
  }
}
