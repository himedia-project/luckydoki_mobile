import 'package:intl/intl.dart';

final _currencyFormat = NumberFormat('#,###', 'ko_KR');

String formatPrice(int price) => '${_currencyFormat.format(price)}원';

String formatDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return '';
  final normalized = raw.trim();
  if (normalized.length >= 10) {
    return normalized.substring(0, 10).replaceAll('-', '.');
  }
  return normalized;
}

int parseInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

double parseDouble(dynamic value, [double fallback = 0.0]) {
  if (value == null) return fallback;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

/// Handles both JSON arrays and space-separated strings (e.g. community productDTOs).
List<String> parseStringList(dynamic value) {
  if (value == null) return const [];
  if (value is List) {
    return value
        .map((e) => e?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
  }
  if (value is String) {
    return value
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
  }
  return const [];
}
