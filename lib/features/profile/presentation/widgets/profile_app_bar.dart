import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';

/// Collapsing header with the user's photo and name.
class ProfileAppBar extends StatelessWidget {
  const ProfileAppBar({this.name, this.photo, super.key});

  final String? name;
  final File? photo;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final photo = this.photo;
    final hasPhoto = photo != null && photo.existsSync();
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          name ?? '',
          style: context.titleMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [primary, primary.withValues(alpha: 0.7)],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white24,
                  foregroundImage: hasPhoto ? FileImage(photo) : null,
                  child: const Icon(
                    AppIcons.profile,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
