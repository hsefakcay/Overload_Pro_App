import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/features/main/main_page.dart';
import 'package:overload_pro_app/features/profile/presentation/screens/workout_statistics_screen.dart';
import 'package:overload_pro_app/features/workout/presentation/pages/select_exercise_page.dart';

class AppRoutes {
  static const String main = '/';
  static const String history = '/history';
  static const String profile = '/profile';
  static const String logSet = '/log-set';
  static const String workoutStatistics = '/workout-statistics';

  static Map<String, WidgetBuilder> get routes => {
        main: (context) => const MainPage(),
        history: (context) => const MainPage(initialIndex: 1),
        profile: (context) => const MainPage(initialIndex: 2),
        logSet: (context) => const SelectExercisePage(),
        workoutStatistics: (context) => const WorkoutStatisticsScreen(),
      };
}
