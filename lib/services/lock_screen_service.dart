import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages lock screen overlay using Android's accessibility service
/// and device admin features to intercept screen unlock
class LockScreenService {
  static final LockScreenService instance = LockScreenService._();
  LockScreenService._();

  static const MethodChannel _channel =
      MethodChannel('com.eartrainer.app/lock_screen');

  bool _isEnabled = false;
  bool get isEnabled => _isEnabled;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool('lock_screen_enabled') ?? false;
    debugPrint('[LockScreen] Service initialized. Enabled: $_isEnabled');
  }

  /// Check if accessibility service is granted
  Future<bool> isAccessibilityGranted() async {
    try {
      final result = await _channel.invokeMethod<bool>('isAccessibilityGranted');
      return result ?? false;
    } catch (e) {
      debugPrint('[LockScreen] isAccessibilityGranted error: $e');
      return false;
    }
  }

  /// Request accessibility service permission
  Future<void> requestAccessibility() async {
    try {
      await _channel.invokeMethod('requestAccessibility');
    } catch (e) {
      debugPrint('[LockScreen] requestAccessibility error: $e');
    }
  }

  /// Enable the lock screen challenge feature
  Future<bool> enable() async {
    final granted = await isAccessibilityGranted();
    if (!granted) {
      await requestAccessibility();
      return false;
    }

    try {
      await _channel.invokeMethod('enableLockScreen');
      _isEnabled = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('lock_screen_enabled', true);
      return true;
    } catch (e) {
      debugPrint('[LockScreen] enable error: $e');
      return false;
    }
  }

  /// Disable the lock screen challenge feature
  Future<void> disable() async {
    try {
      await _channel.invokeMethod('disableLockScreen');
      _isEnabled = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('lock_screen_enabled', false);
    } catch (e) {
      debugPrint('[LockScreen] disable error: $e');
    }
  }

  /// Called by native code when lock screen is triggered
  /// Returns true = unlock allowed, false = show challenge
  Future<bool> shouldShowChallenge() async {
    return _isEnabled;
  }

  /// Tell native code to proceed with unlock
  Future<void> grantUnlock() async {
    try {
      await _channel.invokeMethod('grantUnlock');
    } catch (e) {
      debugPrint('[LockScreen] grantUnlock error: $e');
    }
  }

  /// Tell native code to block unlock (wrong answer)
  Future<void> denyUnlock() async {
    try {
      await _channel.invokeMethod('denyUnlock');
    } catch (e) {
      debugPrint('[LockScreen] denyUnlock error: $e');
    }
  }
}
