import 'package:flutter/material.dart';

import '../models/laporan_model.dart';
import '../services/laporan_service.dart';
import '../theme/laskar_theme.dart';
import '../widgets/laskar_widgets.dart';

class DetailLaporanScreen extends StatefulWidget {
  const DetailLaporanScreen({super.key, required this.laporan});

  final LaporanModel laporan;

  @override
  State<DetailLaporanScreen> createState() => _DetailLaporanScreenState();
}

class _DetailLaporanScreenState extends State<DetailLaporanScreen> {
  bool _deleting = false;

  int get _stepIndex {
    if (widget.laporan.status == 'selesai') return 2;
    if (widget.laporan.status == 'ditangani') return 1;
    return 0;
  }

  Future<void> _konfirmasiHapus() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LaskarColors.surfaceCard,
        title: const Text(
          'Hapus Laporan?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'Laporan yang masih berstatus Dilaporkan akan dihapus permanen.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: LaskarColors.onSurfaceMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (ok != true) return;
    setState(() => _deleting = true);
    try {
      await LaporanService.hapusLaporan(widget.laporan.idLaporan);
      if (!mounted) return;
      showLaskarToast(context, 'Laporan berhasil dihapus.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showLaskarToast(context, 'Gagal menghapus laporan: $e');
      setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.laporan;

    return MobileFrame(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Detail Laporan #${l.idLaporan}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Foto Bukti
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: LaskarColors.surfaceMuted,
                  border: Border.all(color: LaskarColors.outlineSubtle),
                ),
                child: Image.network(
                  l.fotoPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          size: 36,
                          color: LaskarColors.onSurfaceMuted,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Foto tidak dapat dimuat',
                          style: TextStyle(
                            fontSize: 12,
                            color: LaskarColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Judul & Progres Status
            LaskarCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          l.judul,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: LaskarColors.onSurfaceCard,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: l.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Dilaporkan pada ${formatTanggalIndo(l.tanggalLapor)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: LaskarColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _StepDot(label: 'Dilaporkan', active: _stepIndex >= 0),
                      _StepLine(active: _stepIndex >= 1),
                      _StepDot(label: 'Ditangani', active: _stepIndex >= 1),
                      _StepLine(active: _stepIndex >= 2),
                      _StepDot(label: 'Selesai', active: _stepIndex >= 2),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Detail Lokasi & Deskripsi
            LaskarCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Kerusakan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(label: 'Kategori', value: l.namaKategori),
                  const SizedBox(height: 8),
                  _InfoRow(
                    label: 'Gedung',
                    value: '${l.kodeGedung} — ${l.namaGedung}',
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'Lokasi Detail', value: l.lokasiDetail),
                  const Divider(height: 24, color: LaskarColors.outlineSubtle),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 12,
                      color: LaskarColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.deskripsi,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),

            // Info Petugas & Catatan (jika sudah ditindaklanjuti)
            if (l.namaPetugas != null ||
                (l.catatanPenyelesaian != null &&
                    l.catatanPenyelesaian!.trim().isNotEmpty)) ...[
              const SizedBox(height: 12),
              LaskarCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tindak Lanjut Petugas',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (l.namaPetugas != null) ...[
                      _InfoRow(label: 'Petugas', value: l.namaPetugas!),
                      const SizedBox(height: 8),
                      _InfoRow(label: 'Bidang', value: l.bidangPetugas ?? '-'),
                      const SizedBox(height: 8),
                      _InfoRow(label: 'Kontak', value: l.noHpPetugas ?? '-'),
                    ],
                    if (l.catatanPenyelesaian != null &&
                        l.catatanPenyelesaian!.trim().isNotEmpty) ...[
                      const Divider(
                        height: 24,
                        color: LaskarColors.outlineSubtle,
                      ),
                      const Text(
                        'Catatan Penyelesaian',
                        style: TextStyle(
                          fontSize: 12,
                          color: LaskarColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.catatanPenyelesaian!,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // Tombol Hapus hanya muncul selama status masih 'dilaporkan'
            if (l.status == 'dilaporkan') ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _deleting ? null : _konfirmasiHapus,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(_deleting ? 'Menghapus...' : 'Hapus Laporan'),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: LaskarColors.onSurfaceMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: LaskarColors.onSurfaceCard,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: active ? LaskarColors.primary : LaskarColors.surfaceMuted,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? LaskarColors.primary : LaskarColors.outlineStrong,
            ),
          ),
          child: active
              ? const Icon(Icons.check, size: 12, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active
                ? LaskarColors.onSurfaceCard
                : LaskarColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18),
        color: active ? LaskarColors.primary : LaskarColors.outlineSubtle,
      ),
    );
  }
}