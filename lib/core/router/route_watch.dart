import 'package:material_ui/material_ui.dart';

/// Tells a screen when it is the top route again (a route above it was
/// popped or removed). Used by home to show the first-run safety note.
final RouteObserver<ModalRoute<void>> routeWatch =
    RouteObserver<ModalRoute<void>>();
