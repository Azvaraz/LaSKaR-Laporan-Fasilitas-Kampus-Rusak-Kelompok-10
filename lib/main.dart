import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'models/user_model.dart';
import 'screens/admin_home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/mahasiswa_home_screen.dart';
import 'services/auth_service.dart';
import 'theme/laskar_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  final savedUser = await AuthService.getSession();
  runApp(LaskarApp(initialUser: savedUser));
}

class LaskarApp extends StatelessWidget {
  const LaskarApp({super.key, this.initialUser});

  final UserModel? initialUser;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaSKaR',
      debugShowCheckedModeBanner: false,
      theme: buildLaskarTheme(),
      home: initialUser == null
          ? const LoginScreen()
          : initialUser!.isAdmin
              ? AdminHomeScreen(user: initialUser!)
              : MahasiswaHomeScreen(user: initialUser!),
    );
  }
}