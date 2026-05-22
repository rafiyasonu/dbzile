import 'package:flutter/material.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_details_page.dart';

class SellCarPage extends StatefulWidget {
  final String categoryKey;

  const SellCarPage({super.key, required this.categoryKey});

  @override
  State<SellCarPage> createState() => _SellCarPageState();
}

class _SellCarPageState extends State<SellCarPage> {
  String _selectedTab = 'Car Info';
  String _selectedMethod = 'Number Plate';
  String? _selectedBrand;
  String? _selectedModel;

  final List<String> _tabs = [
    'Car Info',
    'Details',
    'Features',
    'Specifications',
  ];

  final List<Map<String, String>> _popularBrands = [
    {'name': 'TATA', 'image': 'assets/images/tata.png'},
    {'name': 'Hyundai', 'image': 'assets/images/hyundai.png'},
    {'name': 'Maruti Suzuki', 'image': 'assets/images/Maruti Suzuki.png'},
    {'name': 'Honda', 'image': 'assets/images/honda.png'},
    {'name': 'Renault', 'image': 'assets/images/Renault.png'},
    {'name': 'Mahindra', 'image': 'assets/images/mahindra.png'},
    {'name': 'Ford', 'image': 'assets/images/ford.png'},
    {'name': 'Volkswagen', 'image': 'assets/images/Volkswagen.png'},
    {'name': 'KIA', 'image': 'assets/images/kia.png'},
  ];

  final Map<String, Map<String, dynamic>> _brandModels = {
    'TATA': {
      'popular': [
        {'name': 'Tiago', 'image': 'assets/images/grandi10.png'},
        {'name': 'Nexon', 'image': 'assets/images/elitei20.png'},
        {'name': 'Punch', 'image': 'assets/images/venue.png'},
        {'name': 'Harrier', 'image': 'assets/images/creta.png'},
      ],
      'other': ['Altroz', 'Safari', 'Tigor', 'Bolt', 'Zest', 'Indica'],
    },
    'Hyundai': {
      'popular': [
        {'name': 'Tiago', 'image': 'assets/images/grandi10.png'},
        {'name': 'Nexon', 'image': 'assets/images/elitei20.png'},
        {'name': 'Punch', 'image': 'assets/images/venue.png'},
        {'name': 'Harrier', 'image': 'assets/images/creta.png'},
      ],
      'other': [
        'Elantra',
        'Eon',
        'Grand i10 Nios',
        'i20 Active',
        'New Santro 1.1',
        'Santro',
      ],
    },
    'Maruti Suzuki': {
      'popular': [
        {'name': 'Tiago', 'image': 'assets/images/grandi10.png'},
        {'name': 'Nexon', 'image': 'assets/images/elitei20.png'},
        {'name': 'Punch', 'image': 'assets/images/venue.png'},
        {'name': 'Harrier', 'image': 'assets/images/creta.png'},
      ],
      'other': ['Celerio', 'WagonR', 'Dzire', 'Ignis', 'Ertiga', 'S-Presso'],
    },
    'Honda': {
      'popular': [
        {'name': 'Tiago', 'image': 'assets/images/grandi10.png'},
        {'name': 'Nexon', 'image': 'assets/images/elitei20.png'},
        {'name': 'Punch', 'image': 'assets/images/venue.png'},
        {'name': 'Harrier', 'image': 'assets/images/creta.png'},
      ],
      'other': ['Civic', 'CR-V', 'Amaze', 'City ZX', 'BR-V', 'Accord'],
    },
  };

