import 'package:material_ui/material_ui.dart';

import '../../features/safety/ui/safety_note_sheet.dart';

/// The modal sheets that features open for each other. Features reach one
/// another's sheets only through here, never by importing another
/// feature's ui.
Future<void> openSafetyNote(BuildContext context, {required bool locked}) =>
    showSafetyNoteSheet(context, locked: locked);
