import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/master_models.dart';

class MasterService {
  static final _db = Supabase.instance.client;

  // --- PETUGAS ---
  static Future<List<PetugasModel>> getPetugasList() async {
    final res = await _db.from('petugas').select().order('nama_petugas');
    return (res as List)
        .map((e) => PetugasModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> tambahPetugas({
    required String namaPetugas,
    required String bidang,
    required String noHp,
  }) async {
    await _db.from('petugas').insert({
      'nama_petugas': namaPetugas.trim(),
      'bidang': bidang.trim(),
      'no_hp': noHp.trim(),
    });
  }

  static Future<void> updatePetugas({
    required int idPetugas,
    required String namaPetugas,
    required String bidang,
    required String noHp,
  }) async {
    await _db.from('petugas').update({
      'nama_petugas': namaPetugas.trim(),
      'bidang': bidang.trim(),
      'no_hp': noHp.trim(),
    }).eq('id_petugas', idPetugas);
  }

  static Future<void> hapusPetugas(int idPetugas) async {
    await _db.from('petugas').delete().eq('id_petugas', idPetugas);
  }

  // --- GEDUNG ---
  static Future<void> tambahGedung({
    required String kodeGedung,
    required String namaGedung,
  }) async {
    await _db.from('gedung').insert({
      'kode_gedung': kodeGedung.trim().toUpperCase(),
      'nama_gedung': namaGedung.trim(),
    });
  }

  static Future<void> updateGedung({
    required int idGedung,
    required String kodeGedung,
    required String namaGedung,
  }) async {
    await _db.from('gedung').update({
      'kode_gedung': kodeGedung.trim().toUpperCase(),
      'nama_gedung': namaGedung.trim(),
    }).eq('id_gedung', idGedung);
  }

  static Future<void> hapusGedung(int idGedung) async {
    await _db.from('gedung').delete().eq('id_gedung', idGedung);
  }

  // --- KATEGORI ---
  static Future<void> tambahKategori({
    required String namaKategori,
    String? keterangan,
  }) async {
    final ket = keterangan?.trim();
    await _db.from('kategori').insert({
      'nama_kategori': namaKategori.trim(),
      'keterangan': (ket == null || ket.isEmpty) ? null : ket,
    });
  }

  static Future<void> updateKategori({
    required int idKategori,
    required String namaKategori,
    String? keterangan,
  }) async {
    final ket = keterangan?.trim();
    await _db.from('kategori').update({
      'nama_kategori': namaKategori.trim(),
      'keterangan': (ket == null || ket.isEmpty) ? null : ket,
    }).eq('id_kategori', idKategori);
  }

  static Future<void> hapusKategori(int idKategori) async {
    await _db.from('kategori').delete().eq('id_kategori', idKategori);
  }
}