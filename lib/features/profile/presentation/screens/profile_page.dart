import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_bloc.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_event.dart';
import 'package:overload_pro_app/features/profile/presentation/widgets/profile_view.dart';
import 'package:overload_pro_app/product/di/locator.dart';

/// Profile tab: provides [ProfileBloc] to [ProfileView].
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        ProfileBloc(locator(), locator())
          ..add(const ProfileSubscriptionRequested()),
    child: const ProfileView(),
  );
}
