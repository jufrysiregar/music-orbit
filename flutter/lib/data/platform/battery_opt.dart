import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _power = MethodChannel('musicorbit/power');
const _promptKey = 'battery_exempt_prompted';

/// One-time prompt asking the system to exempt the app from battery
/// optimization. On aggressive OEM ROMs (Xiaomi/MIUI, Oppo, Vivo...) the
/// system freezes background apps when the screen turns off — this is the
/// usual reason "music dies on lock screen" even though the media foreground
/// service itself is correct.
///
/// Never nags twice: once prompted (or once already exempt) the flag sticks.
Future<void> promptBatteryExemptionOnce() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_promptKey) ?? false) return;
    final exempt =
        await _power.invokeMethod<bool>('isIgnoringBatteryOptimizations') ?? true;
    if (exempt) return;
    await prefs.setBool(_promptKey, true);
    await _power.invokeMethod<bool>('requestIgnoreBatteryOptimizations');
  } catch (e) {
    debugPrint('[battery_opt] exemption prompt skipped: $e');
  }
}

/// Fire-and-forget wrapper used by the bootstrap.
void maybePromptBatteryExemption() => unawaited(promptBatteryExemptionOnce());
