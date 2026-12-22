import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_image.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows placeholder icon when there is no image path', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const ExerciseImage(imagePath: null)));

    expect(find.byIcon(AppIcons.exercise), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('falls back to placeholder when the asset is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const ExerciseImage(imagePath: 'assets/exercises/missing.webp')),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(AppIcons.exercise), findsOneWidget);
  });
}
