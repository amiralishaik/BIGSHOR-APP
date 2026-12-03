import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!AppConfig.isConfigured) {
    // A build made without a backend still opens, and says what is missing instead of crashing.
    runApp(const NotConfiguredApp());
    return;
  }
  await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseAnonKey);
  runApp(const ProviderScope(child: BigshorApp()));
}

class NotConfiguredApp extends StatelessWidget {
  const NotConfiguredApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BIGSHOR', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF3B2FD9))),
                SizedBox(height: 16),
                Text('This build is not connected to a server yet.', style: TextStyle(fontSize: 18)),
                SizedBox(height: 8),
                Text('Set SUPABASE_URL and SUPABASE_ANON_KEY for the build, then install the new version.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
