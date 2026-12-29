import 'package:flutter/material.dart';

import '../models/laporan_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/laporan_service.dart';
import '../theme/laskar_theme.dart';
import '../widgets/laskar_widgets.dart';
import 'buat_laporan_screen.dart';
import 'detail_laporan_screen.dart';
import 'login_screen.dart';

class MahasiswaHomeScreen extends StatefulWidget {
  const MahasiswaHomeScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<MahasiswaHomeScreen> createState() => _MahasiswaHomeScreenState();
}

class _MahasiswaHomeScreenState extends State<MahasiswaHomeScreen> {
  List<LaporanModel> _semuaLaporan = [];
  String _filterStatus = 'semua';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLaporan();
  }

  Future<void> _loadLaporan() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await LaporanService.getLaporanByUser(widget.user.idUsers);
      if (!mounted) return;
      setState(() {
        _semuaLaporan = data;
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

  List<LaporanModel> get _laporanTampil {
    if (_filterStatus == 'semua') return _semuaLaporan;
    return _semuaLaporan.where((l) => l.status == _filterStatus).toList();
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _bukaBuatLaporan() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BuatLaporanScreen(user: widget.user),
      ),
    );
    if (created == true) {
      _loadLaporan();
    }
  }

  Future<void> _bukaDetail(LaporanModel laporan) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailLaporanScreen(laporan: laporan),
      ),
    );
    if (changed == true) {
      _loadLaporan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _laporanTampil;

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
              const Text(
                'Laporan Saya',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(
                widget.user.nim != null
                    ? '${widget.user.namaLengkap} · ${widget.user.nim}'
                    : widget.user.namaLengkap,
                style: const TextStyle(
                  fontSize: 12,
                  color: LaskarColors.onSurfaceMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _loadLaporan,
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
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _bukaBuatLaporan,
          backgroundColor: LaskarColors.primary,
          foregroundColor: LaskarColors.onPrimary,
          elevation: 2,
          icon: const Icon(Icons.add, size: 20),
          label: const Text(
            'Buat Laporan',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        body: Column(
          children: [
            // Bar Filter Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: LaskarColors.surfaceCard,
                border: Border(
                  bottom: BorderSide(color: LaskarColors.outlineSubtle),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipItem(
                      label: 'Semua (${_semuaLaporan.length})',
                      selected: _filterStatus == 'semua',
                      onTap: () => setState(() => _filterStatus = 'semua'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipItem(
                      label: 'Dilaporkan',
                      selected: _filterStatus == 'dilaporkan',
                      onTap: () => setState(() => _filterStatus = 'dilaporkan'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipItem(
                      label: 'Ditangani',
                      selected: _filterStatus == 'ditangani',
                      onTap: () => setState(() => _filterStatus = 'ditangani'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipItem(
                      label: 'Selesai',
                      selected: _filterStatus == 'selesai',
                      onTap: () => setState(() => _filterStatus = 'selesai'),
                    ),
                  ],
                ),
              ),
            ),

            // Daftar Laporan
            Expanded(
              child: RefreshIndicator(
                color: LaskarColors.primary,
                onRefresh: _loadLaporan,
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: LaskarColors.primary,
                        ),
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
                                      'Gagal memuat laporan',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _error!,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      onPressed: _loadLaporan,
                                      child: const Text('Coba Lagi'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : filtered.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  const SizedBox(height: 48),
                                  LaskarCard(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.inbox_outlined,
                                          size: 40,
                                          color: LaskarColors.onSurfaceMuted,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          _semuaLaporan.isEmpty
                                              ? 'Belum ada laporan'
                                              : 'Tidak ada laporan dengan status ini',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Tekan tombol Buat Laporan di bawah untuk melaporkan kerusakan fasilitas kampus.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: LaskarColors.onSurfaceMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 16, 16, 92),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = filtered[index];
                                  return _LaporanCardItem(
                                    laporan: item,
                                    onTap: () => _bukaDetail(item),
                                  );
                                },
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? LaskarColors.primary : LaskarColors.surfaceCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? LaskarColors.primary : LaskarColors.outlineSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? LaskarColors.onPrimary : LaskarColors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _LaporanCardItem extends StatelessWidget {
  const _LaporanCardItem({required this.laporan, required this.onTap});

  final LaporanModel laporan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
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
                  laporan.fotoPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    color: LaskarColors.onSurfaceMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          laporan.judul,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: LaskarColors.onSurfaceCard,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: laporan.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${laporan.kodeGedung} · ${laporan.lokasiDetail}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: LaskarColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${laporan.namaKategori} · ${formatTanggalIndo(laporan.tanggalLapor)}',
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
    );
  }
}