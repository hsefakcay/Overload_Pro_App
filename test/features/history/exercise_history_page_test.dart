import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';
import 'package:overload_pro_app/features/history/exercise_history_page.dart';
import 'package:overload_pro_app/features/workout/data/repositories/drift_workout_repository.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

import '../../helpers/database.dart';

const _bench = ExerciseModel(id: 'bench_press', nameEn: 'Bench Press');

void main() {
  setUpAll(initializeDateFormatting);

  late AppDatabase db;
  late DriftWorkoutRepository repository;

  setUp(() async {
    db = await seededDatabase();
    repository = DriftWorkoutRepository(db);
    for (final (id, weight) in [('a', 80.0), ('b', 85.0)]) {
      await repository.addSet(
        SetModel(
          id: id,
          exercise: _bench,
          weightKg: weight,
          reps: 5,
          setType: SetType.failure,
          completedAt: DateTime(2026, 12, 22, 18, weight.toInt()),
        ),
      );
    }
  });

  tearDown(() => db.close());

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) =>
            WorkoutBloc(repository)..add(const WorkoutSubscriptionRequested()),
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ExerciseHistoryPage(exercise: _bench),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<List<String>> storedIds(WidgetTester tester) async =>
      (await tester.runAsync(() => repository.watchSets().first))!
          .map((s) => s.id)
          .toList();

  testWidgets('swiping deletes a set and undo brings it back', (tester) async {
    await pumpPage(tester);
    expect(find.text('80 kg × 5'), findsOneWidget);

    await tester.drag(find.text('80 kg × 5'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(await storedIds(tester), ['b']);
    expect(find.text('80 kg × 5'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(await storedIds(tester), ['b', 'a']);
    expect(find.text('80 kg × 5'), findsOneWidget);
  });
}
