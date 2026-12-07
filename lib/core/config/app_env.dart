import 'dart:io';
import 'package:flutter/foundation.dart';

/// Runtime environment configuration for LuckyDoki Mobile.
class AppEnv {
  AppEnv._();

  static const String _definedApiUrl = String.fromEnvironment('API_URL');

  /// Base backend origin URL.
  /// Android emulator uses 10.0.2.2 to reach host localhost:8080.
  static String get baseUrl {
    if (_definedApiUrl.isNotEmpty) {
      return _definedApiUrl;
    }
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  /// Resolves a MinIO image filename or full URL into a fetchable image URL.
  /// Encodes filenames safely for Korean characters (e.g. "티모.jpg").
  static String? imageUrl(String? fileName) {
    if (fileName == null) return null;
    final trimmed = fileName.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return '$baseUrl/api/image/view2/${Uri.encodeComponent(trimmed)}';
  }
}
