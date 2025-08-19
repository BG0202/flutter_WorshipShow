import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'widgets/main_screen.dart';
import 'package:flutter/gestures.dart'; // для PointerDeviceKind


void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  WindowOptions windowOptions = const WindowOptions(
    size: Size(1200, 800),
  );


  await windowManager.ensureInitialized();
  await windowManager.waitUntilReadyToShow(windowOptions, () async {});


  runApp(
    GlobalMouseListener( // <-- вот_сюда_засовываем
      child: const WorshipShowApp(),
    ),
  );
}

class GlobalMouseListener extends StatelessWidget {
  final Widget child;


  const GlobalMouseListener({required this.child, super.key});


  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent, // чтобы_ловить_события_даже_если_другие_виджеты_реагируют
      onPointerDown: (PointerDownEvent event) {
        if (event.kind == PointerDeviceKind.mouse &&
            event.buttons == kSecondaryMouseButton) {
          // Вот_тут_твоя_глобальная_логика_по_правому_клику!
          // Например_можешь_показывать_глобальное_меню,
          // или_прокидывать_событие_дальше_куда_надо,
          // или_кидать_в_Provider/Bloc/Callback_что_был_клик
          print('Глобальный правый клик пойман на позиции ${event.position}');

          // Можешь_через_Overlay_показать_меню_если_хочешь
          // или_через_callback_или_глобальный_стейт
        }
      },
      child: child,
    );
  }
}


class WorshipShowApp extends StatelessWidget {
  const WorshipShowApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorshipShow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const MainScreen(),
    );
  }
}
