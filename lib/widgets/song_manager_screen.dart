import 'package:flutter/material.dart';
import 'main_screen.dart';

/// Legacy entry point delegates to the single library implementation.
class SongManagerScreen extends StatelessWidget {
  const SongManagerScreen({super.key});
  @override
  Widget build(BuildContext context) => const MainScreen();
}
