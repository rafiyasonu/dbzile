import 'package:flutter/material.dart';
import 'package:dbzile/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:dbzile/features/auth/presentation/pages/signup_page.dart';
import 'package:dbzile/features/auth/presentation/pages/otp_page.dart';
import 'package:dbzile/features/location/presentation/pages/location_selection_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/utils/translation_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailHasError = false;
  String? _emailValidationError;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
    TranslationService().languageNotifier.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    TranslationService().languageNotifier.removeListener(_onLanguageChanged);
    _emailController.dispose();
    super.dispose();
  }

  void _onLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onEmailChanged() {
    if ((_emailHasError || _emailValidationError != null) &&
        _emailController.text.trim().isNotEmpty) {
      setState(() {
        _emailHasError = false;
        _emailValidationError = null;
      });
    }
  }

  Future<void> _getOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _emailValidationError = 'enter_your_email'.t(
          fallback: 'Enter your email',
        );
        _emailHasError = true;
      });
      return;
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      setState(() {
        _emailValidationError = 'invalid_email'.t(fallback: 'Invalid email');
        _emailHasError = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await AuthUser().callApi(
        method: 'POST',
        api: 'send_login_otp',
        data: {'email': email},
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        final otp = response['otp']?.toString() ?? '';
        final message = response['message'] ?? 'OTP sent successfully!';

        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text(message),
        //     backgroundColor: Colors.green,
        //   ),
        // );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpPage(email: email, receivedOtp: otp),
          ),
        );
      } else {
        String message = 'failed_to_send_otp_please_try_again'.t(
          fallback: 'Failed to send OTP. Please try again.',
        );
        if (response != null) {
          dynamic errorVal;
          if (response is Map) {
            errorVal =
                response['message'] ??
                response['error'] ??
                response['msg'] ??
                response['errors'];
          } else if (response is List && response.isNotEmpty) {
            errorVal = response;
          }

          if (errorVal != null) {
            if (errorVal is List && errorVal.isNotEmpty) {
              final firstError = errorVal.first;
              if (firstError is Map) {
                message =
                    firstError['message']?.toString() ??
                    firstError['error']?.toString() ??
                    firstError['msg']?.toString() ??
                    firstError.toString();
              } else {
                message = firstError.toString();
              }
            } else if (errorVal is Map) {
              message =
                  errorVal['message']?.toString() ??
                  errorVal['error']?.toString() ??
                  errorVal['msg']?.toString() ??
                  errorVal.toString();
            } else {
              message = errorVal.toString();
            }
          }
        }
        setState(() {
          _emailValidationError = message;
          _emailHasError = true;
        });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section with Layered Illustration (Sharp Corners)
            Stack(
              children: [
                Container(
                  height: 250, // Matched Signup
                  width: double.infinity,
                  decoration: const BoxDecoration(color: Color(0xFFF9E8E8)),
                ),

                // Clouds
                Positioned(
                  top: 80,
                  left: 40,
                  child: Image.asset(
                    'assets/images/Cloud.png',
                    width: 70,
                    opacity: const AlwaysStoppedAnimation(0.6),
                  ),
                ),
                Positioned(
                  top: 120,
                  right: 50,
                  child: Image.asset(
                    'assets/images/Cloud.png',
                    width: 90,
                    opacity: const AlwaysStoppedAnimation(0.6),
                  ),
                ),

                // Buildings
                Positioned(
                  bottom: 0,
                  right: 20,
                  child: Image.asset(
                    'assets/images/signup_building.png',
                    height: 200,
                    width: 140,
                  ),
                ),

                // Leaf
                Positioned(
                  top: 100,
                  right: 0,
                  child: Image.asset(
                    'assets/images/signup_leaf.png',
                    width: 40, // Matched Signup
                    fit: BoxFit.contain,
                  ),
                ),

                // Car
                Positioned(
                  bottom: 25,
                  left: 20,
                  child: Image.asset(
                    'assets/images/signup_car.png',
                    width: 150,
                    fit: BoxFit.contain,
                  ),
                ),

                // Logo & Skip
                Positioned(
                  top: 35,
                  left: 15,
                  right: 15,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildLogo(), _buildSkipButton(context)],
                  ),
                ),
              ],
            ),

            // Form Section with Rounded Top Corners overlapping the banner
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 30,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFF6C2828), Color(0xFFAC1D24)],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ).createShader(bounds),
                      child: Text(
                        'get_best_car_deals'.t(fallback: 'Get Best Car Deals'),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'login_and_explore_best_car_for_you'.t(
                        fallback: 'Login and explore best car for you',
                      ),
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFF2D2F3A),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 25),

                    AuthTextField(
                      controller: _emailController,
                      hint: 'email_id'.t(fallback: 'Email ID'),
                      keyboardType: TextInputType.text,
                      cursorColor: Colors.grey,
                      cursorHeight: 18.0,
                      borderColor: _emailHasError ? Colors.orange : null,
                      autofillHints: null,
                      enableSuggestions: false,
                      autocorrect: false,
                    ),

                    if (_emailValidationError != null) ...[
                      Transform.translate(
                        offset: const Offset(0, -10),
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 4.0,
                            bottom: 0.0,
                          ),
                          child: Text(
                            _emailValidationError!,
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 15),

                    _isLoading
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFFF4B2B),
                                ),
                              ),
                            ),
                          )
                        : AuthButton(
                            text: 'get_otp'.t(fallback: 'Get OTP'),
                            onTap: _getOtp,
                          ),

                    const SizedBox(height: 20),

                    // Option to sign up if not login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'new_here'.t(fallback: 'New here? '),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignupPage(),
                              ),
                            );
                          },
                          child: Text(
                            'create_an_account'.t(
                              fallback: 'Create an account',
                            ),
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      children: [
        Text(
          'D',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: const Color(0xFFFF4B2B),
            letterSpacing: -5,
          ),
        ),
        Text(
          'c',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF2D2F3A),
          ),
        ),
      ],
    );
  }

  Widget _buildSkipButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const LocationSelectionPage(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'skip'.t(fallback: 'Skip'),
          style: const TextStyle(
            color: Color(0xFF2D2F3A),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
