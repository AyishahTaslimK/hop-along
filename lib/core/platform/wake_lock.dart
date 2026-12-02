import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

abstract class WakeLock {
  Future<void> enable();
  Future<void> disable();
}

class WakelockPlusLock implements WakeLock {
  @override
  Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } on Object catch (e) {
      debugPrint('wake lock failed: $e');
    }
  }

  @override
  Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } on Object catch (e) {
      debugPrint('wake lock release failed: $e');
    }
  }
}
