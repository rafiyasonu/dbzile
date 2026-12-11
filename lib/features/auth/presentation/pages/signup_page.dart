import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dbzile/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:dbzile/features/auth/presentation/pages/login_page.dart';
import 'package:dbzile/features/auth/presentation/pages/otp_page.dart';
import 'package:dbzile/features/location/presentation/pages/location_selection_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/utils/translation_service.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  bool _isLoading = false;

  bool _emailHasError = false;
  String? _emailValidationError;
  String? _lastCheckedExistingEmail;
  bool _phoneHasError = false;
  String? _phoneValidationError;
  bool _nameHasError = false;
  String? _nameValidationError;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
    _nameController.addListener(_onFieldChanged);
    _emailFocusNode.addListener(_onEmailFocusChanged);
    _phoneFocusNode.addListener(_onPhoneFocusChanged);
  }

  @override
  void dispose() {
    _emailController.removeListener(_onFieldChanged);
    _phoneController.removeListener(_onFieldChanged);
    _nameController.removeListener(_onFieldChanged);
    _emailFocusNode.removeListener(_onEmailFocusChanged);
    _phoneFocusNode.removeListener(_onPhoneFocusChanged);
    _emailController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  Future<void> _onEmailFocusChanged() async {
    if (!_emailFocusNode.hasFocus) {
      final email = _emailController.text.trim();
      if (email.isNotEmpty) {
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
          setState(() {
            _emailValidationError = 'invalid_email'.t(fallback: 'Invalid email');
            _emailHasError = true;
          });
          return;
        }

        final response = await AuthUser().callApi(
          method: 'POST',
          api: 'check_signup',
          data: {
            'email': email,
            'name': '',
            'phone': '',
          },
          requireAuth: false,
        );
        if (!mounted) return;
        
        if (response != null && response['status'].toString() == "0") {
          String message = '';
          dynamic errorVal = response['message'] ?? response['error'] ?? response['msg'] ?? response['errors'];
          if (errorVal is List && errorVal.isNotEmpty) {
            for (var err in errorVal) {
              if (err is Map) {
                if (err['id'] == 'email') {
                  message = err['message']?.toString() ?? err['error']?.toString() ?? err['msg']?.toString() ?? err.toString();
                  break;
                }
                String tempMsg = err['message']?.toString() ?? err['error']?.toString() ?? err['msg']?.toString() ?? err.toString();
                if (tempMsg.toLowerCase().contains('email') || tempMsg.toLowerCase().contains('already')) {
                  message = tempMsg;
                  break;
                }
              }
            }
          } else if (errorVal != null) {
            message = errorVal.toString();
          }

          if (message.toLowerCase().contains('exist') || message.toLowerCase().contains('already') || message.toLowerCase().contains('taken')) {
            setState(() {
              _emailValidationError = message;
              _emailHasError = true;
              _lastCheckedExistingEmail = email;
            });
          }
        }
      }
    }
  }

  Future<void> _onPhoneFocusChanged() async {
    if (!_phoneFocusNode.hasFocus) {
      final phone = _phoneController.text.trim();
      if (phone.isNotEmpty) {
        if (phone.length != 10) {
          setState(() {
            _phoneValidationError = 'enter_a_valid_10_digit_mobile_number'.t(
              fallback: 'Enter a valid 10 digit mobile number',
            );
            _phoneHasError = true;
          });
        }
      }
    }
  }

  void _onFieldChanged() {
    if (_emailValidationError != null || _emailHasError) {
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        setState(() {
          _emailHasError = false;
          _emailValidationError = null;
        });
      } else if (_emailValidationError == 'Invalid email') {
        if (RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
          setState(() {
            _emailHasError = false;
            _emailValidationError = null;
          });
        }
      } else {
        if (_lastCheckedExistingEmail == null || email != _lastCheckedExistingEmail) {
          setState(() {
            _emailHasError = false;
            _emailValidationError = null;
          });
        }
      }
    }
    if (_phoneValidationError != null || _phoneHasError) {
      final phone = _phoneController.text.trim();
      if (phone.isEmpty) {
        setState(() {
          _phoneHasError = false;
          _phoneValidationError = null;
        });
      } else if (_phoneValidationError == 'Enter a valid 10 digit mobile number') {
        if (phone.length == 10) {
          setState(() {
            _phoneHasError = false;
            _phoneValidationError = null;
          });
        }
      } else {
        setState(() {
          _phoneHasError = false;
          _phoneValidationError = null;
        });
      }
    }
    if ((_nameHasError || _nameValidationError != null) && _nameController.text.trim().isNotEmpty) {
      setState(() {
        _nameHasError = false;
        _nameValidationError = null;
      });
    }
  }

  Future<void> _getOtp() async {
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final name = _nameController.text.trim();

    bool hasError = false;

    setState(() {
      if (email.isEmpty) {
        _emailValidationError = 'enter_your_email'.t(fallback: 'Enter your email');
        _emailHasError = true;
        hasError = true;
      } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        _emailValidationError = 'invalid_email'.t(fallback: 'Invalid email');
        _emailHasError = true;
        hasError = true;
      }

      if (phone.isEmpty) {
        _phoneValidationError = 'enter_your_mobile_number'.t(
          fallback: 'Enter your mobile number',
        );
        _phoneHasError = true;
        hasError = true;
      } else if (phone.length != 10) {
        _phoneValidationError = 'enter_a_valid_10_digit_mobile_number'.t(
          fallback: 'Enter a valid 10 digit mobile number',
        );
        _phoneHasError = true;
        hasError = true;
      }

      if (name.isEmpty) {
        _nameValidationError = 'enter_your_full_name'.t(
          fallback: 'Enter your full name',
        );
        _nameHasError = true;
        hasError = true;
      }
    });

    if (hasError) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // First send the OTP by checking signup
      final response = await AuthUser().callApi(
        method: 'POST',
        api: 'check_signup',
        data: {
          'email': email,
          'name': name,
          'phone': phone,
        },
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        final otp = response['otp']?.toString() ?? '';
        final message = response['message'] ?? 'OTP sent successfully!';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.green),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpPage(
              email: email,
              receivedOtp: otp,
              signupName: name,
              signupPhone: phone,
            ),
          ),
        );
      } else {
        String message = 'Failed to send OTP. Please try again.';
        if (response != null) {
          dynamic errorVal;
          if (response is Map) {
            errorVal = response['message'] ??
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
                message = firstError['message']?.toString() ??
                          firstError['error']?.toString() ??
                          firstError['msg']?.toString() ??
                          firstError.toString();
              } else {
                message = firstError.toString();
              }
            } else if (errorVal is Map) {
              message = errorVal['message']?.toString() ??
                        errorVal['error']?.toString() ??
                        errorVal['msg']?.toString() ??
                        errorVal.toString();
            } else {
              message = errorVal.toString();
            }
          }
        }

        final lowerMsg = message.toLowerCase();
        if (lowerMsg.contains('email') || lowerMsg.contains('exist') || lowerMsg.contains('already') || lowerMsg.contains('taken')) {
          setState(() {
            _emailValidationError = message;
            _emailHasError = true;
            _lastCheckedExistingEmail = email;
          });
        } else if (lowerMsg.contains('phone') || lowerMsg.contains('mobile') || lowerMsg.contains('number')) {
          setState(() {
            _phoneValidationError = message;
            _phoneHasError = true;
          });
        } else if (lowerMsg.contains('name')) {
          setState(() {
            _nameValidationError = message;
            _nameHasError = true;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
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
                  height: 250,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF9E8E8),
                  ),
                ),
                
                // Clouds
                Positioned(
                  top: 80,
                  left: 40,
                  child: Image.asset('assets/images/Cloud.png', width: 70, opacity: const AlwaysStoppedAnimation(0.6)),
                ),
                Positioned(
                  top: 120,
                  right: 50,
                  child: Image.asset('assets/images/Cloud.png', width: 90, opacity: const AlwaysStoppedAnimation(0.6)),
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
                    width: 40,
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
                    children: [
                      _buildLogo(),
                      _buildSkipButton(context),
                    ],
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
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 30),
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
                      'signup_and_explore_best_car_for_you'.t(
                        fallback: 'Signup and explore best car for you',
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
                      focusNode: _emailFocusNode,
                    ),
                    if (_emailValidationError != null) ...[
                      Transform.translate(
                        offset: const Offset(0, -10),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0, bottom: 0.0),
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
                    AuthTextField(
                      controller: _phoneController,
                      hint: 'ten_digits_mobile_number'.t(fallback: '10 digits mobile number'),
                      keyboardType: TextInputType.phone,
                      cursorColor: Colors.grey,
                      cursorHeight: 18.0,
                      borderColor: _phoneHasError ? Colors.orange : null,
                      focusNode: _phoneFocusNode,
                    ),
                    if (_phoneValidationError != null) ...[
                      Transform.translate(
                        offset: const Offset(0, -10),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0, bottom: 0.0),
                          child: Text(
                            _phoneValidationError!,
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                    AuthTextField(
                      controller: _nameController,
                      hint: 'full_name'.t(fallback: 'Full Name'),
                      cursorColor: Colors.grey,
                      cursorHeight: 18.0,
                      borderColor: _nameHasError ? Colors.orange : null,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r"[a-zA-ZÀ-ÿ\s']"),
                        ),
                      ],
                    ),
                    if (_nameValidationError != null) ...[
                      Transform.translate(
                        offset: const Offset(0, -10),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0, bottom: 0.0),
                          child: Text(
                            _nameValidationError!,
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
                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
                              ),
                            ),
                          )
                        : AuthButton(
                            text: 'get_otp'.t(fallback: 'Get OTP'),
                            onTap: _getOtp,
                          ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'already_have_an_account'.t(fallback: 'Already have an account? '),
                          style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w500, fontSize: 16),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginPage()),
                            );
                          },
                          child: Text(
                            'log_in'.t(fallback: 'Log In'),
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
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
          MaterialPageRoute(builder: (context) => const LocationSelectionPage()),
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
