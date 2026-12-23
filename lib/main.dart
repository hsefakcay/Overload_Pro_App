import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_constants.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';
import 'package:overload_pro_app/core/router/app_routes.dart';
import 'package:overload_pro_app/core/theme/app_theme.dart';
import 'package:overload_pro_app/core/theme/theme_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/product/di/locator.dart';
import 'package:overload_pro_app/product/init/app_init.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  await AppInit.init();
  await setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WorkoutBloc>(
          create: (context) =>
              WorkoutBloc(locator())..add(const WorkoutSubscriptionRequested()),
        ),
        BlocProvider<ThemeBloc>(
          create: (context) =>
              ThemeBloc(locator<SharedPreferences>())..add(LoadTheme()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: state is ThemeLoaded && !state.isDarkMode
                ? ThemeMode.light
                : ThemeMode.dark,
            initialRoute: AppRoutes.main,
            routes: AppRoutes.routes,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
