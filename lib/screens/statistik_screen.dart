import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class StatistikScreen extends StatefulWidget {
  const StatistikScreen({super.key});

  @override
  State<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends State<StatistikScreen> {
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
      appBar: AppBar(
        title: const Text('Statistik Sampah'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _loading
          ? const LoadingWidget(message: 'Memuat statistik...')
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Total besar
                  _buildTotalCard(),
                  const SizedBox(height: 20),

                  // Keparahan
                  _buildSectionHeader('Tingkat Keparahan', Icons.warning_amber_rounded),
                  const SizedBox(height: 12),
                  _buildKeparahanSection(),
                  const SizedBox(height: 20),

                  // Status
                  _buildSectionHeader('Status Penanganan', Icons.assignment_outlined),
                  const SizedBox(height: 12),
                  _buildStatusSection(),
                  const SizedBox(height: 20),

                  // Pie-style visual
                  if (_total > 0) ...[
                    _buildSectionHeader('Proporsi Keparahan', Icons.pie_chart_outline_rounded),
                    const SizedBox(height: 12),
                    _buildProporsiSection(),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Laporan Tersimpan',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                '$_total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              const Text(
                'laporan di database lokal',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeparahanSection() {
    final items = [
      {
        'label': '🟢 Ringan',
        'value': _statKeparahan['Ringan'] ?? 0,
        'color': AppColors.ringan,
        'bg': AppColors.ringanBg,
      },
      {
        'label': '🟡 Sedang',
        'value': _statKeparahan['Sedang'] ?? 0,
        'color': AppColors.sedang,
        'bg': AppColors.sedangBg,
      },
      {
        'label': '🔴 Berat',
        'value': _statKeparahan['Berat'] ?? 0,
        'color': AppColors.berat,
        'bg': AppColors.beratBg,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: items.map((item) {
          final value = item['value'] as int;
          final pct = _total > 0 ? value / _total : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item['label'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: item['color'] as Color,
                      ),
                    ),
                    Text(
                      '$value laporan',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: AppColors.primarySurface,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      item['color'] as Color,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(pct * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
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
          final value = item['value'] as int;
          final pct = _total > 0 ? value / _total : 0.0;
          final isLast = i == items.length - 1;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: item['bg'] as Color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        size: 18,
                        color: item['color'] as Color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['label'] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: pct,
                              backgroundColor: AppColors.primarySurface,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                item['color'] as Color,
                              ),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$value',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: item['color'] as Color,
                          ),
                        ),
                        Text(
                          '${(pct * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!isLast) const Divider(height: 0.5, indent: 16, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProporsiSection() {
    if (_total == 0) return const SizedBox.shrink();

    final colors = [AppColors.ringan, AppColors.sedang, AppColors.berat];
    final labels = ['Ringan', 'Sedang', 'Berat'];
    final values = [
      _statKeparahan['Ringan'] ?? 0,
      _statKeparahan['Sedang'] ?? 0,
      _statKeparahan['Berat'] ?? 0,
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          // Progress bar berlapis
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 28,
              child: Row(
                children: List.generate(3, (i) {
                  final pct = values[i] / _total;
                  if (pct == 0) return const SizedBox.shrink();
                  return Flexible(
                    flex: values[i],
                    child: Container(color: colors[i]),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              if (values[i] == 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[i],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${labels[i]} ${(values[i] / _total * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
