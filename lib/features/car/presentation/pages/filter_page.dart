import 'package:flutter/material.dart';

class FilterPage extends StatefulWidget {
  final int? initialCategoryIndex;
  const FilterPage({super.key, this.initialCategoryIndex});

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late int _selectedCategoryIndex;

  @override
  void initState() {
    super.initState();
    _selectedCategoryIndex = widget.initialCategoryIndex ?? 0;
  }
  double _minPrice = 50000;
  double _maxPrice = 7000000;
  final double _absMin = 50000;
  final double _absMax = 10000000;

  final List<String> _categories = [
    'Price Range',
    'Brand + Model',
    'Model Year',
    'Kilometer Driven',
    'Fuel Type',
    'Transmission',
    'Color',
  ];

  // State for selections
  final Map<String, Set<String>> _selections = {
    'Brand + Model': {},
    'Model Year': {},
    'Kilometer Driven': {},
    'Fuel Type': {},
    'Transmission': {},
    'Color': {},
  };

  final Map<String, List<String>> _dummyOptions = {
    'Brand + Model': ['Maruti Suzuki', 'Hyundai', 'Tata', 'Honda', 'Mahindra', 'Toyota', 'Kia', 'Skoda'],
    'Model Year': ['2024', '2023', '2022', '2021', '2020', '2019', '2018', '2017'],
    'Kilometer Driven': ['0 - 10,000', '10,000 - 30,000', '30,000 - 50,000', '50,000 - 75,000', '75,000+'],
    'Fuel Type': ['Petrol', 'Diesel', 'CNG', 'Electric', 'Hybrid'],
    'Transmission': ['Manual', 'Automatic'],
    'Color': ['White', 'Black', 'Silver', 'Gray', 'Red', 'Blue', 'Brown'],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Divider(height: 1, color: Colors.grey.shade200),
            Expanded(
              child: Row(
                children: [
                  _buildSidebar(),
                  Expanded(
                    child: _buildContent(),
                  ),
                ],
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFF0F0F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
            ),
          ),
          const SizedBox(width: 15),
          const Text(
            'Filter',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {
              setState(() {
                for (var key in _selections.keys) {
                  _selections[key]!.clear();
                }
                _minPrice = _absMin;
                _maxPrice = _absMax;
              });
            },
            child: const Text(
              'CLEAR ALL',
              style: TextStyle(
                color: Color(0xFFA68D85),
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 130,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: Colors.grey.shade200)),
      ),
      child: ListView.builder(
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategoryIndex = index),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFFF5F1) : Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade100),
                ),
              ),
              child: Text(
                _categories[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                  color: isSelected ? const Color(0xFF2D2F3A) : const Color(0xFF2D2F3A).withOpacity(0.8),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    String category = _categories[_selectedCategoryIndex];
    if (category == 'Price Range') {
      return _buildPriceRangeContent();
    } else if (category == 'Color') {
      return _buildColorContent();
    } else {
      return _buildListContent(category);
    }
  }

  Widget _buildListContent(String category) {
    List<String> options = _dummyOptions[category]!;
    Set<String> currentSelection = _selections[category]!;

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: options.length,
      itemBuilder: (context, index) {
        String option = options[index];
        bool isSelected = currentSelection.contains(option);

        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                currentSelection.remove(option);
              } else {
                currentSelection.add(option);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFF4B2B) : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFFF4B2B) : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(width: 15),
                Text(
                  option,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF2D2F3A) : const Color(0xFF2D2F3A).withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildColorContent() {
    List<String> options = _dummyOptions['Color']!;
    Set<String> currentSelection = _selections['Color']!;

    final Map<String, Color> colorMap = {
      'White': Colors.white,
      'Black': Colors.black,
      'Silver': const Color(0xFFC0C0C0),
      'Gray': Colors.grey,
      'Red': Colors.red,
      'Blue': Colors.blue,
      'Brown': Colors.brown,
    };

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: options.length,
      itemBuilder: (context, index) {
        String colorName = options[index];
        bool isSelected = currentSelection.contains(colorName);
        Color colorValue = colorMap[colorName]!;

        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                currentSelection.remove(colorName);
              } else {
                currentSelection.add(colorName);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFF4B2B) : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFFF4B2B) : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(width: 15),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: colorValue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  colorName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF2D2F3A) : const Color(0xFF2D2F3A).withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriceRangeContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double trackHeight = constraints.maxHeight - 100;
        double minPos = (_minPrice - _absMin) / (_absMax - _absMin) * trackHeight;
        double maxPos = (_maxPrice - _absMin) / (_absMax - _absMin) * trackHeight;

        return Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Price Range',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₹${_minPrice.toInt()}–₹${_maxPrice.toInt()}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D2F3A),
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 80, 
                      top: 10,
                      height: maxPos + 8,
                      child: Container(
                        width: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF4B2B),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Positioned(
                      top: maxPos,
                      left: 0,
                      right: -10,
                      child: GestureDetector(
                        onVerticalDragUpdate: (details) {
                          setState(() {
                            double newPos = maxPos + details.delta.dy;
                            double newVal = _absMin + (newPos / trackHeight) * (_absMax - _absMin);
                            _maxPrice = newVal.clamp(_minPrice + 10000, _absMax);
                          });
                        },
                        child: _buildHandle('Maximum', '₹${_maxPrice.toInt()}'),
                      ),
                    ),
                    Positioned(
                      top: minPos,
                      left: 0,
                      right: -10,
                      child: GestureDetector(
                        onVerticalDragUpdate: (details) {
                          setState(() {
                            double newPos = minPos + details.delta.dy;
                            double newVal = _absMin + (newPos / trackHeight) * (_absMax - _absMin);
                            _minPrice = newVal.clamp(_absMin, _maxPrice - 10000);
                          });
                        },
                        child: _buildHandle('Minimum', '₹${_minPrice.toInt()}'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHandle(String label, String price) {
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D2F3A),
            ),
          ),
        ),
        const SizedBox(width: 5),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: const Color(0xFFFF4B2B),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
        const SizedBox(width: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF2D2B2A),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            price,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            colors: [Color(0xFFFF4B2B), Color(0xFFFF8E3F)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: const Center(
          child: Text(
            'Apply',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
