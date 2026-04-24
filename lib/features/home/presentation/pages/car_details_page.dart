import 'package:flutter/material.dart';

class CarDetailsPage extends StatelessWidget {
  const CarDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageHeader(context),
            _buildCarInfo(),
            _buildSellerSection(),
            _buildMapSection(),
            _buildAdInfo(),
            _buildHighlightedFeatures(),
            _buildDescription(),
            _buildFeaturesAndSpecs(),
            _buildRecommendedSection(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildImageHeader(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 350,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFFE5E5E5),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildCircleButton(Icons.arrow_back, onTap: () => Navigator.pop(context)),
                    Row(
                      children: [
                        _buildCircleButton(Icons.favorite_border),
                        const SizedBox(width: 15),
                        _buildCircleButton(Icons.share_outlined),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Image.asset(
                  'assets/images/recommended_car1.png',
                  fit: BoxFit.contain,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2F3A).withOpacity(0.9),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildThumbIcon('Exterior', 'assets/images/car_exterior.png'),
                    _buildThumbIcon('Interior', 'assets/images/car_interior.png'),
                    _buildThumbIcon('Features', 'assets/images/car_features.png'),
                    _buildThumbIcon('Highlights', Icons.auto_awesome),
                    _buildThumbIcon('Tyres', 'assets/images/car_tyres.png'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCircleButton(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.black, size: 20),
      ),
    );
  }

  Widget _buildThumbIcon(String label, dynamic iconData) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white24,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: ClipOval(
            child: iconData is IconData
                ? Icon(iconData, color: Colors.orange, size: 24)
                : Image.asset(iconData, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.directions_car, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildCarInfo() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '2017 Tata Tiago 1.2 Revotron',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A)),
          ),
          const SizedBox(height: 5),
          const Text(
            '1.2 Revotron XT Option',
            style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          const Text(
            '11,000 Kms  •  Manual  •  Petrol',
            style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            '₹3.55 Lakh',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A)),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 25,
            backgroundImage: AssetImage('assets/images/user_avatar.png'),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Posted By Asharam Pokhira',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2D2F3A)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Member since Mar 2016',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chat_bubble_outline, color: Colors.orange, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        image: const DecorationImage(
          image: AssetImage('assets/images/map_dummy.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Center(
        child: Icon(Icons.location_on, color: Colors.red, size: 40),
      ),
    );
  }

  Widget _buildAdInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'AD ID 1837779651',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
          ),
          Text(
            'REPORT THIS AD',
            style: TextStyle(fontSize: 12, color: Colors.red.shade700, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightedFeatures() {
    return _buildSectionContainer(
      title: 'Highlighted Features',
      child: Column(
        children: [
          _buildFeatureGrid(),
          const SizedBox(height: 20),
          _buildOutlineButton('See all Features'),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.5,
      children: [
        _buildFeatureItem('Engine', '4969 Cc'),
        _buildFeatureItem('Registration Year', 'Sep 2022'),
        _buildFeatureItem('Seat Capacity', '5'),
        _buildFeatureItem('Kms Driven', '212 Km'),
        _buildFeatureItem('Insurance Validity', 'Aug 2026'),
        _buildFeatureItem('Insurance Type', 'Comprehensive'),
      ],
    );
  }

  Widget _buildFeatureItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF2D2F3A))),
      ],
    );
  }

  Widget _buildDescription() {
    return _buildSectionContainer(
      title: 'Description',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Standard Safety : Lexus Safety System+ Comes Standard On Most Recent Models, Including Features Like Forward Collision Warning, Automatic Emergency Braking, Lane Departure Warning, And Adaptive Cruise Control.',
            style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.5, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          _buildOutlineButton('Read More', textColor: Colors.red),
        ],
      ),
    );
  }

  Widget _buildFeaturesAndSpecs() {
    return _buildSectionContainer(
      title: 'Features and Specifications',
      child: Column(
        children: [
          Row(
            children: [
              _buildTab('FEATURES', true),
              _buildTab('SPECIFICATIONS', false),
            ],
          ),
          const SizedBox(height: 20),
          _buildFeatureSubSection('COMFORT', ['Hands-Free Tailgate', 'Voice Commands', 'KeyLess Entry']),
          const SizedBox(height: 20),
          _buildFeatureSubSection('INTERIOR', ['Electronic Multi-Tripmeter', 'Tachometer']),
          const SizedBox(height: 20),
          _buildOutlineButton('View all features', textColor: Colors.red),
        ],
      ),
    );
  }

  Widget _buildTab(String label, bool isActive) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: isActive ? Colors.red : Colors.grey.shade200, width: 2)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isActive ? Colors.black : Colors.grey),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureSubSection(String title, List<String> features) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.grey.shade500)),
        const SizedBox(height: 10),
        ...features.map((f) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 18),
              const SizedBox(width: 10),
              Text(f, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF2D2F3A))),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildRecommendedSection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recommended used cars',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A)),
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSmallCarCard('2014 Renault Duster', 'RXL PETROL', '₹12.09', 'assets/images/recommended_car1.png'),
                const SizedBox(width: 15),
                _buildSmallCarCard('2014 Renault Duster', 'RXL PETROL', '₹12.09', 'assets/images/list_car1.png'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallCarCard(String title, String subtitle, String price, String image) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.asset(image, height: 100, width: 180, fit: BoxFit.cover),
              ),
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.favorite_border, color: Colors.red, size: 20),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildTag('48,000 km'),
                    const SizedBox(width: 4),
                    _buildTag('Petrol'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(price, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(fontSize: 9, color: Colors.grey.shade600, fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildSectionContainer({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A))),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildOutlineButton(String text, {Color? textColor}) {
    return Container(
      width: double.infinity,
      height: 45,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textColor ?? const Color(0xFF2D2F3A)),
        ),
      ),
    );
  }
}
