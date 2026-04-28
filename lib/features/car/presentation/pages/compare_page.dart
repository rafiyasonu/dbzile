import 'package:flutter/material.dart';

class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildVSSection(),
                    _buildCarDetailsRow(),
                    const SizedBox(height: 25),
                    _buildInfoSections(),
                    const SizedBox(height: 30),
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
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
            ),
          ),
          const SizedBox(width: 15),
          const Text(
            'Compare',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVSSection() {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/recommended_car1.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/recommended_car2.png'), // Using exterior as placeholder for dark car
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Container(
            width: 45,
            height: 45,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'Vs',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarDetailsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KIA',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.black),
                ),
                const SizedBox(height: 4),
                const Text(
                  '2017 Tata Tiago 1.2 Revotron',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF2D2F3A)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Petrol',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                const Text(
                  '₹3.55 Lakh',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'KIA',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.black),
                ),
                const SizedBox(height: 4),
                const Text(
                  '2017 Tata Tiago 1.2 Revotron',
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF2D2F3A)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Petrol',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                const Text(
                  '₹3.55 Lakh',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSections() {
    return Column(
      children: [
        _buildSectionCard(
          'Basic Information',
          isExpanded: true,
          content: Column(
            children: [
              _buildDataRow('4969 Cc', 'Displace', '4969 Cc'),
              _buildDivider(),
              _buildDataRow('2016', 'Reg. Year', '2017'),
              _buildDivider(),
              _buildDataRow('4969 Cc', 'Displace', '4969 Cc'),
              _buildDivider(),
              _buildDataRow('4969 Cc', 'Displace', '4969 Cc'),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _buildSectionCard('Features', isExpanded: false),
        const SizedBox(height: 15),
        _buildSectionCard('Specifications', isExpanded: false),
      ],
    );
  }

  Widget _buildSectionCard(String title, {required bool isExpanded, Widget? content}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
                Icon(
                  isExpanded ? Icons.remove : Icons.add,
                  size: 20,
                  color: const Color(0xFF2D2F3A),
                ),
              ],
            ),
          ),
          if (isExpanded && content != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: content,
            ),
        ],
      ),
    );
  }

  Widget _buildDataRow(String left, String label, String right) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              left,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A)),
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade400),
          ),
          Expanded(
            child: Text(
              right,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF2D2F3A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, color: Colors.grey.shade100);
  }
}
