import 'package:flutter/material.dart';
import 'package:dbzile/utils/translation_service.dart';

class HighlightedFeaturesPage extends StatefulWidget {
  final Map<String, dynamic>? carDetails;
  const HighlightedFeaturesPage({super.key, this.carDetails});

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

  String _getValueName(String key, {String defaultValue = '--'}) {
    if (widget.carDetails == null) return defaultValue;
    for (var group in widget.carDetails!.values) {
      if (group is List) {
        for (var item in group) {
          if (item is Map && item['key'] == key) {
            final valName = (item['value_name'] ?? '').toString().trim();
            if (valName.isNotEmpty) return valName;
            final val = (item['value'] ?? '').toString().trim();
            if (val.isNotEmpty) return val;
            break;
          }
        }
      }
    }
    return defaultValue;
  }

  String _getLabel(String key, String fallbackLabel) {
    if (widget.carDetails == null) return fallbackLabel;
    for (var group in widget.carDetails!.values) {
      if (group is List) {
        for (var item in group) {
          if (item is Map && item['key'] == key) {
            final label = (item['label'] ?? '').toString().trim();
            if (label.isNotEmpty) return label;
            break;
          }
        }
      }
    }
    return fallbackLabel;
  }

  List<List<Map<String, dynamic>>> get categoryData {
    if (widget.carDetails == null || widget.carDetails!.isEmpty) {
      return _categoryData; // fallback mock
    }

    // Engine & Transmission
    final List<Map<String, String>> engineItems = [];
    final engineGroup = widget.carDetails!['engine_transmission'];
    if (engineGroup is List) {
      for (var item in engineGroup) {
        if (item is Map) {
          final label = (item['label'] ?? '').toString().trim();
          final valName = (item['value_name'] ?? '').toString().trim();
          final val = (item['value'] ?? '').toString().trim();
          final displayVal = valName.isNotEmpty
              ? valName
              : (val.isNotEmpty ? val : '--');
          if (label.isNotEmpty) {
            engineItems.add({label: displayVal});
          }
        }
      }
    }

    // Fuel & Performance
    final List<Map<String, String>> fuelItems = [];
    final fuelKeys = [
      'fuel_type',
      'fuel_tank_capacity',
      'emission_norm_compliance',
      'top_speed',
      'acceleration',
      'max_torque',
      'super_charge',
    ];
    for (var key in fuelKeys) {
      final label = _getLabel(key, key.replaceAll('_', ' '));
      final val = _getValueName(key);
      if (val != '--' || label.isNotEmpty) {
        fuelItems.add({label: val});
      }
    }

    // Suspension, Steering & Brakes
    final List<Map<String, String>> suspensionItems = [];
    final suspensionGroup = widget.carDetails!['suspension_brakes'];
    if (suspensionGroup is List) {
      for (var item in suspensionGroup) {
        if (item is Map) {
          final label = (item['label'] ?? '').toString().trim();
          final valName = (item['value_name'] ?? '').toString().trim();
          final val = (item['value'] ?? '').toString().trim();
          final displayVal = valName.isNotEmpty
              ? valName
              : (val.isNotEmpty ? val : '--');
          if (label.isNotEmpty) {
            suspensionItems.add({label: displayVal});
          }
        }
      }
    }

    // Dimensions & Capacity
    final List<Map<String, String>> dimensionItems = [];
    final dimensionKeys = [
      'length',
      'width',
      'height',
      'seating_capacity',
      'ground_clearance_unladen',
      'no_of_doors',
      'wheel_size_rear',
      'wheel_size_front',
    ];
    for (var key in dimensionKeys) {
      final label = _getLabel(key, key.replaceAll('_', ' '));
      final val = _getValueName(key);
      if (val != '--' || label.isNotEmpty) {
        dimensionItems.add({label: val});
      }
    }

    return [
      [
        {'title': 'ENGINE & TRANSMISSION', 'items': engineItems},
      ],
      [
        {'title': 'FUEL & PERFORMANCE', 'items': fuelItems},
      ],
      [
        {'title': 'SUSPENSION, STEERING & BRAKES', 'items': suspensionItems},
      ],
      [
        {'title': 'DIMENSIONS & CAPACITY', 'items': dimensionItems},
      ],
    ];
  }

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
                  Text(
                    'highlighted_features'.t(fallback: 'Highlighted Features'),
                    style: const TextStyle(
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
                  Container(width: 1, color: const Color(0xFFEEEEEE)),
                  // Right content
                  Expanded(child: _buildContent()),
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
                _getCategoryLabel(_categories[index]),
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
    final sections = categoryData[_selectedIndex];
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

  String _getCategoryLabel(String category) {
    if (category == 'Engine &\nTransmission') {
      return 'engine_and_transmission'.t(fallback: category);
    } else if (category == 'Fuel &\nPerformance') {
      return 'fuel_and_performance'.t(fallback: category);
    } else if (category == 'Suspension,\nSteering & Brakes') {
      return 'suspension_steering_and_brakes'.t(fallback: category);
    } else if (category == 'Dimensions &\nCapacity') {
      return 'dimensions_and_capacity'.t(fallback: category);
    }
    return category;
  }

  String _getSectionTitle(String title) {
    final cleanTitle = title.toUpperCase();
    if (cleanTitle == 'ENGINE & TRANSMISSION') {
      return 'engine_and_transmission'.t(fallback: title);
    } else if (cleanTitle == 'FUEL & PERFORMANCE') {
      return 'fuel_and_performance'.t(fallback: title);
    } else if (cleanTitle == 'SUSPENSION, STEERING & BRAKES') {
      return 'suspension_steering_and_brakes'.t(fallback: title);
    } else if (cleanTitle == 'DIMENSIONS & CAPACITY') {
      return 'dimensions_and_capacity'.t(fallback: title);
    }
    return title;
  }

  Widget _buildSpecSection(String title, List<Map<String, String>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getSectionTitle(title),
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
                        label
                            .toLowerCase()
                            .replaceAll(' ', '_')
                            .replaceAll('&', 'and')
                            .replaceAll(',', '')
                            .t(fallback: label),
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
