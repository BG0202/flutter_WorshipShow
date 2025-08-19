import 'package:flutter/material.dart';


class ResolutionManager {
  static final ResolutionManager _instance = ResolutionManager._internal();
  factory ResolutionManager() => _instance;
  ResolutionManager._internal();


  // Дефолтное разрешение (1920x1080)
  Size _currentResolution = const Size(1920, 1080);
  String _currentLabel = '1920×1080';


  // Доступные разрешения
  final Map<String, Size> _resolutions = {
    '1024×768': const Size(1024, 768),
    '600×400': const Size(600, 400),
    '1920×1080': const Size(1920, 1080),
  };


  // Уведомляем UI об изменениях
  final ValueNotifier<Size> resolutionNotifier = ValueNotifier(const Size(1920, 1080));


  // Геттеры
  Size get currentResolution => _currentResolution;
  String get currentLabel => _currentLabel;
  double get aspectRatio => _currentResolution.width / _currentResolution.height;
  List<String> get availableResolutions => _resolutions.keys.toList();


  // Установка нового разрешения
  void setResolution(String label) {
    final newSize = _resolutions[label]!;
    _currentResolution = newSize;
    _currentLabel = label;
    resolutionNotifier.value = newSize;
  }
}
