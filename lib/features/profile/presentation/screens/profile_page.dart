import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/mixins/localization_mixin.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_bloc.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_event.dart';
import 'package:overload_pro_app/features/profile/presentation/widgets/profile_view.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/product/di/locator.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with LocalizationMixin {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ProfileBloc(locator())..add(LoadProfile()),
        ),
        BlocProvider(
          create: (context) => WorkoutBloc(locator())..add(LoadWorkouts()),
        ),
      ],
      child: const ProfileView(),
    );
  }
}
