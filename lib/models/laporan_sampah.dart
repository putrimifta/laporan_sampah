class LaporanSampah {
  final int? id;
  final String judul;
  final String deskripsi;
  final String? fotoPath;
  final double? latitude;
  final double? longitude;
  final String tingkatKeparahan; // 'Ringan', 'Sedang', 'Berat'
  final String status; // 'Belum Ditangani', 'Sedang Diproses', 'Selesai'
  final String tanggal; // ISO 8601 string

  const LaporanSampah({
    this.id,
    required this.judul,
    required this.deskripsi,
    this.fotoPath,
    this.latitude,
    this.longitude,
    required this.tingkatKeparahan,
    required this.status,
    required this.tanggal,
  });

  // Convert model → Map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'foto_path': fotoPath,
      'latitude': latitude,
      'longitude': longitude,
      'tingkat_keparahan': tingkatKeparahan,
      'status': status,
      'tanggal': tanggal,
    };
  }

  // Convert Map (dari SQLite) → model
  factory LaporanSampah.fromMap(Map<String, dynamic> map) {
    return LaporanSampah(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      deskripsi: map['deskripsi'] as String,
      fotoPath: map['foto_path'] as String?,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      tingkatKeparahan: map['tingkat_keparahan'] as String,
      status: map['status'] as String,
      tanggal: map['tanggal'] as String,
    );
  }

  // CopyWith untuk update sebagian field
  LaporanSampah copyWith({
    int? id,
    String? judul,
    String? deskripsi,
    String? fotoPath,
    double? latitude,
    double? longitude,
    String? tingkatKeparahan,
    String? status,
    String? tanggal,
  }) {
    return LaporanSampah(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      fotoPath: fotoPath ?? this.fotoPath,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      tingkatKeparahan: tingkatKeparahan ?? this.tingkatKeparahan,
      status: status ?? this.status,
      tanggal: tanggal ?? this.tanggal,
    );
  }

  @override
  String toString() {
    return 'LaporanSampah(id: $id, judul: $judul, tingkatKeparahan: $tingkatKeparahan, status: $status)';
  }
}

// Konstanta untuk nilai enum-like
class TingkatKeparahan {
  static const String ringan = 'Ringan';
  static const String sedang = 'Sedang';
  static const String berat = 'Berat';

  static const List<String> values = [ringan, sedang, berat];
}

class StatusPenanganan {
  static const String belum = 'Belum Ditangani';
  static const String proses = 'Sedang Diproses';
  static const String selesai = 'Selesai';

  static const List<String> values = [belum, proses, selesai];
}
