import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/master_models.dart';
import '../models/user_model.dart';
import '../services/laporan_service.dart';
import '../theme/laskar_theme.dart';
import '../widgets/laskar_widgets.dart';

class BuatLaporanScreen extends StatefulWidget {
  const BuatLaporanScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<BuatLaporanScreen> createState() => _BuatLaporanScreenState();
}

class _BuatLaporanScreenState extends State<BuatLaporanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _lokasiDetail = TextEditingController();
  final _deskripsi = TextEditingController();
  final _picker = ImagePicker();

  List<KategoriModel> _kategoriList = [];
  List<GedungModel> _gedungList = [];
  int? _selectedKategoriId;
  int? _selectedGedungId;

  Uint8List? _fotoBytes;
  String? _fotoName;

  bool _loadingMaster = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadMasterData();
  }

  @override
  void dispose() {
    _judul.dispose();
    _lokasiDetail.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _loadMasterData() async {
    try {
      final results = await Future.wait([
        LaporanService.getKategoriList(),
        LaporanService.getGedungList(),
      ]);
      if (!mounted) return;
      setState(() {
        _kategoriList = results[0] as List<KategoriModel>;
        _gedungList = results[1] as List<GedungModel>;
        _loadingMaster = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMaster = false);
      showLaskarToast(context, 'Gagal memuat data kategori/gedung: $e');
    }
  }

  Future<void> _pilihFoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _fotoBytes = bytes;
        _fotoName = picked.name;
      });
    } catch (e) {
      if (!mounted) return;
      showLaskarToast(context, 'Gagal mengambil foto: $e');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fotoBytes == null || _fotoName == null) {
      showLaskarToast(context, 'Foto bukti kerusakan wajib dilampirkan.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await LaporanService.buatLaporan(
        idUsers: widget.user.idUsers,
        idKategori: _selectedKategoriId!,
        idGedung: _selectedGedungId!,
        judul: _judul.text,
        lokasiDetail: _lokasiDetail.text,
        deskripsi: _deskripsi.text,
        fotoBytes: _fotoBytes!,
        fileName: _fotoName!,
      );
      if (!mounted) return;
      showLaskarToast(context, 'Laporan berhasil dikirim.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showLaskarToast(context, 'Gagal mengirim laporan: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileFrame(
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Buat Laporan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(
                'Laporkan kerusakan fasilitas kampus',
                style: TextStyle(
                  fontSize: 12,
                  color: LaskarColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
        body: _loadingMaster
            ? const Center(
                child: CircularProgressIndicator(color: LaskarColors.primary),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: LaskarCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Judul Laporan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _judul,
                          maxLength: 150,
                          decoration: const InputDecoration(
                            hintText: 'Contoh: AC Ruang 302 Tidak Dingin',
                            counterText: '',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Judul laporan wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Kategori Kerusakan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          value: _selectedKategoriId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            hintText: 'Pilih kategori',
                          ),
                          items: _kategoriList
                              .map(
                                (k) => DropdownMenuItem<int>(
                                  value: k.idKategori,
                                  child: Text(k.namaKategori),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedKategoriId = v),
                          validator: (v) =>
                              v == null ? 'Kategori wajib dipilih' : null,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Gedung',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          value: _selectedGedungId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            hintText: 'Pilih gedung',
                          ),
                          items: _gedungList
                              .map(
                                (g) => DropdownMenuItem<int>(
                                  value: g.idGedung,
                                  child: Text(
                                    g.labelLengkap,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedGedungId = v),
                          validator: (v) =>
                              v == null ? 'Gedung wajib dipilih' : null,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Lokasi Detail',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _lokasiDetail,
                          maxLength: 100,
                          decoration: const InputDecoration(
                            hintText: 'Contoh: Lantai 3, Ruang J.302',
                            counterText: '',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Lokasi detail wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Deskripsi Kerusakan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _deskripsi,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            hintText:
                                'Jelaskan kondisi kerusakan agar teknisi mudah mengecek...',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Deskripsi wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Foto Bukti Kerusakan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (_fotoBytes != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: double.infinity,
                              height: 190,
                              color: LaskarColors.surfaceMuted,
                              child: Image.memory(
                                _fotoBytes!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ] else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            decoration: BoxDecoration(
                              color: LaskarColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: LaskarColors.outlineSubtle,
                              ),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  color: LaskarColors.onSurfaceMuted,
                                  size: 28,
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Belum ada foto dipilih',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: LaskarColors.onSurfaceMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _submitting
                                    ? null
                                    : () => _pilihFoto(ImageSource.camera),
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 18,
                                ),
                                label: const Text('Kamera'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _submitting
                                    ? null
                                    : () => _pilihFoto(ImageSource.gallery),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 18,
                                ),
                                label: const Text('Galeri'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        FilledButton(
                          onPressed: _submitting ? null : _submit,
                          child: _submitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Kirim Laporan'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}