import 'package:flutter/material.dart';
import 'package:dbzile/features/auth/presentation/pages/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/utils/translation_service.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Buy & Sell Cars Effortlessly',
      'description':
          'Discover new & used cars or list your own in just a few taps',
      'image': 'assets/images/onboarding1.png',
      'bgColor': const Color(0xFFF9E8E8),
      'blobColor': const Color(0xFFF3D5D5),
      'features': [
        {'label': 'Verified\nListings'},
        {'label': 'Best\nPrices'},
        {'label': 'Easy\nProcess'},
      ],
    },
    {
      'title': 'Explore More Than Just Cars',
      'description':
          'Shop car accessories & browse heavy vehicles all in one place',
      'image': 'assets/images/onboarding2.png',
      'bgColor': const Color(0xFFE8F1F9),
      'blobColor': const Color(0xFFD5E6F3),
      'features': [
        {'label': 'Verified\nListings'},
        {'label': 'Trucks & Commercial\nVehicles'},
        {'label': 'Wide\nVariety'},
      ],
    },
    {
      'title': 'Compare & Choose Smartly',
      'description':
          'Compare cars side-by-side and pick the perfect one for you',
      'image': 'assets/images/onboarding3.png',
      'bgColor': const Color(0xFFF9F4E8),
      'blobColor': const Color(0xFFF3EED5),
      'features': [
        {'label': 'Verified\nListings'},
        {'label': 'Trucks & Commercial\nVehicles'},
        {'label': 'Wide\nVariety'},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final currentData = _onboardingData[_currentPage];

    return Scaffold(
      body: Stack(
        children: [
          // Background with Abstract Blobs (Animated transitions)
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            color: currentData['bgColor'] ?? const Color(0xFFF9E8E8),
          ),
          Positioned(
            top: -50,
            right: -80,
            child: _buildBlob(
              350,
              currentData['blobColor'] ?? const Color(0xFFF3D5D5),
            ),
          ),
          Positioned(
            top: 250,
            left: -150,
            child: _buildBlob(450, Colors.white.withOpacity(0.5)),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: _buildBlob(
              300,
              (currentData['blobColor'] ?? const Color(0xFFF3D5D5)).withOpacity(
                0.6,
              ),
            ),
          ),

          // Main Page Content
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              final data = _onboardingData[index];
              final String rawTitle = data['title']!;
              final String rawDesc = data['description']!;
              final titleKey = 'onboarding_title_${index + 1}';
              final descKey = 'onboarding_desc_${index + 1}';

              return OnboardingContent(
                title: titleKey.t(fallback: rawTitle),
                description: descKey.t(fallback: rawDesc),
                image: data['image']!,
                features: data['features'],
              );
            },
          ),

          // Top Header (Logo & Skip)
          Positioned(
            top: 35,
            left: 15,
            right: 15,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [_buildLogo(), _buildSkipButton()],
            ),
          ),

          // Bottom Navigation (Dots & Action Button)
          Positioned(
            bottom: 50,
            left: 30,
            right: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [_buildDots(), _buildActionButton()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlob(double size, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 50,
            spreadRadius: 20,
          ),
        ],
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
    return GestureDetector(
      onTap: () => _navigateToHome(),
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

  Widget _buildDots() {
    return Row(
      children: List.generate(
        _onboardingData.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(right: 8),
          height: 8,
          width: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == index
                ? const Color(0xFFFF4B2B)
                : const Color(0xFFFF4B2B).withOpacity(0.15),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    bool isLastPage = _currentPage == _onboardingData.length - 1;

    return GestureDetector(
      onTap: () {
        if (isLastPage) {
          _navigateToHome();
        } else {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 55,
        width: isLastPage ? 165 : 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32.5),
          gradient: const LinearGradient(
            colors: [Color(0xFFFF4B2B), Color(0xFFFF8008)],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF4B2B).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: isLastPage
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'get_started'.t(fallback: 'Get Started'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ],
                    )
                  : const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _navigateToHome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }
}

class OnboardingContent extends StatelessWidget {
  final String title, description, image;
  final List<dynamic> features;

  const OnboardingContent({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 120),
        // Image Section
        SizedBox(
          height: 280,
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.only(
              right: image.contains('onboarding1') ? 80 : 0,
            ),
            child: Image.asset(
              image,
              fit: BoxFit.fill,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.directions_car,
                size: 100,
                color: Colors.grey,
              ),
            ),
          ),
        ),

        const SizedBox(height: 15),

        // Text Content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1E202C),
                  height: 1.1,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF6B6E82),
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 35),

              // Features Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: features
                    .map((feature) => _buildFeatureItem(feature['label']))
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(String label) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: const Center(
              child: Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.black54,
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label
                .toLowerCase()
                .replaceAll('\n', '_')
                .replaceAll(' ', '_')
                .replaceAll('&', 'and')
                .t(fallback: label),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.visible,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E202C),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
