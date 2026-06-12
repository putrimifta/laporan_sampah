import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/laporan_sampah.dart';

/// DatabaseHelper menggunakan Singleton pattern agar hanya ada
/// satu instance database selama aplikasi berjalan.
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  static const String _dbName = 'ecoreport.db';
  static const int _dbVersion = 1;
  static const String _tableName = 'laporan_sampah';

  /// Getter database — inisialisasi otomatis jika belum ada
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Inisialisasi database dan buat tabel jika belum ada
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Buat tabel laporan_sampah sesuai skema modul
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        judul            TEXT    NOT NULL,
        deskripsi        TEXT    NOT NULL,
        foto_path        TEXT,
        latitude         REAL,
        longitude        REAL,
        tingkat_keparahan TEXT   NOT NULL,
        status           TEXT    NOT NULL DEFAULT 'Belum Ditangani',
        tanggal          TEXT    NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Untuk upgrade versi di masa depan
  }

  // ────────────────────────────────────────────────
  // CREATE
  // ────────────────────────────────────────────────

  /// Simpan laporan baru ke SQLite, return id yang di-generate
  Future<int> insertLaporan(LaporanSampah laporan) async {
    final db = await database;
    return await db.insert(
      _tableName,
      laporan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ────────────────────────────────────────────────
  // READ
  // ────────────────────────────────────────────────

  /// Ambil semua laporan, urut terbaru dulu
  Future<List<LaporanSampah>> getAllLaporan() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'tanggal DESC',
    );
    return maps.map((m) => LaporanSampah.fromMap(m)).toList();
  }

  /// Ambil laporan berdasarkan ID
  Future<LaporanSampah?> getLaporanById(int id) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return LaporanSampah.fromMap(maps.first);
  }

  /// Cari laporan berdasarkan keyword (judul, deskripsi)
  /// dan filter opsional tingkat_keparahan
  Future<List<LaporanSampah>> searchLaporan({
    String keyword = '',
    String? tingkatKeparahan,
    String? status,
  }) async {
    final db = await database;

    final List<String> conditions = [];
    final List<dynamic> args = [];

    if (keyword.isNotEmpty) {
      conditions.add('(judul LIKE ? OR deskripsi LIKE ?)');
      args.addAll(['%$keyword%', '%$keyword%']);
    }

    if (tingkatKeparahan != null && tingkatKeparahan != 'Semua') {
      conditions.add('tingkat_keparahan = ?');
      args.add(tingkatKeparahan);
    }

    if (status != null && status != 'Semua') {
      conditions.add('status = ?');
      args.add(status);
    }

    final whereClause = conditions.isEmpty ? null : conditions.join(' AND ');

    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: whereClause,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'tanggal DESC',
    );

    return maps.map((m) => LaporanSampah.fromMap(m)).toList();
  }

  /// Hitung jumlah laporan berdasarkan tingkat keparahan
  Future<Map<String, int>> getStatistikKeparahan() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT tingkat_keparahan, COUNT(*) as jumlah
      FROM $_tableName
      GROUP BY tingkat_keparahan
    ''');

    final Map<String, int> stats = {
      'Ringan': 0,
      'Sedang': 0,
      'Berat': 0,
    };

    for (final row in result) {
      final key = row['tingkat_keparahan'] as String;
      final count = row['jumlah'] as int;
      stats[key] = count;
    }

    return stats;
  }

  /// Hitung jumlah laporan berdasarkan status penanganan
  Future<Map<String, int>> getStatistikStatus() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT status, COUNT(*) as jumlah
      FROM $_tableName
      GROUP BY status
    ''');

    final Map<String, int> stats = {
      'Belum Ditangani': 0,
      'Sedang Diproses': 0,
      'Selesai': 0,
    };

    for (final row in result) {
      final key = row['status'] as String;
      final count = row['jumlah'] as int;
      stats[key] = count;
    }

    return stats;
  }

  /// Total seluruh laporan
  Future<int> getTotalLaporan() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM $_tableName');
    return (result.first['total'] as int?) ?? 0;
  }

  // ────────────────────────────────────────────────
  // UPDATE
  // ────────────────────────────────────────────────

  /// Update laporan yang sudah ada (berdasarkan id)
  Future<int> updateLaporan(LaporanSampah laporan) async {
    final db = await database;
    return await db.update(
      _tableName,
      laporan.toMap(),
      where: 'id = ?',
      whereArgs: [laporan.id],
    );
  }

  // ────────────────────────────────────────────────
  // DELETE
  // ────────────────────────────────────────────────

  /// Hapus laporan berdasarkan id
  Future<int> deleteLaporan(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Tutup koneksi database (opsional, untuk testing)
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
