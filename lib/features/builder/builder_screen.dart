import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/empty_screen.dart';

class BuilderScreen extends StatelessWidget {
  const BuilderScreen({super.key});

  @override
  Widget build(BuildContext context) => const EmptyScreen(
    title: 'Kreator',
    label: '0 rzeczy',
    message: 'Tu złożysz look z ubrań ze swojej szafy.',
  );
}
