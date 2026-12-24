import 'package:material_ui/material_ui.dart';

import '../../core/widgets/layout.dart';
import '../auth/presentation/bloc/session_context.dart';

/// The first screen after signing in. Replace it with what your app is about.
/// Everybody may open it, so guard what not everybody may see.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watchSession();
    return Scaffold(
      appBar: AppBar(title: Text(session.organization.name)),
      body: PageWidth(
        gutter: 16,
        builder: (padding) => ListView(
          padding: padding,
          children: [
            Text(
              'Welcome, ${session.user.name}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Your role: ${session.user.roles.join(', ')}'),
          ],
        ),
      ),
    );
  }
}
