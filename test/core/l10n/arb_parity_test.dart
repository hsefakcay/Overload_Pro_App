import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String locale) =>
    jsonDecode(File('lib/core/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

Set<String> _placeholders(String message) =>
    RegExp(r'\{(\w+)[,}]').allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  final en = _readArb('en');
  final tr = _readArb('tr');

  test('every message exists in both English and Turkish', () {
    expect(_messageKeys(tr), _messageKeys(en));
  });

  test('translations use the same placeholders', () {
    for (final key in _messageKeys(en)) {
      expect(
        _placeholders(tr[key] as String),
        _placeholders(en[key] as String),
        reason: key,
      );
    }
  });

  test('files declare their locale', () {
    expect(en['@@locale'], 'en');
    expect(tr['@@locale'], 'tr');
  });
}
