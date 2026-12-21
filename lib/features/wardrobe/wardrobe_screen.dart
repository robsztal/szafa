import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/empty_screen.dart';

class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context) => const EmptyScreen(
    title: 'Szafa',
    label: '0 rzeczy',
    message: 'Szafa jest pusta.',
  );
}
