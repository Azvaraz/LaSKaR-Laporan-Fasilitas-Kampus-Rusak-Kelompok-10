class UserModel {
  const UserModel({
    required this.idUsers,
    required this.namaLengkap,
    this.nim,
    required this.username,
    required this.role,
  });

  final int idUsers;
  final String namaLengkap;
  final String? nim;
  final String username;
  final String role; // 'mahasiswa' atau 'admin'

  bool get isAdmin => role == 'admin';

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      idUsers: map['id_users'] as int,
      namaLengkap: map['nama_lengkap'] as String,
      nim: map['nim'] as String?,
      username: map['username'] as String,
      role: map['role'] as String,
    );
  }
}