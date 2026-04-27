import 'package:flutter/material.dart';
import 'package:dbzile/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:dbzile/features/auth/presentation/pages/signup_page.dart';
import 'package:dbzile/features/auth/presentation/pages/otp_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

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
                  height: 300, // Matched Signup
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
                    children: [
                      _buildLogo(),
                      _buildSkipButton(),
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
                      'Signup & explore best car for you',
                      style: TextStyle(
                        fontSize: 17,
                        color: Color(0xFF2D2F3A),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 25),

                    const AuthTextField(hint: 'Email ID', keyboardType: TextInputType.emailAddress),

                    const SizedBox(height: 15),

                    AuthButton(
                      text: 'Get OTP',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const OtpPage(email: 'user@example.com')),
                        );
                      },
                    ),


                    const SizedBox(height: 35),

                    // Option to sign up if not login
                                        Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'New here? ',
                          style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500, fontSize: 16),
                        ),
                        GestureDetector(
                          onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const SignupPage()),
                        );
                      },
                          child: const Text(
                            'Create an account',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // T&C Section
                    Padding(
                      padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 0),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.8),
                          children: [
                            TextSpan(text: 'By Continuing, you agree to our '),
                            TextSpan(
                              text: 'T&C',
                              style: TextStyle(color: Color(0xFF2D2F3A), fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                            ),
                            TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(color: Color(0xFF2D2F3A), fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildSkipButton() {
    return Container(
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
    );
  }
}
