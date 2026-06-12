import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/laporan_sampah.dart';
import '../utils/app_theme.dart';
import 'common_widgets.dart';

class LaporanCard extends StatelessWidget {
  final LaporanSampah laporan;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const LaporanCard({
    super.key,
    required this.laporan,
    this.onTap,
    this.onDelete,
  });

  String _formatTanggal(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return DateFormat('d MMMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: laporan.fotoPath != null &&
                          laporan.fotoPath!.isNotEmpty &&
                          File(laporan.fotoPath!).existsSync()
                      ? Image.file(
                          File(laporan.fotoPath!),
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: AppColors.primarySurface,
                          child: const Icon(
                            Icons.image_outlined,
                            color: AppColors.primaryLight,
                            size: 28,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),

              // Info laporan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul
                    Text(
                      laporan.judul,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Badges
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        KeparahanBadge(
                          tingkat: laporan.tingkatKeparahan,
                          compact: true,
                        ),
                        StatusBadge(
                          status: laporan.status,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Lokasi & tanggal
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 11,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatTanggal(laporan.tanggal),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textHint,
                          ),
                        ),
                        if (laporan.latitude != null) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.location_on_outlined,
                            size: 11,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${laporan.latitude!.toStringAsFixed(4)}, ${laporan.longitude!.toStringAsFixed(4)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Tombol hapus cepat
              if (onDelete != null)
                IconButton(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.berat,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Hapus laporan?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Laporan "${laporan.judul}" akan dihapus secara permanen.',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.berat),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
