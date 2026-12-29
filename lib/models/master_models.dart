class KategoriModel {
  const KategoriModel({
    required this.idKategori,
    required this.namaKategori,
    this.keterangan,
  });

  final int idKategori;
  final String namaKategori;
  final String? keterangan;

  factory KategoriModel.fromMap(Map<String, dynamic> map) {
    return KategoriModel(
      idKategori: map['id_kategori'] as int,
      namaKategori: map['nama_kategori'] as String,
      keterangan: map['keterangan'] as String?,
    );
  }
}

class GedungModel {
  const GedungModel({
    required this.idGedung,
    required this.kodeGedung,
    required this.namaGedung,
  });

  final int idGedung;
  final String kodeGedung;
  final String namaGedung;

  String get labelLengkap => '$kodeGedung — $namaGedung';

  factory GedungModel.fromMap(Map<String, dynamic> map) {
    return GedungModel(
      idGedung: map['id_gedung'] as int,
      kodeGedung: map['kode_gedung'] as String,
      namaGedung: map['nama_gedung'] as String,
    );
  }
}

class PetugasModel {
  const PetugasModel({
    required this.idPetugas,
    required this.namaPetugas,
    required this.bidang,
    required this.noHp,
  });

  final int idPetugas;
  final String namaPetugas;
  final String bidang;
  final String noHp;

  factory PetugasModel.fromMap(Map<String, dynamic> map) {
    return PetugasModel(
      idPetugas: map['id_petugas'] as int,
      namaPetugas: map['nama_petugas'] as String,
      bidang: map['bidang'] as String,
      noHp: map['no_hp'] as String,
    );
  }
}