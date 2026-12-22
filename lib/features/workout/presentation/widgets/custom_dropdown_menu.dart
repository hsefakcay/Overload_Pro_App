import 'package:material_ui/material_ui.dart';

class CustomDropdownMenu<T> extends StatelessWidget {
  const CustomDropdownMenu({
    required this.child,
    required this.value,
    super.key,
  });
  final Widget child;
  final T value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: child,
    );
  }
}
