import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:dbzile/utils/translation_service.dart';
import 'package:dbzile/features/profile/presentation/pages/my_ads_page.dart';

class PaymentWebViewPage extends StatefulWidget {
  final String initialUrl;
  const PaymentWebViewPage({super.key, required this.initialUrl});

  @override
  State<PaymentWebViewPage> createState() => _PaymentWebViewPageState();
}

class _PaymentWebViewPageState extends State<PaymentWebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Can add progress bar here if needed
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) async {
            setState(() {
              _isLoading = false;
              _opacity = 1.0;
            });
            await _checkPaymentStatus();
          },
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  Future<void> _checkPaymentStatus() async {
    try {
      // Evaluate document body text to see if success response is printed
      final dynamic result = await _controller.runJavaScriptReturningResult(
        "document.body.innerText",
      );

      String bodyText = result.toString();

      // Clean up string wrapper if returned as JSON-encoded string
      if (bodyText.startsWith('"') && bodyText.endsWith('"')) {
        try {
          bodyText = jsonDecode(bodyText).toString();
        } catch (_) {}
      }

      final lowerText = bodyText.toLowerCase();

      if (lowerText.contains('ad featured successfully') ||
          lowerText.contains('payment successful') ||
          (lowerText.contains('"status":1') ||
              lowerText.contains('"status": 1'))) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'payment_successful'.t(fallback: 'Payment successful!'),
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to MyAdsPage
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const MyAdsPage(fromAdSuccess: true),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint("Error reading WebView content: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF771217),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'payment'.t(fallback: 'Payment'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          AnimatedOpacity(
            opacity: _opacity,
            duration: const Duration(milliseconds: 300),
            child: WebViewWidget(controller: _controller),
          ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF5252)),
            ),
        ],
      ),
    );
  }
}
