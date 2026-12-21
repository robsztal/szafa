import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Kadr sylwetki jest pionowy; obrót telefonu rozjechałby nakładkę.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final documents = await getApplicationDocumentsDirectory();
  runApp(
    ProviderScope(
      overrides: [documentsDirectoryProvider.overrideWithValue(documents)],
      child: const SzafaApp(),
    ),
  );
}
