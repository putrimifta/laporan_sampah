import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'utils/app_theme.dart';
import 'screens/beranda_screen.dart';
import 'screens/riwayat_screen.dart';
import 'screens/statistik_screen.dart';
import 'screens/tentang_screen.dart';
import 'screens/form_laporan_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale Bahasa Indonesia untuk format tanggal
  await initializeDateFormatting('id_ID', null);

  // Status bar transparan
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const EcoReportApp());
}

class EcoReportApp extends StatelessWidget {
  const EcoReportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoReport',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // Key untuk refresh beranda ketika laporan baru disimpan
  final GlobalKey<_BerandaWrapperState> _berandaKey = GlobalKey();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      _BerandaWrapper(
        key: _berandaKey,
        onBuatLaporan: _navigateToBuatLaporan,
      ),
      const RiwayatScreen(),
      const StatistikScreen(),
      const TentangScreen(),
    ];
  }

  void _navigateToBuatLaporan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormLaporanScreen(
          onSaved: () {
            // Refresh beranda setelah laporan disimpan
            _berandaKey.currentState?.refresh();
          },
        ),
      ),
    );
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) {
      // Tap tab yang sama → refresh
      if (index == 0) _berandaKey.currentState?.refresh();
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_outlined),
              activeIcon: Icon(Icons.list_alt_rounded),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'Statistik',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.info_outline_rounded),
              activeIcon: Icon(Icons.info_rounded),
              label: 'Tentang',
            ),
          ],
        ),
      ),
    );
  }
}

/// Wrapper supaya Beranda bisa di-refresh dari luar via GlobalKey
class _BerandaWrapper extends StatefulWidget {
  final VoidCallback onBuatLaporan;

  const _BerandaWrapper({super.key, required this.onBuatLaporan});

  @override
  State<_BerandaWrapper> createState() => _BerandaWrapperState();
}

class _BerandaWrapperState extends State<_BerandaWrapper> {
  int _refreshKey = 0;

  void refresh() {
    setState(() => _refreshKey++);
  }

  @override
  Widget build(BuildContext context) {
    return BerandaScreen(
      key: ValueKey(_refreshKey),
      onBuatLaporan: widget.onBuatLaporan,
    );
  }
}
