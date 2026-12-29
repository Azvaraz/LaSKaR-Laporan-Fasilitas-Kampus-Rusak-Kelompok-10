import 'package:flutter/material.dart';

import '../models/master_models.dart';
import '../services/laporan_service.dart';
import '../services/master_service.dart';
import '../theme/laskar_theme.dart';
import '../widgets/laskar_widgets.dart';

class AdminMasterTab extends StatefulWidget {
  const AdminMasterTab({super.key});

  @override
  State<AdminMasterTab> createState() => _AdminMasterTabState();
}

class _AdminMasterTabState extends State<AdminMasterTab> {
  int _subTab = 0; // 0: Petugas, 1: Gedung, 2: Kategori
  bool _loading = true;

  List<PetugasModel> _petugas = [];
  List<GedungModel> _gedung = [];
  List<KategoriModel> _kategori = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        MasterService.getPetugasList(),
        LaporanService.getGedungList(),
        LaporanService.getKategoriList(),
      ]);
      if (!mounted) return;
      setState(() {
        _petugas = results[0] as List<PetugasModel>;
        _gedung = results[1] as List<GedungModel>;
        _kategori = results[2] as List<KategoriModel>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showLaskarToast(context, 'Gagal memuat data master: $e');
    }
  }

  Future<void> _hapusItem({
    required String judul,
    required Future<void> Function() onDelete,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LaskarColors.surfaceCard,
        title: Text(
          'Hapus $judul?',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'Data yang masih terhubung dengan laporan tidak dapat dihapus.',
          style: TextStyle(fontSize: 13),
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
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await onDelete();
      if (!mounted) return;
      showLaskarToast(context, '$judul berhasil dihapus.');
      _loadAll();
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().contains('23503')
          ? 'Gagal menghapus: data masih digunakan pada laporan.'
          : 'Gagal menghapus: $e';
      showLaskarToast(context, msg);
    }
  }

  // --- DIALOG PETUGAS ---
  Future<void> _formPetugas([PetugasModel? item]) async {
    final formKey = GlobalKey<FormState>();
    var nama = item?.namaPetugas ?? '';
    var bidang = item?.bidang ?? '';
    var noHp = item?.noHp ?? '';
    var saving = false;
    String? errorMsg;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: LaskarColors.surfaceCard,
          title: Text(
            item == null ? 'Tambah Petugas' : 'Edit Petugas',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: nama,
                    onChanged: (v) => nama = v,
                    decoration:
                        const InputDecoration(labelText: 'Nama Petugas'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: bidang,
                    onChanged: (v) => bidang = v,
                    decoration: const InputDecoration(
                      labelText: 'Bidang (misal: Kelistrikan, AC)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: noHp,
                    onChanged: (v) => noHp = v,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Nomor HP'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorMsg!,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: LaskarColors.onSurfaceMuted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() {
                        saving = true;
                        errorMsg = null;
                      });
                      try {
                        if (item == null) {
                          await MasterService.tambahPetugas(
                            namaPetugas: nama,
                            bidang: bidang,
                            noHp: noHp,
                          );
                        } else {
                          await MasterService.updatePetugas(
                            idPetugas: item.idPetugas,
                            namaPetugas: nama,
                            bidang: bidang,
                            noHp: noHp,
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() {
                            saving = false;
                            errorMsg = 'Gagal menyimpan: $e';
                          });
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      if (mounted) showLaskarToast(context, 'Data petugas tersimpan.');
      _loadAll();
    }
  }

  // --- DIALOG GEDUNG ---
  Future<void> _formGedung([GedungModel? item]) async {
    final formKey = GlobalKey<FormState>();
    var kode = item?.kodeGedung ?? '';
    var nama = item?.namaGedung ?? '';
    var saving = false;
    String? errorMsg;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: LaskarColors.surfaceCard,
          title: Text(
            item == null ? 'Tambah Gedung' : 'Edit Gedung',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: kode,
                    onChanged: (v) => kode = v,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Kode Gedung (misal: GD-D)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: nama,
                    onChanged: (v) => nama = v,
                    decoration: const InputDecoration(labelText: 'Nama Gedung'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorMsg!,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: LaskarColors.onSurfaceMuted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() {
                        saving = true;
                        errorMsg = null;
                      });
                      try {
                        if (item == null) {
                          await MasterService.tambahGedung(
                            kodeGedung: kode,
                            namaGedung: nama,
                          );
                        } else {
                          await MasterService.updateGedung(
                            idGedung: item.idGedung,
                            kodeGedung: kode,
                            namaGedung: nama,
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() {
                            saving = false;
                            errorMsg = 'Gagal menyimpan: $e';
                          });
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      if (mounted) showLaskarToast(context, 'Data gedung tersimpan.');
      _loadAll();
    }
  }

  // --- DIALOG KATEGORI ---
  Future<void> _formKategori([KategoriModel? item]) async {
    final formKey = GlobalKey<FormState>();
    var nama = item?.namaKategori ?? '';
    var ket = item?.keterangan ?? '';
    var saving = false;
    String? errorMsg;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: LaskarColors.surfaceCard,
          title: Text(
            item == null ? 'Tambah Kategori' : 'Edit Kategori',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: nama,
                    onChanged: (v) => nama = v,
                    decoration:
                        const InputDecoration(labelText: 'Nama Kategori'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: ket,
                    onChanged: (v) => ket = v,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan (opsional)',
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorMsg!,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: LaskarColors.onSurfaceMuted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() {
                        saving = true;
                        errorMsg = null;
                      });
                      try {
                        if (item == null) {
                          await MasterService.tambahKategori(
                            namaKategori: nama,
                            keterangan: ket,
                          );
                        } else {
                          await MasterService.updateKategori(
                            idKategori: item.idKategori,
                            namaKategori: nama,
                            keterangan: ket,
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() {
                            saving = false;
                            errorMsg = 'Gagal menyimpan: $e';
                          });
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      if (mounted) showLaskarToast(context, 'Data kategori tersimpan.');
      _loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCurrentEmpty = (_subTab == 0 && _petugas.isEmpty) ||
        (_subTab == 1 && _gedung.isEmpty) ||
        (_subTab == 2 && _kategori.isEmpty);

    return Column(
      children: [
        // Sub-Tab Switcher
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: LaskarColors.surfaceCard,
            border: Border(
              bottom: BorderSide(color: LaskarColors.outlineSubtle),
            ),
          ),
          child: Row(
            children: [
              _SegmentButton(
                label: 'Petugas (${_petugas.length})',
                selected: _subTab == 0,
                onTap: () => setState(() => _subTab = 0),
              ),
              const SizedBox(width: 8),
              _SegmentButton(
                label: 'Gedung (${_gedung.length})',
                selected: _subTab == 1,
                onTap: () => setState(() => _subTab = 1),
              ),
              const SizedBox(width: 8),
              _SegmentButton(
                label: 'Kategori (${_kategori.length})',
                selected: _subTab == 2,
                onTap: () => setState(() => _subTab = 2),
              ),
            ],
          ),
        ),

        // Tombol Tambah
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: OutlinedButton.icon(
            onPressed: () {
              if (_subTab == 0) _formPetugas();
              if (_subTab == 1) _formGedung();
              if (_subTab == 2) _formKategori();
            },
            icon: const Icon(Icons.add, size: 18),
            label: Text(
              _subTab == 0
                  ? 'Tambah Petugas'
                  : _subTab == 1
                      ? 'Tambah Gedung'
                      : 'Tambah Kategori',
            ),
          ),
        ),

        // List Data Master
        Expanded(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: LaskarColors.primary),
                )
              : RefreshIndicator(
                  color: LaskarColors.primary,
                  onRefresh: _loadAll,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (isCurrentEmpty)
                        LaskarCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.inbox_outlined,
                                size: 36,
                                color: LaskarColors.onSurfaceMuted,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _subTab == 0
                                    ? 'Belum ada data petugas'
                                    : _subTab == 1
                                        ? 'Belum ada data gedung'
                                        : 'Belum ada data kategori',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_subTab == 0)
                        ..._petugas.map(
                          (p) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: LaskarCard(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.namaPetugas,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${p.bidang} · ${p.noHp}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: LaskarColors.onSurfaceMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                    ),
                                    onPressed: () => _formPetugas(p),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _hapusItem(
                                      judul: p.namaPetugas,
                                      onDelete: () => MasterService.hapusPetugas(
                                        p.idPetugas,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (_subTab == 1)
                        ..._gedung.map(
                          (g) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: LaskarCard(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          g.kodeGedung,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: LaskarColors.onSurfaceMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          g.namaGedung,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                    ),
                                    onPressed: () => _formGedung(g),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _hapusItem(
                                      judul: g.labelLengkap,
                                      onDelete: () =>
                                          MasterService.hapusGedung(g.idGedung),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (_subTab == 2)
                        ..._kategori.map(
                          (k) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: LaskarCard(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          k.namaKategori,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (k.keterangan != null &&
                                            k.keterangan!.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            k.keterangan!,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color:
                                                  LaskarColors.onSurfaceMuted,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                    ),
                                    onPressed: () => _formKategori(k),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _hapusItem(
                                      judul: k.namaKategori,
                                      onDelete: () =>
                                          MasterService.hapusKategori(
                                        k.idKategori,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? LaskarColors.primary : LaskarColors.surfaceMuted,
            borderRadius: BorderRadius.circular(8),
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
      ),
    );
  }
}