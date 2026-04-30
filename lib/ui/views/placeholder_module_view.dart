import 'package:flutter/material.dart';

import '../widgets/app_sidebar_shell.dart';

class PlaceholderModuleView extends StatelessWidget {
  const PlaceholderModuleView({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return AppSidebarShell(
      title: title,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(description, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
