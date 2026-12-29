import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/laporan_model.dart';
import '../models/master_models.dart';

class LaporanService {
  static final _db = Supabase.instance.client;
  static const _bucket = 'foto-laporan';

  static const _selectLaporan =
      '*, '
      'kategori(id_kategori, nama_kategori), '
      'gedung(id_gedung, kode_gedung, nama_gedung), '
      'petugas(id_petugas, nama_petugas, bidang, no_hp), '
      'users(id_users, nama_lengkap, nim)';

  static Future<List<KategoriModel>> getKategoriList() async {
    final res = await _db.from('kategori').select().order('nama_kategori');
    return (res as List)
        .map((e) => KategoriModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<GedungModel>> getGedungList() async {
    final res = await _db.from('gedung').select().order('kode_gedung');
    return (res as List)
        .map((e) => GedungModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<LaporanModel>> getLaporanByUser(int idUsers) async {
    final res = await _db
        .from('laporan')
        .select(_selectLaporan)
        .eq('id_users', idUsers)
        .order('tanggal_lapor', ascending: false);

    return (res as List)
        .map((e) => LaporanModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<LaporanModel>> getAllLaporan() async {
    final res = await _db
        .from('laporan')
        .select(_selectLaporan)
        .order('tanggal_lapor', ascending: false);

    return (res as List)
        .map((e) => LaporanModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> buatLaporan({
    required int idUsers,
    required int idKategori,
    required int idGedung,
    required String judul,
    required String lokasiDetail,
    required String deskripsi,
    required Uint8List fotoBytes,
    required String fileName,
  }) async {
    final ext = _extractExt(fileName);
    final storagePath =
        'laporan_${idUsers}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _db.storage.from(_bucket).uploadBinary(
          storagePath,
          fotoBytes,
          fileOptions: FileOptions(
            contentType: _mimeType(ext),
            upsert: false,
          ),
        );

    final publicUrl = _db.storage.from(_bucket).getPublicUrl(storagePath);

    await _db.from('laporan').insert({
      'id_users': idUsers,
      'id_kategori': idKategori,
      'id_gedung': idGedung,
      'judul': judul.trim(),
      'lokasi_detail': lokasiDetail.trim(),
      'deskripsi': deskripsi.trim(),
      'foto_path': publicUrl,
      'status': 'dilaporkan',
    });
  }

  static Future<void> updateTindakLanjutLaporan({
    required int idLaporan,
    required String statusBaru,
    int? idPetugas,
    String? catatanPenyelesaian,
  }) async {
    final catatanBersih = catatanPenyelesaian?.trim();
    await _db
        .from('laporan')
        .update({
          'status': statusBaru,
          'id_petugas': idPetugas,
          'catatan_penyelesaian':
              (catatanBersih == null || catatanBersih.isEmpty)
                  ? null
                  : catatanBersih,
          'diperbarui_pada': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id_laporan', idLaporan)
        .neq('status', 'selesai');
  }

  static Future<void> hapusLaporan(
    int idLaporan, {
    String? fotoPath,
  }) async {
    final deleted = await _db
        .from('laporan')
        .delete()
        .eq('id_laporan', idLaporan)
        .eq('status', 'dilaporkan')
        .select('id_laporan');

    if (deleted.isEmpty) {
      throw Exception(
        'Laporan sudah ditindaklanjuti sehingga tidak dapat dihapus.',
      );
    }

    if (fotoPath != null && fotoPath.isNotEmpty) {
      const marker = '/object/public/$_bucket/';
      final idx = fotoPath.indexOf(marker);
      if (idx != -1) {
        final filePath = Uri.decodeComponent(
          fotoPath.substring(idx + marker.length).split('?').first,
        );
        if (filePath.isNotEmpty) {
          try {
            await _db.storage.from(_bucket).remove([filePath]);
          } catch (_) {
            // Biarkan penghapusan laporan tetap sukses jika Storage memblokir delete
          }
        }
      }
    }
  }

  static String _extractExt(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'png';
    if (lower.endsWith('.webp')) return 'webp';
    if (lower.endsWith('.jpeg')) return 'jpeg';
    return 'jpg';
  }

  static String _mimeType(String ext) {
    if (ext == 'png') return 'image/png';
    if (ext == 'webp') return 'image/webp';
    return 'image/jpeg';
  }
}