import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Logo & nama
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'EcoReport',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Versi 1.0.0',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Aplikasi Pelaporan Titik Sampah Liar',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Tentang
          _buildCard(
            title: 'Tentang Aplikasi',
            children: [
              _buildItem(
                icon: Icons.info_outline_rounded,
                title: 'Deskripsi',
                subtitle:
                    'EcoReport adalah aplikasi mobile untuk melaporkan titik-titik sampah liar di lingkungan sekitar. Dibangun sebagai tugas Praktikum Teknologi Mobile Modul 6.',
              ),
              const Divider(height: 0.5, indent: 16, endIndent: 16),
              _buildItem(
                icon: Icons.school_outlined,
                title: 'Mata Kuliah',
                subtitle: 'Teknologi Mobile – Modul 6: Persistensi Data Lokal & Fitur Perangkat Keras',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Teknologi
          _buildCard(
            title: 'Teknologi yang Digunakan',
            children: [
              _buildItem(
                icon: Icons.code_rounded,
                title: 'Framework',
                subtitle: 'Flutter (Dart)',
              ),
              const Divider(height: 0.5, indent: 16, endIndent: 16),
              _buildItem(
                icon: Icons.storage_outlined,
                title: 'Database Lokal',
                subtitle: 'SQLite via sqflite ^2.3.0',
              ),
              const Divider(height: 0.5, indent: 16, endIndent: 16),
              _buildItem(
                icon: Icons.camera_alt_outlined,
                title: 'Kamera & Galeri',
                subtitle: 'image_picker ^1.0.4',
              ),
              const Divider(height: 0.5, indent: 16, endIndent: 16),
              _buildItem(
                icon: Icons.location_on_outlined,
                title: 'GPS & Lokasi',
                subtitle: 'geolocator ^10.1.0',
              ),
              const Divider(height: 0.5, indent: 16, endIndent: 16),
              _buildItem(
                icon: Icons.save_outlined,
                title: 'Preferensi',
                subtitle: 'shared_preferences ^2.2.0',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Fitur
          _buildCard(
            title: 'Fitur Utama',
            children: [
              _buildFeature('✅ Buat laporan dengan foto dari kamera'),
              _buildFeature('✅ Rekam koordinat GPS otomatis'),
              _buildFeature('✅ Simpan ke database SQLite lokal'),
              _buildFeature('✅ Riwayat laporan lengkap'),
              _buildFeature('✅ Detail laporan dengan foto'),
              _buildFeature('✅ Edit & hapus laporan'),
              _buildFeature('✅ Pencarian laporan'),
              _buildFeature('✅ Filter berdasarkan keparahan & status'),
              _buildFeature('✅ Statistik & proporsi laporan'),
              _buildFeature('✅ Tingkat keparahan (Ringan/Sedang/Berat)'),
              _buildFeature('✅ Status penanganan laporan'),
            ],
          ),
          const SizedBox(height: 20),

          Center(
            child: Text(
              'Dibuat dengan ♥ menggunakan Flutter',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textHint,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildItem({
    required IconData icon,
    required String title,
    required String subtitle,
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
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
          height: 1.4,
        ),
      ),
    );
  }
}
