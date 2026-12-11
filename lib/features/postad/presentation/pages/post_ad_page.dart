import 'package:flutter/material.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class PostAdPage extends StatelessWidget {
  const PostAdPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),
                Row(
                  children: [
                    // Back Button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF0F0F0),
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
                      'what_would_you_like_to_do'.t(fallback: 'What would you like to do?'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // Goal Cards
                _buildGoalCard(
                  context,
                  title: 'new_car'.t(fallback: 'New Car'),
                  description: 'post_new_car_desc'.t(fallback: 'Post your Ad and Sell new cars with Dbzile'),
                  image: 'assets/images/new_car.png',
                  bgColor: const Color(0xFFE9F2FA),
                  titleColor: const Color(0xFF003B73),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SellCarPage(categoryKey: 'new-car'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),
                _buildGoalCard(
                  context,
                  title: 'used_car'.t(fallback: 'Used Car'),
                  description:
                      'post_used_car_desc'.t(fallback: 'Post your ad & connect with buyers effortlessly'),
                  image: 'assets/images/used_car.png',
                  bgColor: const Color(0xFFEDEAD8),
                  titleColor: const Color(0xFF4A4E00),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SellCarPage(categoryKey: 'used-car'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),
                _buildGoalCard(
                  context,
                  title: 'accessories'.t(fallback: 'Accessories'),
                  description:
                      'post_accessories_desc'.t(fallback: 'Post your ad and sell car accessories with ease'),
                  image: 'assets/images/tierAd.png',
                  bgColor: const Color(0xFFEAF5EA),
                  titleColor: const Color(0xFF1E5F1E),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SellCarPage(categoryKey: 'car-accessories'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),
                _buildGoalCard(
                  context,
                  title: 'rent_a_car'.t(fallback: 'Rent A Car'),
                  description:
                      'post_rent_car_desc'.t(fallback: 'Rent out your vehicle or list your rental business'),
                  image: 'assets/images/used_car2.png',
                  bgColor: const Color(0xFFF7E9FA),
                  titleColor: const Color(0xFF5A1E5F),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SellCarPage(categoryKey: 'rent-a-car'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),
                _buildGoalCard(
                  context,
                  title: 'heavy_vehicles'.t(fallback: 'Heavy Vehicles'),
                  description:
                      'post_heavy_vehicles_desc'.t(fallback: 'Post your ad and sell trucks & commercial vehicles'),
                  image: 'assets/images/heavy.png',
                  bgColor: const Color(0xFFFCEFE9),
                  titleColor: const Color(0xFF732E00),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SellCarPage(categoryKey: 'heavy-vehicles'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context, {
    required String title,
    required String description,
    required String image,
    required Color bgColor,
    required Color titleColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        width: double.infinity,
        height: 100,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.55,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              top: 0,
              width: MediaQuery.of(context).size.width * 0.3,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
                child: Image.asset(
                  image,
                  alignment: Alignment.centerRight,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
