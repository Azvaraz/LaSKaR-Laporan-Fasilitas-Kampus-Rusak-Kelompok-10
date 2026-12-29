import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';

class AuthService {
  static final _db = Supabase.instance.client;

  static const _kId = 'session_id_users';
  static const _kNama = 'session_nama';
  static const _kNim = 'session_nim';
  static const _kUsername = 'session_username';
  static const _kRole = 'session_role';

  static Future<UserModel> login(String username, String password) async {
    final res = await _db
        .from('users')
        .select('id_users, nama_lengkap, nim, username, role')
        .eq('username', username.trim())
        .eq('password', password.trim())
        .maybeSingle();

    if (res == null) {
      throw Exception('Username atau password salah.');
    }

    final user = UserModel.fromMap(res);
    await _saveSession(user);
    return user;
  }

  static Future<void> register({
    required String namaLengkap,
    required String nim,
    required String username,
    required String password,
  }) async {
    final cleanNim = nim.trim().toUpperCase();
    final cleanUsername = username.trim();

    final existing = await _db
        .from('users')
        .select('id_users, nim, username')
        .or('nim.eq.$cleanNim,username.eq.$cleanUsername');

    if ((existing as List).isNotEmpty) {
      throw Exception('NIM atau username sudah terdaftar.');
    }

    await _db.from('users').insert({
      'nama_lengkap': namaLengkap.trim(),
      'nim': cleanNim,
      'username': cleanUsername,
      'password': password.trim(),
      'role': 'mahasiswa',
    });
  }

  static Future<void> _saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kId, user.idUsers);
    await prefs.setString(_kNama, user.namaLengkap);
    if (user.nim != null) {
      await prefs.setString(_kNim, user.nim!);
    } else {
      await prefs.remove(_kNim);
    }
    await prefs.setString(_kUsername, user.username);
    await prefs.setString(_kRole, user.role);
  }

  static Future<UserModel?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_kId);
    final nama = prefs.getString(_kNama);
    final username = prefs.getString(_kUsername);
    final role = prefs.getString(_kRole);

    if (id == null || nama == null || username == null || role == null) {
      return null;
    }

    return UserModel(
      idUsers: id,
      namaLengkap: nama,
      nim: prefs.getString(_kNim),
      username: username,
      role: role,
    );
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kId);
    await prefs.remove(_kNama);
    await prefs.remove(_kNim);
    await prefs.remove(_kUsername);
    await prefs.remove(_kRole);
  }
}