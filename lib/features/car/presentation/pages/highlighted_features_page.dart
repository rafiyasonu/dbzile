import 'package:flutter/material.dart';

class HighlightedFeaturesPage extends StatefulWidget {
  const HighlightedFeaturesPage({super.key});

  @override
  State<HighlightedFeaturesPage> createState() =>
      _HighlightedFeaturesPageState();
}

class _HighlightedFeaturesPageState extends State<HighlightedFeaturesPage> {
  int _selectedIndex = 0;

  final List<String> _categories = [
    'Engine &\nTransmission',
    'Fuel &\nPerformance',
    'Suspension,\nSteering & Brakes',
    'Dimensions &\nCapacity',
  ];

  final List<List<Map<String, dynamic>>> _categoryData = [
    // Engine & Transmission
    [
      {
        'title': 'ENGINE & TRANSMISSION',
        'items': [
          {'Turbo Charger': 'Yes'},
          {'Valve Configure': '--'},
          {'Turbo Charger': 'Yes'},
          {'Valve Configure': '--'},
        ],
      },
      {
        'title': 'ENGINE & TRANSMISSION',
        'items': [
          {'Turbo Charger': 'Yes'},
          {'Valve Configure': '--'},
          {'Turbo Charger': 'Yes'},
          {'Valve Configure': '--'},
        ],
      },
      {
        'title': 'ENGINE & TRANSMISSION',
        'items': [
          {'Turbo Charger': 'Yes'},
          {'Valve Configure': '--'},
          {'Turbo Charger': 'Yes'},
          {'Valve Configure': '--'},
        ],
      },
    ],
    // Fuel & Performance
    [
      {
        'title': 'FUEL & PERFORMANCE',
        'items': [
          {'Emission Nor': '--'},
          {'Fuel Tank Capacity': '--'},
          {'Mileage (City)': '14.5 kmpl'},
          {'Mileage (Highway)': '18.2 kmpl'},
        ],
      },
      {
        'title': 'FUEL & PERFORMANCE',
        'items': [
          {'Top Speed': '165 kmph'},
          {'Acceleration': '13.5 sec'},
          {'Max Power': '84.48 bhp'},
          {'Max Torque': '114 Nm'},
        ],
      },
    ],
    // Suspension, Steering & Brakes
    [
      {
        'title': 'SUSPENSION, STEERING & BRAKES',
        'items': [
          {'Rear Brake Type': 'Executive/Director'},
          {'Valve Configure': '--'},
          {'Front Suspension': 'MacPherson Strut'},
          {'Rear Suspension': 'Semi Independent'},
        ],
      },
      {
        'title': 'SUSPENSION, STEERING & BRAKES',
        'items': [
          {'Steering Type': 'Power (EPS)'},
          {'Turning Radius': '5.0 m'},
          {'Front Brake Type': 'Disc'},
          {'Rear Brake Type': 'Drum'},
        ],
      },
    ],
    // Dimensions & Capacity
    [
      {
        'title': 'DIMENSIONS & CAPACITY',
        'items': [
          {'Emission Nor': '--'},
          {'Fuel Tank Capacity': '--'},
          {'Length': '3746 mm'},
          {'Width': '1647 mm'},
        ],
      },
      {
        'title': 'DIMENSIONS & CAPACITY',
        'items': [
          {'Height': '1535 mm'},
          {'Wheelbase': '2400 mm'},
          {'Boot Space': '242 litres'},
          {'Seating Capacity': '5'},
        ],
      },
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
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
                  const Text(
                    'Highlighted Features',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            // Body
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left sidebar
                  _buildSidebar(),
                  // Vertical divider
                  Container(
                    width: 1,
                    color: const Color(0xFFEEEEEE),
                  ),
                  // Right content
                  Expanded(
                    child: _buildContent(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return SizedBox(
      width: 130,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedIndex = index);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFFF3EC)
                    : Colors.transparent,
                border: Border(
                  left: BorderSide(
                    color: isSelected
                        ? const Color(0xFFE8734A)
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                _categories[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? const Color(0xFF2D2F3A)
                      : Colors.grey.shade600,
                  height: 1.3,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    final sections = _categoryData[_selectedIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: sections.map((section) {
          return _buildSpecSection(
            section['title'] as String,
            (section['items'] as List<Map<String, String>>),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSpecSection(String title, List<Map<String, String>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D2F3A),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 15),
        ...items.map((item) {
          final label = item.keys.first;
          final value = item.values.first;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2D2F3A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 10),
      ],
    );
  }
}
