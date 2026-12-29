import 'package:flutter/material.dart';

import '../models/laporan_model.dart';
import '../models/master_models.dart';
import '../services/laporan_service.dart';
import '../services/master_service.dart';
import '../theme/laskar_theme.dart';
import '../widgets/laskar_widgets.dart';

class AdminDetailLaporanScreen extends StatefulWidget {
  const AdminDetailLaporanScreen({super.key, required this.laporan});

  final LaporanModel laporan;

  @override
  State<AdminDetailLaporanScreen> createState() =>
      _AdminDetailLaporanScreenState();
}

class _AdminDetailLaporanScreenState extends State<AdminDetailLaporanScreen> {
  late String _selectedStatus;
  int? _selectedPetugasId;
  late final TextEditingController _catatanController;

  List<PetugasModel> _petugasList = [];
  bool _loadingPetugas = true;
  bool _saving = false;

  bool get _isLocked => widget.laporan.status == 'selesai';

  /// Opsi status satu arah:
  /// - dilaporkan -> boleh tetap dilaporkan, ditangani, atau selesai
  /// - ditangani -> hanya boleh tetap ditangani atau selesai (tidak bisa mundur)
  /// - selesai -> terkunci
  List<String> get _allowedStatuses {
    switch (widget.laporan.status) {
      case 'dilaporkan':
        return const ['dilaporkan', 'ditangani', 'selesai'];
      case 'ditangani':
        return const ['ditangani', 'selesai'];
      default:
        return const ['selesai'];
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.laporan.status;
    _selectedPetugasId = widget.laporan.idPetugas;
    _catatanController = TextEditingController(
      text: widget.laporan.catatanPenyelesaian ?? '',
    );
    _loadPetugas();
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _loadPetugas() async {
    try {
      final list = await MasterService.getPetugasList();
      if (!mounted) return;
      setState(() {
        _petugasList = list;
        _loadingPetugas = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingPetugas = false);
      showLaskarToast(context, 'Gagal memuat daftar petugas: $e');
    }
  }

  String _labelStatus(String s) {
    if (s == 'ditangani') return 'Ditangani';
    if (s == 'selesai') return 'Selesai';
    return 'Dilaporkan';
  }

  Future<void> _simpanTindakLanjut() async {
    if (_isLocked) return;

    if ((_selectedStatus == 'ditangani' || _selectedStatus == 'selesai') &&
        _selectedPetugasId == null) {
      showLaskarToast(
        context,
        'Pilih petugas yang menangani laporan terlebih dahulu.',
      );
      return;
    }

    if (_selectedStatus == 'selesai' &&
        _catatanController.text.trim().isEmpty) {
      showLaskarToast(
        context,
        'Catatan penyelesaian wajib diisi sebelum menandai Selesai.',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await LaporanService.updateTindakLanjutLaporan(
        idLaporan: widget.laporan.idLaporan,
        statusBaru: _selectedStatus,
        idPetugas: _selectedPetugasId,
        catatanPenyelesaian: _catatanController.text,
      );
      if (!mounted) return;
      showLaskarToast(context, 'Tindak lanjut laporan berhasil disimpan.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showLaskarToast(context, 'Gagal menyimpan perubahan: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.laporan;

    return MobileFrame(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Kelola Laporan #${l.idLaporan}',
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
                height: 210,
                decoration: BoxDecoration(
                  color: LaskarColors.surfaceMuted,
                  border: Border.all(color: LaskarColors.outlineSubtle),
                ),
                child: Image.network(
                  l.fotoPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 36,
                      color: LaskarColors.onSurfaceMuted,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Ringkasan Laporan & Info Pelapor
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
                    'Masuk: ${formatTanggalIndo(l.tanggalLapor)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: LaskarColors.onSurfaceMuted,
                    ),
                  ),
                  const Divider(height: 24, color: LaskarColors.outlineSubtle),
                  _InfoRow(
                    label: 'Pelapor',
                    value: l.nimPelapor != null
                        ? '${l.namaPelapor ?? '-'} (${l.nimPelapor})'
                        : (l.namaPelapor ?? '-'),
                  ),
                  const SizedBox(height: 8),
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
                    'Deskripsi Kerusakan',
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
            const SizedBox(height: 16),

            // Form Tindak Lanjut Admin
            LaskarCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Tindak Lanjut Admin',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (_isLocked)
                        const Icon(
                          Icons.lock_outline,
                          size: 18,
                          color: LaskarColors.onSurfaceMuted,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLocked
                        ? 'Laporan sudah berstatus Selesai dan dikunci.'
                        : 'Status hanya bergerak maju (Dilaporkan → Ditangani → Selesai).',
                    style: const TextStyle(
                      fontSize: 12,
                      color: LaskarColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Status Penanganan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    isExpanded: true,
                    items: _allowedStatuses
                        .map(
                          (s) => DropdownMenuItem<String>(
                            value: s,
                            child: Text(_labelStatus(s)),
                          ),
                        )
                        .toList(),
                    onChanged: _isLocked
                        ? null
                        : (val) {
                            if (val != null) {
                              setState(() => _selectedStatus = val);
                            }
                          },
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Petugas Ditugaskan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  _loadingPetugas
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: LinearProgressIndicator(
                            color: LaskarColors.primary,
                          ),
                        )
                      : DropdownButtonFormField<int?>(
                          value: _petugasList.any(
                            (p) => p.idPetugas == _selectedPetugasId,
                          )
                              ? _selectedPetugasId
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            hintText: 'Pilih petugas lapangan',
                          ),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('-- Belum ditugaskan --'),
                            ),
                            ..._petugasList.map(
                              (p) => DropdownMenuItem<int?>(
                                value: p.idPetugas,
                                child: Text(
                                  '${p.namaPetugas} (${p.bidang})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: _isLocked
                              ? null
                              : (val) =>
                                  setState(() => _selectedPetugasId = val),
                        ),
                  const SizedBox(height: 16),

                  const Text(
                    'Catatan Penyelesaian / Tindak Lanjut',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _catatanController,
                    enabled: !_isLocked,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText:
                          'Tulis progres perbaikan atau hasil penyelesaian...',
                    ),
                  ),

                  if (!_isLocked) ...[
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _saving ? null : _simpanTindakLanjut,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Simpan Perubahan'),
                    ),
                  ],
                ],
              ),
            ),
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