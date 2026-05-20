import 'package:flutter/material.dart';
import 'package:dbzile/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:dbzile/features/auth/presentation/pages/login_page.dart';
import 'package:dbzile/features/auth/presentation/pages/otp_page.dart';
import 'package:dbzile/features/location/presentation/pages/location_selection_page.dart';
import 'package:dbzile/utils/auth_user.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _getOtp() async {
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email ID'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (phone.isEmpty || phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit mobile number'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name'), backgroundColor: Colors.orange),
      );
      return;
    }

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
          ),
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
                  height: 300,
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
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFF6C2828), Color(0xFFAC1D24)],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ).createShader(bounds),
                      child: const Text(
                        'Get Best Car Deals',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'login & explore best car for you',
                      style: TextStyle(
                        fontSize: 17,
                        color: Color(0xFF2D2F3A),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 25),

                    AuthTextField(
                      controller: _emailController,
                      hint: 'Email ID',
                      keyboardType: TextInputType.text,
                      cursorColor: Colors.grey,
                      cursorHeight: 18.0,
                      autofillHints: null,
                      enableSuggestions: false,
                      autocorrect: false,
                    ),
                    AuthTextField(
                      controller: _phoneController,
                      hint: '10 digits mobile number',
                      keyboardType: TextInputType.phone,
                      cursorColor: Colors.grey,
                      cursorHeight: 18.0,
                    ),
                    AuthTextField(
                      controller: _nameController,
                      hint: 'Full Name',
                      cursorColor: Colors.grey,
                      cursorHeight: 18.0,
                    ),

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
                            text: 'Get OTP',
                            onTap: _getOtp,
                          ),

                    const SizedBox(height: 35),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an account? ',
                          style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500, fontSize: 16),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginPage()),
                            );
                          },
                          child: const Text(
                            'Log In',
                            style: TextStyle(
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
        child: const Text(
          'Skip',
          style: TextStyle(
            color: Color(0xFF2D2F3A),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
