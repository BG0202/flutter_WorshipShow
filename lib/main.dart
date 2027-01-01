import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import 'widgets/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Use Flutter's context menus instead of the native browser menu.
  if (kIsWeb) {
    await BrowserContextMenu.disableContextMenu();
  }
  final desktop = !kIsWeb &&
      const {TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux}
          .contains(defaultTargetPlatform);
  if (desktop) {
    await windowManager.ensureInitialized();
    await windowManager.waitUntilReadyToShow(
      const WindowOptions(size: Size(1200, 800)),
      () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }
  runApp(const WorshipShowApp());
}

class WorshipShowApp extends StatelessWidget {
  const WorshipShowApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'WorshipShow',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const MainScreen(),
  );
}
