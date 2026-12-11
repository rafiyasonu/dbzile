import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class PusherService {
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  bool _isInitialized = false;

  // Map of channelName -> Set of event listeners
  final Map<String, Set<Function(dynamic payload)>> _listeners = {};

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await _pusher.init(
        apiKey: "6a16bd98a0ba873f6941",
        cluster: "ap2",
        onConnectionStateChange: (currentState, previousState) {
          debugPrint("Pusher Connection State changed: from $previousState to $currentState");
        },
        onError: (message, code, error) {
          debugPrint("Pusher error: $message (code: $code), error: $error");
        },
        onEvent: _onEventReceived,
      );
      await _pusher.connect();
      _isInitialized = true;
      debugPrint("Pusher Initialized and Connected successfully");
    } catch (e) {
      debugPrint("Error initializing Pusher: $e");
    }
  }

  void _onEventReceived(PusherEvent event) {
    debugPrint("Pusher event received: Channel: ${event.channelName}, Event: ${event.eventName}");
    final channelName = event.channelName;
    
    if (_listeners.containsKey(channelName)) {
      dynamic payload;
      try {
        if (event.data is String) {
          payload = jsonDecode(event.data as String);
        } else {
          payload = event.data;
        }
      } catch (e) {
        payload = event.data;
      }
      
      for (var listener in _listeners[channelName]!) {
        listener(payload);
      }
    }
  }

  Future<void> subscribeToChannel(String channelName, Function(dynamic payload) onEvent) async {
    await init();
    
    final bool isNewChannel = !_listeners.containsKey(channelName);
    if (isNewChannel) {
      _listeners[channelName] = {};
    }
    _listeners[channelName]!.add(onEvent);

    if (isNewChannel) {
      try {
        await _pusher.subscribe(channelName: channelName);
        debugPrint("Subscribed to channel: $channelName");
      } catch (e) {
        debugPrint("Error subscribing to channel $channelName: $e");
      }
    } else {
      debugPrint("Already subscribed to channel $channelName on native side. Added listener only.");
    }
  }

  Future<void> unsubscribeFromChannel(String channelName, Function(dynamic payload) onEvent) async {
    if (_listeners.containsKey(channelName)) {
      _listeners[channelName]!.remove(onEvent);
      if (_listeners[channelName]!.isEmpty) {
        _listeners.remove(channelName);
        try {
          await _pusher.unsubscribe(channelName: channelName);
          debugPrint("Unsubscribed from channel: $channelName");
        } catch (e) {
          debugPrint("Error unsubscribing from channel $channelName: $e");
        }
      }
    }
  }
}
