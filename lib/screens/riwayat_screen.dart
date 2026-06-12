import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/laporan_sampah.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/laporan_card.dart';
import 'detail_laporan_screen.dart';
import 'form_laporan_screen.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final _db = DatabaseHelper();
  final _searchCtrl = TextEditingController();

  List<LaporanSampah> _daftarLaporan = [];
  bool _loading = true;
  String _filterKeparahan = 'Semua';
  String _filterStatus = 'Semua';

  final List<String> _filterKeparahanOptions = [
    'Semua', 'Ringan', 'Sedang', 'Berat',
  ];
  final List<String> _filterStatusOptions = [
    'Semua', 'Belum Ditangani', 'Sedang Diproses', 'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final data = await _db.searchLaporan(
        keyword: _searchCtrl.text.trim(),
        tingkatKeparahan: _filterKeparahan == 'Semua' ? null : _filterKeparahan,
        status: _filterStatus == 'Semua' ? null : _filterStatus,
      );
      if (mounted) {
        setState(() {
          _daftarLaporan = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _hapusLaporan(int id) async {
    try {
      await _db.deleteLaporan(id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan berhasil dihapus'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus laporan: $e'),
            backgroundColor: AppColors.berat,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Laporan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Filter status',
            onPressed: _showFilterStatus,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search + filter keparahan
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                // Search bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Cari laporan...',
                      hintStyle: const TextStyle(color: AppColors.textHint),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, color: AppColors.textHint),
                              onPressed: () {
                                _searchCtrl.clear();
                                _loadData();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      filled: false,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Filter chip keparahan
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filterKeparahanOptions.map((opt) {
                      final isActive = _filterKeparahan == opt;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _filterKeparahan = opt);
                            _loadData();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              opt,
                              style: TextStyle(
                                color: isActive
                                    ? AppColors.primary
                                    : Colors.white,
                                fontSize: 12,
                                fontWeight: isActive
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Filter status aktif indicator
          if (_filterStatus != 'Semua')
            Container(
              color: AppColors.primarySurface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.filter_list_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Filter status: $_filterStatus',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      setState(() => _filterStatus = 'Semua');
                      _loadData();
                    },
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.berat,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Jumlah hasil
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  _loading
                      ? 'Memuat...'
                      : '${_daftarLaporan.length} laporan ditemukan',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // List laporan
          Expanded(
            child: _loading
                ? const LoadingWidget(message: 'Memuat laporan...')
                : _daftarLaporan.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.inbox_outlined,
                        title: _searchCtrl.text.isNotEmpty ||
                                _filterKeparahan != 'Semua' ||
                                _filterStatus != 'Semua'
                            ? 'Tidak ada laporan'
                            : 'Belum ada laporan',
                        subtitle: _searchCtrl.text.isNotEmpty ||
                                _filterKeparahan != 'Semua' ||
                                _filterStatus != 'Semua'
                            ? 'Coba ubah kata kunci atau filter pencarian'
                            : 'Buat laporan pertama kamu untuk memulai',
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: _daftarLaporan.length,
                          itemBuilder: (ctx, i) {
                            final laporan = _daftarLaporan[i];
                            return LaporanCard(
                              laporan: laporan,
                              onTap: () => _bukaDetail(laporan),
                              onDelete: () => _hapusLaporan(laporan.id!),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FormLaporanScreen(onSaved: _loadData),
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Laporan Baru'),
      ),
    );
  }

  void _bukaDetail(LaporanSampah laporan) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailLaporanScreen(
          laporan: laporan,
          onChanged: _loadData,
        ),
      ),
    );
  }

  void _showFilterStatus() {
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
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Filter Status Penanganan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ..._filterStatusOptions.map((opt) {
              return ListTile(
                title: Text(opt),
                trailing: _filterStatus == opt
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _filterStatus = opt);
                  _loadData();
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
