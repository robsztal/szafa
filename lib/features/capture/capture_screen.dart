import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/empty_screen.dart';

class CaptureScreen extends StatelessWidget {
  const CaptureScreen({super.key});

  @override
  Widget build(BuildContext context) => const EmptyScreen(
    title: 'Dodaj ubranie',
    label: 'Aparat',
    message: 'Dodawanie ubrań pojawi się w kolejnym etapie.',
    leading: CloseButton(),
  );
}
