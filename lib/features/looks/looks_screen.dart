import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/empty_screen.dart';

class LooksScreen extends StatelessWidget {
  const LooksScreen({super.key});

  @override
  Widget build(BuildContext context) => const EmptyScreen(
    title: 'Looki',
    label: '0 looków',
    message: 'Nie masz jeszcze zapisanych looków.',
  );
}
