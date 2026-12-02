import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/providers.dart';
import 'core/storage/json_file_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationSupportDirectory();
  runApp(
    ProviderScope(
      overrides: [
        docStoreProvider.overrideWithValue(
          JsonFileStore(File('${dir.path}/hop_along.json')),
        ),
      ],
      child: const HopApp(),
    ),
  );
}
