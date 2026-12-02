import 'package:material_ui/material_ui.dart';

import '../../features/parent/ui/parent_gate_sheet.dart';
import '../../features/safety/ui/safety_note_sheet.dart';

/// The modal sheets that features open for each other. Features reach one
/// another's sheets only through here, never by importing another
/// feature's ui.
Future<void> openSafetyNote(BuildContext context, {required bool locked}) =>
    showSafetyNoteSheet(context, locked: locked);

/// Opens the grown-ups gate. Completes with true when the sum was solved.
Future<bool> openParentGate(BuildContext context) =>
    showParentGateSheet(context);
