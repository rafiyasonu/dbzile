import 'package:flutter/material.dart';
import 'package:dbzile/features/profile/presentation/pages/payment_method_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class PlansPage extends StatelessWidget {
  const PlansPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    _buildPlanCard(
                      context,
                      title: 'lite'.t(fallback: 'Lite'),
                      billing: 'monthly'.t(fallback: 'Monthly'),
                      price: '649',
                      originalPrice: '899',
                      benefits: [
                        'max_1000_massage_conversation'.t(fallback: 'Maximum 1000 Massage covertation'),
                        'max_3_staffs_add_account'.t(fallback: 'Maximum 3 Staffs add your account'),
                        'max_3_staffs_add_account'.t(fallback: 'Maximum 3 Staffs add your account'),
                      ],
                      color: const Color(0xFFFFF1F1),
                    ),
                    const SizedBox(height: 20),
                    _buildPlanCard(
                      context,
                      title: 'economy'.t(fallback: 'Economy'),
                      billing: 'yearly'.t(fallback: 'Yearly'),
                      price: '999',
                      originalPrice: '899', // Following mockup exactly as requested
                      isRecommended: true,
                      benefits: [
                        'unlimited_massage_conversation'.t(fallback: 'Unlimited Massage conversation'),
                        'max_3_staffs_add_account'.t(fallback: 'Maximum 3 Staffs add your account'),
                        'max_3_staffs_add_account'.t(fallback: 'Maximum 3 Staffs add your account'),
                      ],
                      color: const Color(0xFFFFF1F1),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 240, 240, 240),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Text(
            'plans'.t(fallback: 'Plans'),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String title,
    required String billing,
    required String price,
    required String originalPrice,
    required List<String> benefits,
    required Color color,
    bool isRecommended = false,
  }) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                  if (isRecommended) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5252),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'recommended_caps'.t(fallback: 'RECOMENDED'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 15),
              Text(
                billing,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹$price',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFF5252),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '₹$originalPrice',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      decoration: TextDecoration.lineThrough,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                'benefits'.t(fallback: 'Benefits'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D2F3A),
                ),
              ),
              const SizedBox(height: 10),
              ...benefits.map((benefit) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            benefit,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentMethodPage(amount: price),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF5252), Color(0xFFFF6B00)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'subscribe_now'.t(fallback: 'Subscribe Now'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: ClipPath(
            clipper: BadgeClipper(),
            child: Container(
              padding: const EdgeInsets.fromLTRB(15, 8, 10, 8),
              decoration: const BoxDecoration(
                color: Color(0xFF9B1B1B),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                ),
              ),
              child: Text(
                '25_percent_off'.t(fallback: '25% Off'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BadgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.quadraticBezierTo(size.width * 0.8, size.height * 0.8, 0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