  @override
  void initState() {
    super.initState();
    print('Category Key: ${widget.categoryKey}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    _buildProgressIndicator(),
                    const SizedBox(height: 20),
                    _buildTabs(),
                    const SizedBox(height: 25),
                    const Text(
                      'Which car are you selling?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter number plate or select brand',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildMethodToggle(),
                    const SizedBox(height: 20),
                    Text(
                      _selectedMethod == 'Number Plate'
                          ? 'Enter your car plate Number'
                          : 'Select your car brand',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_selectedMethod == 'Number Plate') ...[
                      _buildPlateNumberInput(),
                      const SizedBox(height: 25),
                      _buildCarPreviewCard(),
                      const SizedBox(height: 30),
                    ] else ...[
                      _buildBrandSelection(),
                      const SizedBox(height: 30),
                    ],
                  ],
                ),
              ),
            ),
            _buildBottomSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 229, 229, 229),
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
            'Sell Your Car',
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

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step 1 of 4',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade600,
              ),
            ),
            const Text(
              'Car Info',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFF4B2B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEBEBEB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              height: 4,
              width: MediaQuery.of(context).size.width * 0.25,
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626), // Solid red for the active part
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _tabs.map((tab) {
          final isSelected = _selectedTab == tab;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = tab),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? null : Colors.white,
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      )
                    : null,
                borderRadius: BorderRadius.circular(20),
                border: isSelected
                    ? null
                    : Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMethodToggle() {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFEFECE9), // matches the light grey background
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedMethod = 'Number Plate'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedMethod == 'Number Plate'
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _selectedMethod == 'Number Plate'
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    'Number Plate',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: _selectedMethod == 'Number Plate'
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: _selectedMethod == 'Number Plate'
                          ? const Color(0xFF2D2F3A)
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedMethod = 'Brand & Model'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedMethod == 'Brand & Model'
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _selectedMethod == 'Brand & Model'
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    'Brand & Model',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: _selectedMethod == 'Brand & Model'
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: _selectedMethod == 'Brand & Model'
                          ? const Color(0xFF2D2F3A)
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandSelection() {
    final modelData =
        _selectedBrand != null && _brandModels.containsKey(_selectedBrand!)
        ? _brandModels[_selectedBrand!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            if (_selectedBrand != null) {
              setState(() {
                _selectedBrand = null;
                _selectedModel = null;
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedBrand ?? 'Select Brand',
                    style: TextStyle(
                      color: _selectedBrand == null
                          ? Colors.grey.shade500
                          : const Color(0xFF2D2F3A),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade500),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (_selectedBrand == null) ...[
          Text(
            'POPULAR BRAND',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _popularBrands.map((brand) {
              final isSelected = _selectedBrand == brand['name'];
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedBrand = brand['name'];
                  _selectedModel = null;
                }),
                child: Container(
                  width: (MediaQuery.of(context).size.width - 50) / 3,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF3B3B)
                          : Colors.grey.shade200,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 14,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (brand['image']!.isNotEmpty)
                        Image.asset(
                          brand['image']!,
                          height: 32,
                          fit: BoxFit.contain,
                        )
                      else
                        Center(
                          child: Text(
                            brand['name']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D2F3A),
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Text(
                        brand['name']!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ] else ...[
          Text(
            'POPULAR ${_selectedBrand!.toUpperCase()} MODELS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.4,
            children:
                (modelData?['popular'] as List<Map<String, String>>?)?.map((
                  model,
                ) {
                  final isSelected = _selectedModel == model['name'];
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedModel = model['name'];
                    }),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFFF3B3B)
                              : Colors.grey.shade200,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            model['image']!,
                            height: 55,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            model['name']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D2F3A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList() ??
                [],
          ),
          const SizedBox(height: 0),
          Text(
            'OTHER MODELS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children:
                (modelData?['other'] as List<String>?)?.map((model) {
                  final isSelected = _selectedModel == model;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedModel = model;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFFF2F0)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFFF3B3B)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Text(
                        model,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? const Color(0xFF2D2F3A)
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  );
                }).toList() ??
                [],
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildPlateNumberInput() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            decoration: const BoxDecoration(
              color: Color(0xFFFF3333), // Red IND box
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(9),
                bottomLeft: Radius.circular(9),
              ),
            ),
            child: const Center(
              child: Text(
                'IND',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: TextField(
                decoration: InputDecoration(
                  hintText: '(e.g. AB 12 XY 1234)',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                textCapitalization: TextCapitalization.characters,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarPreviewCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Simulated gradient background behind car image
          Container(
            height: 180,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFF9E5),
                  Color(0xFFE5F0FF),
                  Color(0xFFFFF0F5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Image.asset(
                'assets/images/location_car.png', // Assuming a car image like the Tucson is available, using banner_car for now
                height: 130,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailItem(
                        Icons.person_outline,
                        'John Doe',
                        'NAME',
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        Icons.av_timer_outlined,
                        'WB-21',
                        'RTO CODE',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailItem(
                        Icons.verified_outlined,
                        'Maruti',
                        'BRAND',
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        Icons.directions_car_outlined,
                        'Swift ZXi',
                        'MODEL',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailItem(
                        Icons.calendar_today_outlined,
                        '2022',
                        'YEAR',
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        Icons.local_gas_station_outlined,
                        'Petrol',
                        'FUEL TYPE',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String value, String label) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Icon(icon, color: Colors.grey.shade600, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D2F3A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 28),
      decoration: const BoxDecoration(color: Colors.white),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SellCarDetailsPage()),
          );
        },
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: const Center(
            child: Text(
              'Continue',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
