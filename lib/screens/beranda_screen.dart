import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/app_theme.dart';

class BerandaScreen extends StatefulWidget {
  final VoidCallback onBuatLaporan;

  const BerandaScreen({super.key, required this.onBuatLaporan});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  final _db = DatabaseHelper();

  int _total = 0;
  Map<String, int> _statKeparahan = {'Ringan': 0, 'Sedang': 0, 'Berat': 0};
  Map<String, int> _statStatus = {
    'Belum Ditangani': 0,
    'Sedang Diproses': 0,
    'Selesai': 0,
  };
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final total = await _db.getTotalLaporan();
      final keparahan = await _db.getStatistikKeparahan();
      final status = await _db.getStatistikStatus();
      if (mounted) {
        setState(() {
          _total = total;
          _statKeparahan = keparahan;
          _statStatus = status;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            // Header hijau dengan gradient tipis
            SliverAppBar(
              expandedHeight: 140,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(color: AppColors.primary),
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.eco_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EcoReport',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Laporkan titik sampah liar',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: _loading
                  ? const SizedBox(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Total laporan besar
                          _buildTotalCard(),
                          const SizedBox(height: 16),

                          // Judul section
                          const Text(
                            'Berdasarkan keparahan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Grid keparahan
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  label: 'Ringan',
                                  value: _statKeparahan['Ringan'] ?? 0,
                                  emoji: '🟢',
                                  color: AppColors.ringan,
                                  bg: AppColors.ringanBg,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildStatCard(
                                  label: 'Sedang',
                                  value: _statKeparahan['Sedang'] ?? 0,
                                  emoji: '🟡',
                                  color: AppColors.sedang,
                                  bg: AppColors.sedangBg,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildStatCard(
                                  label: 'Berat',
                                  value: _statKeparahan['Berat'] ?? 0,
                                  emoji: '🔴',
                                  color: AppColors.berat,
                                  bg: AppColors.beratBg,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Status penanganan
                          const Text(
                            'Status penanganan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildStatusSection(),

                          const SizedBox(height: 20),

                          // Tombol buat laporan
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: widget.onBuatLaporan,
                              icon: const Icon(Icons.add_rounded, size: 20),
                              label: const Text('Buat Laporan Baru'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              'Tarik ke bawah untuk memperbarui data',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textHint,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Laporan',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                '$_total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required int value,
    required String emoji,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    final items = [
      {
        'label': 'Belum Ditangani',
        'value': _statStatus['Belum Ditangani'] ?? 0,
        'color': AppColors.belum,
        'bg': AppColors.belumBg,
        'icon': Icons.hourglass_empty_rounded,
      },
      {
        'label': 'Sedang Diproses',
        'value': _statStatus['Sedang Diproses'] ?? 0,
        'color': AppColors.proses,
        'bg': AppColors.prosesBg,
        'icon': Icons.autorenew_rounded,
      },
      {
        'label': 'Selesai',
        'value': _statStatus['Selesai'] ?? 0,
        'color': AppColors.selesai,
        'bg': AppColors.selesaiBg,
        'icon': Icons.check_circle_outline_rounded,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isLast = i == items.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: item['bg'] as Color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        size: 16,
                        color: item['color'] as Color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item['label'] as String,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${item['value']}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: item['color'] as Color,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                const Divider(height: 0.5, indent: 16, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}
