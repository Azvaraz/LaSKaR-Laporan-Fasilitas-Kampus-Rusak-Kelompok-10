import 'package:flutter/material.dart';

import '../models/laporan_model.dart';
import '../models/master_models.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/laporan_service.dart';
import '../theme/laskar_theme.dart';
import '../widgets/laskar_widgets.dart';
import 'admin_detail_laporan_screen.dart';
import 'admin_master_tab.dart';
import 'login_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _navIndex = 0; // 0: Laporan, 1: Data Master

  List<LaporanModel> _semuaLaporan = [];
  List<GedungModel> _gedungList = [];

  String _searchQuery = '';
  String _filterStatus = 'semua';
  int? _filterGedungId;

  bool _loading = true;
  String? _error;

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        LaporanService.getAllLaporan(),
        LaporanService.getGedungList(),
      ]);
      if (!mounted) return;
      setState(() {
        _semuaLaporan = results[0] as List<LaporanModel>;
        _gedungList = results[1] as List<GedungModel>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  int _countStatus(String status) =>
      _semuaLaporan.where((l) => l.status == status).length;

  List<LaporanModel> get _filteredLaporan {
    return _semuaLaporan.where((l) {
      if (_filterStatus != 'semua' && l.status != _filterStatus) return false;
      if (_filterGedungId != null && l.idGedung != _filterGedungId) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchJudul = l.judul.toLowerCase().contains(q);
        final matchLokasi = l.lokasiDetail.toLowerCase().contains(q);
        final matchGedung = l.kodeGedung.toLowerCase().contains(q) ||
            l.namaGedung.toLowerCase().contains(q);
        final matchPelapor = (l.namaPelapor ?? '').toLowerCase().contains(q) ||
            (l.nimPelapor ?? '').toLowerCase().contains(q);
        return matchJudul || matchLokasi || matchGedung || matchPelapor;
      }
      return true;
    }).toList();
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _bukaKelola(LaporanModel laporan) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminDetailLaporanScreen(laporan: laporan),
      ),
    );
    if (updated == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileFrame(
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: 48,
          leading: const Padding(
            padding: EdgeInsets.only(left: 16),
            child: Center(child: LaskarLogo(size: 28)),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _navIndex == 0 ? 'Dashboard Admin' : 'Data Master',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                widget.user.namaLengkap,
                style: const TextStyle(
                  fontSize: 12,
                  color: LaskarColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
          actions: [
            if (_navIndex == 0)
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _loadData,
                icon: const Icon(Icons.refresh, size: 20),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton(
                onPressed: _logout,
                style: TextButton.styleFrom(
                  foregroundColor: LaskarColors.onSurfaceCard,
                  side: const BorderSide(color: LaskarColors.outlineSubtle),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Keluar', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: LaskarColors.outlineSubtle),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: _navIndex,
            onTap: (i) {
              setState(() => _navIndex = i);
              if (i == 0) _loadData();
            },
            backgroundColor: LaskarColors.surfaceCard,
            selectedItemColor: LaskarColors.primary,
            unselectedItemColor: LaskarColors.onSurfaceMuted,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_outlined),
                activeIcon: Icon(Icons.assignment),
                label: 'Laporan',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.folder_outlined),
                activeIcon: Icon(Icons.folder),
                label: 'Data Master',
              ),
            ],
          ),
        ),
        body: _navIndex == 1
            ? const AdminMasterTab()
            : _buildLaporanTab(),
      ),
    );
  }

  Widget _buildLaporanTab() {
    final list = _filteredLaporan;

    return RefreshIndicator(
      color: LaskarColors.primary,
      onRefresh: _loadData,
      child: _loading
          ? const Center(
              child: CircularProgressIndicator(color: LaskarColors.primary),
            )
          : _error != null
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    LaskarCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Gagal memuat data laporan',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(_error!, style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _loadData,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // 4 Kartu Ringkasan Statistik
                    Row(
                      children: [
                        _StatBox(
                          label: 'Total',
                          count: _semuaLaporan.length,
                          active: _filterStatus == 'semua',
                          onTap: () => setState(() => _filterStatus = 'semua'),
                        ),
                        const SizedBox(width: 8),
                        _StatBox(
                          label: 'Dilaporkan',
                          count: _countStatus('dilaporkan'),
                          active: _filterStatus == 'dilaporkan',
                          onTap: () =>
                              setState(() => _filterStatus = 'dilaporkan'),
                        ),
                        const SizedBox(width: 8),
                        _StatBox(
                          label: 'Ditangani',
                          count: _countStatus('ditangani'),
                          active: _filterStatus == 'ditangani',
                          onTap: () =>
                              setState(() => _filterStatus = 'ditangani'),
                        ),
                        const SizedBox(width: 8),
                        _StatBox(
                          label: 'Selesai',
                          count: _countStatus('selesai'),
                          active: _filterStatus == 'selesai',
                          onTap: () =>
                              setState(() => _filterStatus = 'selesai'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Kolom Pencarian
                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _searchQuery = v.trim()),
                      decoration: InputDecoration(
                        hintText: 'Cari judul, gedung, lokasi, atau pelapor...',
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 20,
                          color: LaskarColors.onSurfaceMuted,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Filter Gedung
                    DropdownButtonFormField<int?>(
                      value: _gedungList.any((g) => g.idGedung == _filterGedungId)
                          ? _filterGedungId
                          : null,
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Semua Gedung'),
                        ),
                        ..._gedungList.map(
                          (g) => DropdownMenuItem<int?>(
                            value: g.idGedung,
                            child: Text(
                              g.labelLengkap,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _filterGedungId = v),
                    ),
                    const SizedBox(height: 16),

                    // Daftar Laporan
                    if (list.isEmpty)
                      LaskarCard(
                        padding: const EdgeInsets.all(24),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.search_off_outlined,
                              size: 36,
                              color: LaskarColors.onSurfaceMuted,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Tidak ada laporan yang cocok',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...list.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _bukaKelola(item),
                            borderRadius: BorderRadius.circular(12),
                            child: LaskarCard(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 68,
                                      height: 68,
                                      color: LaskarColors.surfaceMuted,
                                      child: Image.network(
                                        item.fotoPath,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.broken_image_outlined,
                                          color: LaskarColors.onSurfaceMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.judul,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: LaskarColors
                                                      .onSurfaceCard,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            StatusBadge(status: item.status),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${item.kodeGedung} · ${item.lokasiDetail}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: LaskarColors.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Pelapor: ${item.namaPelapor ?? '-'} (${item.nimPelapor ?? '-'})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: LaskarColors.onSurfaceMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? LaskarColors.primary : LaskarColors.surfaceCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  active ? LaskarColors.primary : LaskarColors.outlineSubtle,
            ),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? LaskarColors.onPrimary
                      : LaskarColors.onSurfaceCard,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: active
                      ? LaskarColors.onPrimary
                      : LaskarColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}