import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_config.dart';
import '../core/session/session.dart';

class AuthUser {
  final String baseURL = ApiConfig.baseUrl;
  static String? _sessionCookie;

  bool get isLoggedIn {
    return userSession.authToken != null && userSession.authToken!.isNotEmpty;
  }

  Future<Map<String, dynamic>?> getMemberData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberData = prefs.getString("member_data");
      return memberData != null ? jsonDecode(memberData) : null;
    } catch (e) {
      return null;
    }
  }

  Future<void> registerDevice() async {
    try {
      final memberData = await getMemberData();
      if (memberData == null) {
        print(
          "📱 [registerDevice] memberData is null, skipping device registration",
        );
        return;
      }

      final memberId = (memberData['member_id'] ?? memberData['id'] ?? '1')
          .toString();
      final prefs = await SharedPreferences.getInstance();

      String? deviceToken = prefs.getString("device_token");
      String deviceType =
          prefs.getString("device_type") ??
          (Platform.isIOS ? 'ios' : 'android');

      if (deviceToken == null || deviceToken.isEmpty) {
        final deviceTokenData = memberData['device_token'];
        if (deviceTokenData is Map) {
          final tokensList = deviceTokenData[deviceType];
          if (tokensList is List && tokensList.isNotEmpty) {
            deviceToken = tokensList.first.toString();
            await prefs.setString("device_token", deviceToken);
            await prefs.setString("device_type", deviceType);
          }
        } else if (deviceTokenData is String) {
          deviceToken = deviceTokenData;
          await prefs.setString("device_token", deviceToken);
          await prefs.setString("device_type", deviceType);
        }
      }

      if (deviceToken != null && deviceToken.isNotEmpty) {
        final payload = {
          'device_type': deviceType,
          'device_token': deviceToken,
          'user_id': memberId,
        };
        print("📱 [registerDevice] Payload: $payload");
        final response = await callApi(
          method: 'POST',
          api: 'add_device',
          extraQuery: {'member_id': memberId},
          data: payload,
          requireAuth: true,
        );
        print("📱 [registerDevice] Response: $response");
      } else {
        print("📱 [registerDevice] No device token found to register");
      }
    } catch (e) {
      print("📱 [registerDevice] Error: $e");
    }
  }

  Future<dynamic> callApi({
    required String method,
    required String api,
    Map<String, dynamic> data = const {},
    Map<String, dynamic> extraQuery = const {},
    bool requireAuth = true,
  }) async {
    print("📡 API: $api | method: $method | auth: $requireAuth");

    api = api.startsWith("/") ? api.substring(1) : api;

    final prefs = await SharedPreferences.getInstance();
    final currentLang = prefs.getString("app_language") ?? "en";

    Map<String, String> headers = {"Accept": "application/json"};
    if (_sessionCookie != null) {
      headers["Cookie"] = _sessionCookie!;
    }

    Map<String, dynamic> queryParams = {"originatesoft_lang": currentLang};
    extraQuery.forEach((key, value) {
      if (value is List) {
        queryParams[key] = value.map((e) => e.toString()).toList();
      } else {
        queryParams[key] = value.toString();
      }
    });

    // Attach JWT token if available
    if (requireAuth) {
      final token = userSession.authToken;
      if (token != null && token.isNotEmpty) {
        headers["Authorization"] = "Bearer $token";
        print("🔐 Auth token attached");
      } else {
        print("⚠️ No auth token — using session cookie only");
      }
    }

    Uri url;
    if (method == "GET") {
      url = Uri.parse(
        baseURL + api,
      ).replace(queryParameters: {...queryParams, ...data});
    } else {
      url = Uri.parse(baseURL + api).replace(queryParameters: queryParams);
    }

    print("📤 URL: $url");

    try {
      http.Response response;

      switch (method) {
        case "GET":
          response = await http.get(url, headers: headers);
          break;

        case "POST":
          response = await http.post(
            url,
            headers: {
              ...headers,
              "Content-Type": "application/x-www-form-urlencoded",
            },
            body: data.map((key, value) => MapEntry(key, value.toString())),
          );
          break;

        case "DELETE":
          response = await http.delete(url, headers: headers);
          break;

        case "CUSTOM_POST":
          response = await _sendDioFormData(url, headers, data);
          break;

        default:
          throw Exception("❌ Unsupported HTTP method: $method");
      }

      print("📥 Status: ${response.statusCode}");
      print("📥 Body: ${response.body}");

      final setCookie = response.headers['set-cookie'];
      if (setCookie != null) {
        _sessionCookie = setCookie;
      }

      if (response.body.trim().isEmpty) {
        return {
          "status": 0,
          "message":
              "Server returned empty response (Status: ${response.statusCode})",
        };
      }

      try {
        return jsonDecode(response.body);
      } catch (e) {
        print("❌ JSON DECODE ERROR: $e");
        return {
          "status": 0,
          "message": "Invalid response format (Status: ${response.statusCode})",
        };
      }
    } catch (e) {
      print("❌ API ERROR: $e");
      return {"status": 0, "message": "Unexpected error: $e"};
    }
  }

  /// Sends multipart/form-data using Dio's FormData.
  ///
  /// Uses [FormData.fields.addAll(List<MapEntry<String,String>>)] so that
  /// repeated keys (e.g. selected_category[]) work exactly like Postman's
  /// "Add entry" — they land in PHP's \$_POST, not \$_FILES.
  ///
  /// Example from senior:
  ///   formData.fields.addAll([
  ///     MapEntry("selected_category[]", "1"),
  ///     MapEntry("selected_category[]", "2"),
  ///   ]);
  Future<http.Response> _sendDioFormData(
    Uri url,
    Map<String, String> headers,
    Map<String, dynamic> data,
  ) async {
    // Build the fields list — same pattern as senior's sample
    final List<MapEntry<String, String>> fields = [];
    final List<MapEntry<String, MultipartFile>> files = [];

    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is File) {
        // Single file upload
        files.add(
          MapEntry(
            key,
            await MultipartFile.fromFile(
              value.path,
              filename: value.path.split('/').last,
            ),
          ),
        );
      } else if (value is List) {
        for (final item in value) {
          if (item is File) {
            // File inside a list (e.g. projectfile[])
            files.add(
              MapEntry(
                key,
                await MultipartFile.fromFile(
                  item.path,
                  filename: item.path.split('/').last,
                ),
              ),
            );
          } else {
            // Repeated text field (e.g. selected_category[])
            // Uses MapEntry so duplicate keys are preserved — goes to $_POST
            fields.add(MapEntry(key, item.toString()));
          }
        }
      } else {
        // Normal scalar text field
        fields.add(MapEntry(key, value.toString()));
      }
    }

    // Build FormData exactly like senior's sample
    final FormData formData = FormData();
    formData.fields.addAll(fields);
    formData.files.addAll(files);

    print("===== DIO FORM FIELDS =====");
    for (final f in formData.fields) {
      print("  ${f.key} => ${f.value}");
    }
    print("===== DIO FILE PARTS =====");
    for (final f in formData.files) {
      print("  ${f.key} => ${f.value.filename} (${f.value.length} bytes)");
    }

    // Build Dio options — pass headers (Authorization + Cookie)
    final dio = Dio(
      BaseOptions(
        receiveDataWhenStatusError: true,
        validateStatus: (_) => true, // don't throw on 4xx/5xx
        headers: headers,
      ),
    );

    final dioResponse = await dio.postUri(url, data: formData);

    print("===== DIO STATUS = ${dioResponse.statusCode} =====");
    print("===== DIO BODY = ${dioResponse.data} =====");

    // Convert Dio response → http.Response so the rest of callApi works
    final String bodyStr = dioResponse.data is String
        ? dioResponse.data as String
        : jsonEncode(dioResponse.data);

    // Capture set-cookie from Dio response headers
    final Map<String, String> responseHeaders = {};
    dioResponse.headers.forEach((name, values) {
      responseHeaders[name] = values.join(',');
    });
    if (responseHeaders.containsKey('set-cookie')) {
      _sessionCookie = responseHeaders['set-cookie'];
    }

    return http.Response(
      bodyStr,
      dioResponse.statusCode ?? 500,
      headers: responseHeaders,
    );
  }
}
