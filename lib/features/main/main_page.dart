import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/router/app_routes.dart';
import 'package:overload_pro_app/core/widgets/custom_bottom_nav_bar.dart';
import 'package:overload_pro_app/features/history/history_page.dart';
import 'package:overload_pro_app/features/profile/presentation/screens/profile_page.dart';
import 'package:overload_pro_app/features/workout/presentation/pages/home_page.dart';

/// Shell with the three main tabs.
///
/// Tabs live in an [IndexedStack], so switching is instant and each tab keeps
/// its state (scroll position, filters) instead of being rebuilt.
class MainPage extends StatefulWidget {
  const MainPage({this.initialIndex = 0, super.key});

  final int initialIndex;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int _currentIndex = widget.initialIndex;

  static const _tabs = <Widget>[HomePage(), HistoryPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
      floatingActionButton: _currentIndex == 2
          ? null
          : FloatingActionButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.addWorkout),
              child: const Icon(AppIcons.add),
            ),
    );
  }
}
