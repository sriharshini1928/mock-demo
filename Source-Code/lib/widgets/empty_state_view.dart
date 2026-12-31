import 'package:material_ui/material_ui.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(title));
  }
}
