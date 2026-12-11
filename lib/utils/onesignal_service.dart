import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/core/api_config.dart';
import 'package:dbzile/utils/auth_user.dart';

class OneSignalService {
  static final OneSignalService _instance = OneSignalService._internal();

  factory OneSignalService() {
    return _instance;
  }

  OneSignalService._internal();

  Future<void> init() async {
    try {
      // Set debug log level
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      // Initialize OneSignal
      print("📱 [OneSignalService] Initializing OneSignal with App ID: ${ApiConfig.oneSignalAppId}");
      OneSignal.initialize(ApiConfig.oneSignalAppId);

      // Request notification permissions
      OneSignal.Notifications.requestPermission(true);

      // Set up the push subscription observer to detect token changes/generation
      OneSignal.User.pushSubscription.addObserver((state) async {
        final newId = state.current.id;
        final newPushToken = state.current.token;
        print("📱 [OneSignalService] Subscription ID: $newId | Push Token: $newPushToken");

        if (newId != null && newId.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          final String deviceType = Platform.isIOS ? 'ios' : 'android';
          
          await prefs.setString("device_token", newId);
          await prefs.setString("device_type", deviceType);

          // If the user is already logged in, register the device on the backend automatically
          final auth = AuthUser();
          if (auth.isLoggedIn) {
            await auth.registerDevice();
          }
        }
      });

      // Check if we already have a subscription ID on startup
      final String? currentId = OneSignal.User.pushSubscription.id;
      if (currentId != null && currentId.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final String deviceType = Platform.isIOS ? 'ios' : 'android';
        await prefs.setString("device_token", currentId);
        await prefs.setString("device_type", deviceType);
        
        final auth = AuthUser();
        if (auth.isLoggedIn) {
          await auth.registerDevice();
        }
      }
    } catch (e) {
      debugPrint("📱 [OneSignalService] Error during initialization: $e");
    }
  }
}
