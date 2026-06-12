import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/laporan_sampah.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'form_laporan_screen.dart';

class DetailLaporanScreen extends StatefulWidget {
  final LaporanSampah laporan;
  final VoidCallback? onChanged;

  const DetailLaporanScreen({
    super.key,
    required this.laporan,
    this.onChanged,
  });

  @override
  State<DetailLaporanScreen> createState() => _DetailLaporanScreenState();
}

class _DetailLaporanScreenState extends State<DetailLaporanScreen> {
  final _db = DatabaseHelper();
  late LaporanSampah _laporan;

  @override
  void initState() {
    super.initState();
    _laporan = widget.laporan;
  }

  Future<void> _refreshData() async {
    final updated = await _db.getLaporanById(_laporan.id!);
    if (updated != null && mounted) {
      setState(() => _laporan = updated);
    }
  }

  String _formatTanggal(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return DateFormat('EEEE, d MMMM yyyy – HH:mm', 'id_ID').format(dt);
    } catch (_) {
      return iso;
    }
  }

  Future<void> _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormLaporanScreen(
          laporan: _laporan,
          onSaved: () {
            _refreshData();
            widget.onChanged?.call();
          },
        ),
      ),
    );
  }

  Future<void> _hapus() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Hapus laporan?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Laporan "${_laporan.judul}" akan dihapus secara permanen dan tidak bisa dipulihkan.',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.berat,
              elevation: 0,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && _laporan.id != null) {
      await _db.deleteLaporan(_laporan.id!);
      widget.onChanged?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan berhasil dihapus'),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit laporan',
            onPressed: _edit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Hapus laporan',
            onPressed: _hapus,
          ),
        ],
      ),
      body: ListView(
        children: [
          // Foto
          _buildFotoSection(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul
                Text(
                  _laporan.judul,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                // Badges
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    KeparahanBadge(tingkat: _laporan.tingkatKeparahan),
                    StatusBadge(status: _laporan.status),
                  ],
                ),
                const SizedBox(height: 20),

                // Info grid
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      _buildInfoTile(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tanggal laporan',
                        value: _formatTanggal(_laporan.tanggal),
                      ),
                      const Divider(height: 0.5, indent: 16, endIndent: 16),
                      _buildInfoTile(
                        icon: Icons.location_on_outlined,
                        label: 'Koordinat GPS',
                        value: _laporan.latitude != null
                            ? 'Lat: ${_laporan.latitude!.toStringAsFixed(6)}\nLon: ${_laporan.longitude!.toStringAsFixed(6)}'
                            : 'Tidak tersedia',
                        valueColor: _laporan.latitude != null
                            ? AppColors.primary
                            : AppColors.textHint,
                        isMonospace: _laporan.latitude != null,
                      ),
                      const Divider(height: 0.5, indent: 16, endIndent: 16),
                      _buildInfoTile(
                        icon: Icons.photo_outlined,
                        label: 'Foto bukti',
                        value: _laporan.fotoPath != null
                            ? 'Tersedia'
                            : 'Tidak ada foto',
                        valueColor: _laporan.fotoPath != null
                            ? AppColors.primary
                            : AppColors.textHint,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Deskripsi
                const Text(
                  'Deskripsi kondisi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Text(
                    _laporan.deskripsi,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol aksi
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _hapus,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Hapus'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.berat,
                          side: const BorderSide(color: AppColors.berat),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _edit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit laporan'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFotoSection() {
    final hasPhoto = _laporan.fotoPath != null &&
        _laporan.fotoPath!.isNotEmpty &&
        File(_laporan.fotoPath!).existsSync();

    if (hasPhoto) {
      return Container(
        height: 260,
        color: Colors.black,
        child: Image.file(
          File(_laporan.fotoPath!),
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      height: 160,
      color: AppColors.primarySurface,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported_outlined,
              size: 40, color: AppColors.primaryLight),
          SizedBox(height: 8),
          Text(
            'Tidak ada foto',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isMonospace = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryLight),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    color: valueColor ?? AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontFamily: isMonospace ? 'monospace' : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
