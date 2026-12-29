class LaporanModel {
  const LaporanModel({
    required this.idLaporan,
    required this.idUsers,
    required this.idKategori,
    required this.idGedung,
    this.idPetugas,
    required this.judul,
    required this.lokasiDetail,
    required this.deskripsi,
    required this.fotoPath,
    required this.status,
    this.catatanPenyelesaian,
    required this.tanggalLapor,
    required this.diperbaruiPada,
    required this.namaKategori,
    required this.kodeGedung,
    required this.namaGedung,
    this.namaPetugas,
    this.bidangPetugas,
    this.noHpPetugas,
    this.namaPelapor,
    this.nimPelapor,
  });

  final int idLaporan;
  final int idUsers;
  final int idKategori;
  final int idGedung;
  final int? idPetugas;
  final String judul;
  final String lokasiDetail;
  final String deskripsi;
  final String fotoPath;
  final String status;
  final String? catatanPenyelesaian;
  final DateTime tanggalLapor;
  final DateTime diperbaruiPada;

  final String namaKategori;
  final String kodeGedung;
  final String namaGedung;
  final String? namaPetugas;
  final String? bidangPetugas;
  final String? noHpPetugas;
  final String? namaPelapor;
  final String? nimPelapor;

  factory LaporanModel.fromMap(Map<String, dynamic> map) {
    final kategori = map['kategori'] as Map<String, dynamic>?;
    final gedung = map['gedung'] as Map<String, dynamic>?;
    final petugas = map['petugas'] as Map<String, dynamic>?;
    final users = map['users'] as Map<String, dynamic>?;

    return LaporanModel(
      idLaporan: map['id_laporan'] as int,
      idUsers: map['id_users'] as int,
      idKategori: map['id_kategori'] as int,
      idGedung: map['id_gedung'] as int,
      idPetugas: map['id_petugas'] as int?,
      judul: map['judul'] as String,
      lokasiDetail: map['lokasi_detail'] as String,
      deskripsi: map['deskripsi'] as String,
      fotoPath: map['foto_path'] as String,
      status: map['status'] as String,
      catatanPenyelesaian: map['catatan_penyelesaian'] as String?,
      tanggalLapor: DateTime.parse(map['tanggal_lapor'] as String),
      diperbaruiPada: DateTime.parse(map['diperbarui_pada'] as String),
      namaKategori: (kategori?['nama_kategori'] as String?) ?? '-',
      kodeGedung: (gedung?['kode_gedung'] as String?) ?? '-',
      namaGedung: (gedung?['nama_gedung'] as String?) ?? '-',
      namaPetugas: petugas?['nama_petugas'] as String?,
      bidangPetugas: petugas?['bidang'] as String?,
      noHpPetugas: petugas?['no_hp'] as String?,
      namaPelapor: users?['nama_lengkap'] as String?,
      nimPelapor: users?['nim'] as String?,
    );
  }
}