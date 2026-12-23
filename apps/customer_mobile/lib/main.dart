import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'package:bigshor_core/config.dart';
import 'package:bigshor_core/prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A widget that fails to draw shows a short note in its place instead of a grey or red box.
  if (kReleaseMode) ErrorWidget.builder = (_) => const _BrokenPart();
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error\n$stack');
    return true; // keep the app running
  };
  if (!AppConfig.isConfigured) {
    // A build made without a backend still opens, and says what is missing instead of crashing.
    runApp(const NotConfiguredApp());
    return;
  }
  await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseAnonKey);
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    debugPrint('Preferences unavailable: $e'); // the app works without them, it just forgets
  }
  runApp(ProviderScope(overrides: [prefsProvider.overrideWithValue(prefs)], child: const BigshorApp()));
}

class _BrokenPart extends StatelessWidget {
  const _BrokenPart();

  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('This part couldn\'t be shown. Go back and try again.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF5C5C70), fontSize: 15)),
          ),
        ),
      );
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
