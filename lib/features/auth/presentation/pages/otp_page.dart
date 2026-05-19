import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:dbzile/features/location/presentation/pages/location_selection_page.dart';
import 'package:dbzile/core/session/session.dart';
import 'package:dbzile/utils/auth_user.dart';

class OtpPage extends StatefulWidget {
  final String email;
  final String? receivedOtp;
  final String? signupName;
  final String? signupPhone;

  const OtpPage({
    super.key,
    required this.email,
    this.receivedOtp,
    this.signupName,
    this.signupPhone,
  });

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  
  Timer? _timer;
  int _timerSeconds = 30;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startTimer();

    // Ask permission before auto-filling the OTP if received
    if (widget.receivedOtp != null && widget.receivedOtp!.length == 4) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _requestAutoFillPermission(widget.receivedOtp!);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _fillOtp(String otp) {
    if (otp.length == 4) {
      for (int i = 0; i < 4; i++) {
        _controllers[i].text = otp[i];
      }
      setState(() {});
    }
  }

  Future<void> _requestAutoFillPermission(String otp) async {
    if (!mounted) return;

    final bool? shouldFill = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => const SizedBox(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: FadeTransition(
            opacity: animation,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: Colors.white,
              titlePadding: EdgeInsets.zero,
              contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4B2B).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.sms_rounded,
                      color: Color(0xFFFF4B2B),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Autofill Verification Code?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'We detected an OTP code sent to your email. Would you like to autofill it?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'No, thanks',
                          style: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4B2B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Autofill',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (shouldFill == true && mounted) {
      _fillOtp(otp);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _timerSeconds = 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds == 0) {
        timer.cancel();
      } else {
        setState(() {
          _timerSeconds--;
        });
      }
    });
  }

  Future<void> _resendOtp() async {
    if (_timerSeconds > 0) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await AuthUser().callApi(
        method: 'POST',
        api: 'send_login_otp',
        data: {'email': widget.email},
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        final newOtp = response['otp']?.toString() ?? '';
        final message = response['message'] ?? 'OTP resent successfully!';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.green),
        );

        if (newOtp.length == 4) {
          _requestAutoFillPermission(newOtp);
        }

        _startTimer();
      } else {
        final message = response?['message'] ?? 'Failed to resend OTP.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifyOtp() async {
    final enteredOtp = _controllers.map((c) => c.text.trim()).join();
    if (enteredOtp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the full 4-digit OTP'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final bool isSignup = widget.signupName != null;
      final String endpoint = isSignup ? 'register' : 'login_with_otp';

      final Map<String, dynamic> requestData = {
        'email': widget.email,
        'otp': enteredOtp,
      };

      if (isSignup) {
        requestData['name'] = widget.signupName!;
        requestData['phone'] = widget.signupPhone!;
        requestData['mobile'] = widget.signupPhone!;
      }

      var response = await AuthUser().callApi(
        method: 'POST',
        api: endpoint,
        data: requestData,
        requireAuth: false,
      );

      // Fallback: If signup or login_with_otp fails, try other standard endpoint formats
      if ((response == null || response['status'].toString() != "1") && isSignup) {
        print("🔄 Signup endpoint failed or not found, falling back to login_with_otp");
        response = await AuthUser().callApi(
          method: 'POST',
          api: 'login_with_otp',
          data: requestData,
          requireAuth: false,
        );
      }

      if ((response == null || response['status'].toString() != "1")) {
        print("🔄 Verification failed, trying generic login endpoint");
        response = await AuthUser().callApi(
          method: 'POST',
          api: 'login_otp',
          data: requestData,
          requireAuth: false,
        );
      }

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        final token = response['token'] ?? response['data']?['token'] ?? response['auth_token'];
        final memberData = response['member_data'] ?? response['data'] ?? response['user'];

        if (token != null) {
          userSession.authToken = token.toString();
          final prefs = await SharedPreferences.getInstance();
          if (memberData != null) {
            await prefs.setString("member_data", jsonEncode(memberData));
          }

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Verification successful!'), backgroundColor: Colors.green),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LocationSelectionPage()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Auth token missing in backend response'), backgroundColor: Colors.orange),
          );
        }
      } else {
        final message = response?['message'] ?? 'Invalid OTP code. Please try again.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification error: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background City Skyline (Faint)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: 0.1,
              child: Image.asset(
                'assets/images/logo.png',
                height: 300,
                fit: BoxFit.contain,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 45),
                // Back Button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.black54),
                  ),
                ),

                const SizedBox(height: 45),

                const Text(
                  'Verify your email id',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'OTP has been sent to ${widget.email}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black45,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 35),
                
                // OTP Boxes (Interactive Input)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(4, (index) => _buildInteractiveOtpBox(index)),
                ),

                const SizedBox(height: 30),

                // Timer & Resend
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _timerSeconds > 0
                          ? '00:${_timerSeconds.toString().padLeft(2, '0')}'
                          : '00:00',
                      style: const TextStyle(
                        color: Colors.black45,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    GestureDetector(
                      onTap: _timerSeconds == 0 ? _resendOtp : null,
                      child: RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: "Didn't get it? ",
                              style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
                            ),
                            TextSpan(
                              text: "Send OTP",
                              style: TextStyle(
                                color: _timerSeconds == 0 ? const Color(0xFFFF4B2B) : Colors.black26,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                _isLoading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
                          ),
                        ),
                      )
                    : AuthButton(
                        text: 'Verify OTP',
                        onTap: _verifyOtp,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveOtpBox(int index) {
    return Container(
      width: 70,
      height: 55,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _focusNodes[index].hasFocus
              ? const Color(0xFFFF4B2B)
              : _controllers[index].text.isNotEmpty
                  ? const Color(0xFF00C566)
                  : Colors.grey.shade200,
          width: 1.5,
        ),
      ),
      child: Center(
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          cursorColor: Colors.grey,
          cursorHeight: 22.0,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            const SingleDigitOrPasteFormatter(),
          ],
          decoration: const InputDecoration(
            counterText: "",
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) {
            if (value.isNotEmpty) {
              if (value.length == 4) {
                for (int i = 0; i < 4; i++) {
                  _controllers[i].text = value[i];
                }
                _focusNodes[3].unfocus();
                setState(() {});
                return;
              }
              if (index < 3) {
                _focusNodes[index + 1].requestFocus();
              } else {
                _focusNodes[index].unfocus();
              }
            } else {
              if (index > 0) {
                _focusNodes[index - 1].requestFocus();
              }
            }
            setState(() {}); // Redraw borders
          },
        ),
      ),
    );
  }
}

class SingleDigitOrPasteFormatter extends TextInputFormatter {
  const SingleDigitOrPasteFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    if (newValue.text.length == 4) {
      return newValue;
    }

    if (newValue.text.length > 1) {
      final newChar = newValue.text.substring(newValue.text.length - 1);
      return TextEditingValue(
        text: newChar,
        selection: TextSelection.collapsed(offset: newChar.length),
      );
    }

    return newValue;
  }
}
