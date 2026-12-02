import 'package:flutter_volume_controller/flutter_volume_controller.dart';

abstract class VolumeProbe {
  /// Media volume from 0.0 to 1.0, or null when unknown.
  Future<double?> volume();
}

class SystemVolumeProbe implements VolumeProbe {
  @override
  Future<double?> volume() async {
    try {
      return await FlutterVolumeController.getVolume();
    } on Object {
      return null;
    }
  }
}
