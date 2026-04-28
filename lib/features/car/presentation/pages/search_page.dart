import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Column(
        children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('Trending Now'),
                    const SizedBox(height: 10),
                    _buildTrendingChips(),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Popular Brands'),
                    const SizedBox(height: 10),
                    _buildPopularBrands(),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Price Range'),
                    const SizedBox(height: 10),
                    _buildPriceChips(),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(15, topPadding + 10, 15, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: EdgeInsets.zero,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search cars..',
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 24),
                prefixIconConstraints: const BoxConstraints(minWidth: 40),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D2F3A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: Color(0xFF2D2F3A),
        ),
      ),
    );
  }

  Widget _buildTrendingChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          _buildChip('Car Name', hasIcon: true),
          _buildChip('Car Name', hasIcon: true),
          _buildChip('Car Name', hasIcon: true),
        ],
      ),
    );
  }

  Widget _buildPopularBrands() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          _buildBrandCard('assets/images/Maruti Suzuki.png'),
          _buildBrandCard('assets/images/hyundai.png'),
          _buildBrandCard('assets/images/tata.png'),
          _buildBrandCard('assets/images/honda.png'),
        ],
      ),
    );
  }

  Widget _buildPriceChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          _buildChip('Cars under 2 lakhs'),
          _buildChip('Cars under 3 lakhs'),
          _buildChip('Cars under 5 lakhs'),
        ],
      ),
    );
  }

  Widget _buildChip(String label, {bool hasIcon = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Color(0xFFF2F2F2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (hasIcon) ...[
            const SizedBox(width: 8),
            const Icon(Icons.trending_up, color: Colors.grey, size: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildBrandCard(String image) {
    return Container(
      width: 100,
      height: 70,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Image.asset(image, fit: BoxFit.contain),
    );
  }
}
