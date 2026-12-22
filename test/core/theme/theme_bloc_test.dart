import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/theme/theme_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ThemeLoaded> _load(Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final bloc = ThemeBloc(await SharedPreferences.getInstance())
    ..add(LoadTheme());
  final state = await bloc.stream.first;
  await bloc.close();
  return state as ThemeLoaded;
}

void main() {
  test('starts in dark mode when nothing is saved', () async {
    expect((await _load({})).isDarkMode, isTrue);
  });

  test('keeps a saved light mode choice', () async {
    expect((await _load({'is_dark_mode': false})).isDarkMode, isFalse);
  });
}
