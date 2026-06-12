import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../database/database_helper.dart';
import '../models/laporan_sampah.dart';
import '../utils/app_theme.dart';

class FormLaporanScreen extends StatefulWidget {
  /// Jika laporan != null, mode Edit. Jika null, mode Buat Baru.
  final LaporanSampah? laporan;
  final VoidCallback? onSaved;

  const FormLaporanScreen({super.key, this.laporan, this.onSaved});

  @override
  State<FormLaporanScreen> createState() => _FormLaporanScreenState();
}

class _FormLaporanScreenState extends State<FormLaporanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _db = DatabaseHelper();
  final _picker = ImagePicker();

  String? _fotoPath;
  double? _latitude;
  double? _longitude;
  String _tingkatKeparahan = TingkatKeparahan.ringan;
  String _status = StatusPenanganan.belum;

  bool _loadingGps = false;
  bool _saving = false;

  bool get _isEdit => widget.laporan != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final l = widget.laporan!;
      _judulCtrl.text = l.judul;
      _deskripsiCtrl.text = l.deskripsi;
      _fotoPath = l.fotoPath;
      _latitude = l.latitude;
      _longitude = l.longitude;
      _tingkatKeparahan = l.tingkatKeparahan;
      _status = l.status;
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  // ─── Kamera ──────────────────────────────────────
  Future<void> _ambilFoto() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() => _fotoPath = file.path);
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Tidak dapat mengakses kamera: $e', isError: true);
      }
    }
  }

  Future<void> _pilihDariGaleri() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() => _fotoPath = file.path);
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Tidak dapat membuka galeri: $e', isError: true);
      }
    }
  }

  void _showFotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
              title: const Text('Ambil foto dari kamera'),
              onTap: () {
                Navigator.pop(context);
                _ambilFoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(context);
                _pilihDariGaleri();
              },
            ),
            if (_fotoPath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: AppColors.berat),
                title: const Text('Hapus foto', style: TextStyle(color: AppColors.berat)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _fotoPath = null);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ─── GPS ─────────────────────────────────────────
  Future<void> _ambilLokasi() async {
    setState(() => _loadingGps = true);
    try {
      // Cek apakah GPS aktif
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Layanan GPS tidak aktif. Aktifkan GPS di pengaturan.');
      }

      // Cek & minta izin
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak pengguna.');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. Ubah di Pengaturan > Aplikasi.',
        );
      }

      // Ambil posisi
      final Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      if (mounted) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
        });
        _showSnack('Lokasi berhasil diambil ✓');
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Gagal ambil lokasi: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loadingGps = false);
    }
  }

  // ─── Simpan ──────────────────────────────────────
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final sekarang = DateTime.now().toIso8601String();

      if (_isEdit) {
        // Mode Edit — update data existing
        final updated = widget.laporan!.copyWith(
          judul: _judulCtrl.text.trim(),
          deskripsi: _deskripsiCtrl.text.trim(),
          fotoPath: _fotoPath,
          latitude: _latitude,
          longitude: _longitude,
          tingkatKeparahan: _tingkatKeparahan,
          status: _status,
        );
        await _db.updateLaporan(updated);
        if (mounted) _showSnack('Laporan berhasil diperbarui ✓');
      } else {
        // Mode Buat Baru — insert ke SQLite
        final laporan = LaporanSampah(
          judul: _judulCtrl.text.trim(),
          deskripsi: _deskripsiCtrl.text.trim(),
          fotoPath: _fotoPath,
          latitude: _latitude,
          longitude: _longitude,
          tingkatKeparahan: _tingkatKeparahan,
          status: _status,
          tanggal: sekarang,
        );
        final id = await _db.insertLaporan(laporan);
        if (mounted) _showSnack('Laporan #$id berhasil disimpan ✓');
      }

      widget.onSaved?.call();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        _showSnack('Gagal menyimpan laporan: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.berat : AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Laporan' : 'Buat Laporan Baru'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Foto ──
            _buildSectionTitle('Foto Bukti'),
            const SizedBox(height: 8),
            _buildFotoSection(),
            const SizedBox(height: 20),

            // ── Lokasi GPS ──
            _buildSectionTitle('Lokasi GPS'),
            const SizedBox(height: 8),
            _buildGpsSection(),
            const SizedBox(height: 20),

            // ── Data Laporan ──
            _buildSectionTitle('Data Laporan'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul Laporan *',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Judul laporan tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _deskripsiCtrl,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Kondisi *',
                prefixIcon: Icon(Icons.description_outlined),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Deskripsi tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Dropdown keparahan
            _buildDropdownKeparahan(),
            const SizedBox(height: 12),

            // Dropdown status
            _buildDropdownStatus(),
            const SizedBox(height: 28),

            // Tombol simpan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _simpan,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(_isEdit ? Icons.save_rounded : Icons.check_rounded),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Laporan'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildFotoSection() {
    return GestureDetector(
      onTap: _showFotoOptions,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: _fotoPath != null ? 200 : 120,
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          border: Border.all(
            color: _fotoPath != null
                ? AppColors.primaryLight
                : AppColors.primaryLighter,
            width: _fotoPath != null ? 1 : 1.5,
            style: _fotoPath != null ? BorderStyle.solid : BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: _fotoPath != null && File(_fotoPath!).existsSync()
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      File(_fotoPath!),
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 32,
                    color: AppColors.primaryLight,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap untuk ambil foto',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Text(
                    'Kamera atau galeri',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildGpsSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _latitude != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Koordinat berhasil diambil',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lat: ${_latitude!.toStringAsFixed(6)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontFamily: 'monospace',
                        ),
                      ),
                      Text(
                        'Lon: ${_longitude!.toStringAsFixed(6)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  )
                : const Text(
                    'Belum ada koordinat GPS',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
          ),
          _loadingGps
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              : TextButton.icon(
                  onPressed: _ambilLokasi,
                  icon: const Icon(Icons.my_location_rounded, size: 16),
                  label: Text(_latitude != null ? 'Perbarui' : 'Ambil GPS'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildDropdownKeparahan() {
    final Map<String, String> emojis = {
      TingkatKeparahan.ringan: '🟢',
      TingkatKeparahan.sedang: '🟡',
      TingkatKeparahan.berat: '🔴',
    };

    return DropdownButtonFormField<String>(
      value: _tingkatKeparahan,
      decoration: const InputDecoration(
        labelText: 'Tingkat Keparahan *',
        prefixIcon: Icon(Icons.warning_amber_rounded),
      ),
      items: TingkatKeparahan.values.map((v) {
        return DropdownMenuItem(
          value: v,
          child: Text('${emojis[v]} $v'),
        );
      }).toList(),
      onChanged: (v) {
        if (v != null) setState(() => _tingkatKeparahan = v);
      },
    );
  }

  Widget _buildDropdownStatus() {
    return DropdownButtonFormField<String>(
      value: _status,
      decoration: const InputDecoration(
        labelText: 'Status Penanganan *',
        prefixIcon: Icon(Icons.assignment_outlined),
      ),
      items: StatusPenanganan.values.map((v) {
        return DropdownMenuItem(value: v, child: Text(v));
      }).toList(),
      onChanged: (v) {
        if (v != null) setState(() => _status = v);
      },
    );
  }
}
