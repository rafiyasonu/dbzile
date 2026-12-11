import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_details_page.dart';
import 'package:dbzile/utils/translation_service.dart';


class SellCarPage extends StatefulWidget {
  final String categoryKey;

  const SellCarPage({super.key, required this.categoryKey});

  @override
  State<SellCarPage> createState() => _SellCarPageState();
}

class _SellCarPageState extends State<SellCarPage> {
  String? _savedCity;
  String? _savedStateKey;

  String _selectedTab = 'Car Info';
  String _selectedMethod = 'Number Plate';
  String? _selectedBrandName;
  String? _selectedBrandKey;

  List<Map<String, String>> _brands = [];
  bool _isLoadingBrands = false;
  List<Map<String, String>> _models = [];
  bool _isLoadingModels = false;
  String? _selectedModelName;
  String? _selectedModelKey;
  bool _showModelList = false;

  final List<String> _tabs = [
    'Car Info',
    'Details',
    'Specifications',
    'Features',
    'Preview',
  ];

  String _getTabTranslation(String tab) {
    switch (tab) {
      case 'Car Info':
        return 'car_info'.t(fallback: 'Car Info');
      case 'Details':
        return 'details'.t(fallback: 'Details');
      case 'Specifications':
        return 'specifications'.t(fallback: 'Specifications');
      case 'Features':
        return 'features'.t(fallback: 'Features');
      case 'Preview':
        return 'preview'.t(fallback: 'Preview');
      default:
        return tab;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSavedCity();
    _loadSavedStateKey().then((_) => _fetchBrands());
    print('Category Key: ${widget.categoryKey}');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload saved location data whenever the widget's dependencies change (e.g., after returning from login)
    _loadSavedCity();
    _loadSavedStateKey().then((_) => _fetchBrands());
  }

  Future<void> _fetchBrands() async {
    setState(() => _isLoadingBrands = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final city = prefs.getString('selected_city') ?? '';
      final memberDataStr = prefs.getString('member_data');
      String memberId = '1';
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        memberId = memberData['member_id']?.toString() ?? '1';
      }

      // Retrieve saved state key for API call with fallbacks
      var stateKey =
          _savedStateKey ?? prefs.getString('selected_state_key') ?? '';
      // If still empty, try to get from member data
      if (stateKey.isEmpty && memberDataStr != null) {
        try {
          final memberData = jsonDecode(memberDataStr);
          stateKey = memberData['state_key']?.toString() ?? '';
        } catch (_) {}
      }
      print('DEBUG saved stateKey: $stateKey');
      // Ensure a state key is selected before fetching brands
      if (stateKey.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('please_select_city_proceed'.t(fallback: 'Please select a city before proceeding.')),
            backgroundColor: Colors.redAccent,
          ),
        );
        setState(() => _isLoadingBrands = false);
        return;
      }

      final authUser = AuthUser();
      final response = await authUser.callApi(
        method: 'GET',
        api: 'post_ads',
        data: {
          'originatesoft_location': stateKey,
          'member_id': memberId,
          'category_key': widget.categoryKey,
        },
        requireAuth: false,
      );

      // 🔍 DEBUG: Log the full response
      print('🔍 Full API Response: $response');
      print('🔍 Response Status: ${response?['status']}');
      print('🔍 Response Data Type: ${response?['data'].runtimeType}');

      if (response != null && response['status'] == 1) {
        final data = response['data'];
        print('🔍 Data value: $data');
        print('🔍 Data is List? ${data is List}');

        if (data is List) {
          print('🔍 Data length: ${data.length}');
          if (data.isNotEmpty) {
            print('🔍 First item: ${data[0]}');
            print('🔍 First item keys: ${data[0].keys}');
          }

          setState(() {
            _brands = data.map((e) {
              print('🔍 Processing item: $e');
              return {
                'id': e['category_subchild_id'].toString(),
                'key': e['category_subchild_key'].toString(),
                'name': e['category_subchild_name'].toString(),
                'icon': e['category_subchild_icon']?.toString() ?? '',
                if (e['category_id'] != null) 'category_id': e['category_id'].toString(),
              };
            }).toList();
          });

          print('🔍 Final brands count: ${_brands.length}');
        } else {
          print('❌ Data is not a List, it is: ${data.runtimeType}');
        }
      } else {
        print('❌ Response status not 1 or response is null');
      }
    } catch (e, stacktrace) {
      print('❌ Error fetching brands: $e');
      print('❌ Stacktrace: $stacktrace');
    } finally {
      setState(() => _isLoadingBrands = false);
    }
  }

  // Fetch models for selected brand
  Future<void> _fetchModelsForBrand(String brandKey) async {
    setState(() => _isLoadingModels = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final city = prefs.getString('selected_city') ?? '';
      final memberDataStr = prefs.getString('member_data');
      String memberId = '1';
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        memberId = memberData['member_id']?.toString() ?? '1';
      }
      // Use loaded _savedStateKey if prefs missing
      var stateKey =
          _savedStateKey ?? prefs.getString('selected_state_key') ?? '';
      if (stateKey.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('please_select_city_proceed'.t(fallback: 'Please select a city before proceeding.')),
            backgroundColor: Colors.redAccent,
          ),
        );
        setState(() => _isLoadingModels = false);
        return;
      }
      final authUser = AuthUser();
      final response = await authUser.callApi(
        method: 'GET',
        api: 'post_ads',
        data: {
          'originatesoft_location': stateKey,
          'member_id': memberId,
          'category_key': widget.categoryKey,
          'category_subchild_key': brandKey,
        },
        requireAuth: false,
      );
      if (response != null && response['status'] == 1) {
        final data = response['data'];
        if (data is List) {
          setState(() {
            _models = data.map((e) {
              return {
                'id': e['category_sub_subchild_id']?.toString() ?? '',
                'key': e['category_sub_subchild_key']?.toString() ?? '',
                'name': e['category_sub_subchild_name']?.toString() ?? '',
                'icon': e['category_sub_subchild_icon']?.toString() ?? '',
              };
            }).toList();
          });
        }
      }
    } catch (e, stacktrace) {
      print('❌ Error fetching models: $e');
      print('❌ Stacktrace: $stacktrace');
    } finally {
      setState(() => _isLoadingModels = false);
    }
  }

  void _showBrandBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        'select_brand'.t(fallback: 'Select Brand'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D2F3A),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: Colors.grey.shade200),
                Expanded(
                  child: _isLoadingBrands
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFF3B3B),
                          ),
                        )
                      : _brands.isEmpty
                      ? Center(
                          child: Text(
                            'no_brands_found'.t(fallback: 'No brands found'),
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _brands.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            indent: 20,
                            endIndent: 20,
                            color: Colors.grey.shade100,
                          ),
                          itemBuilder: (context, index) {
                            final brand = _brands[index];
                            final isSelected =
                                _selectedBrandKey == brand['key'];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 4,
                              ),
                              title: Text(
                                brand['name']!,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? const Color(0xFF2D2F3A)
                                      : Colors.grey.shade700,
                                ),
                              ),
                              trailing: isSelected
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: Color(0xFFFF3B3B),
                                      size: 20,
                                    )
                                  : null,
                              onTap: () async {
                                setState(() {
                                  _selectedBrandName = brand['name'];
                                  _selectedBrandKey = brand['key'];
                                  _selectedBrandId = brand['id'];
                                  _selectedCategoryId = brand['category_id'];
                                  _selectedModelName = null;
                                  _selectedModelKey = null;
                                  _selectedModelId = null;
                                  _showModelList = false;
                                  _models = [];
                                });
                                Navigator.pop(context);
                                await _fetchModelsForBrand(_selectedBrandKey!);
                                setState(() {
                                  _showModelList = true;
                                });
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String? _selectedBrandId;
  String? _selectedModelId;
  String? _selectedCategoryId;

  // Method to handle continue button press
  void _handleContinue() {
    if (_selectedMethod == 'Number Plate') {
      // Number Plate feature is not implemented yet
      // Show a message and don't navigate anywhere
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'number_plate_coming_soon'.t(fallback: 'Number plate feature coming soon! Please use Brand & Model selection.'),
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    } else {
      // Brand & Model selection validation
      if (_selectedBrandKey == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('please_select_car_brand'.t(fallback: 'Please select a car brand')),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (_selectedModelKey == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('please_select_car_model'.t(fallback: 'Please select a car model')),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final selectedBrand = _brands.firstWhere(
        (b) => b['key'] == _selectedBrandKey,
        orElse: () => {},
      );
      final selectedModel = _models.firstWhere(
        (m) => m['key'] == _selectedModelKey,
        orElse: () => {},
      );

      // Proceed to next page with brand/model data
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SellCarDetailsPage(
            categoryKey: widget.categoryKey,
            selectedBrandKey: _selectedBrandKey,
            selectedModelKey: _selectedModelKey,
            categoryId: _selectedCategoryId ?? selectedBrand['category_id'],
            selectedBrandId: _selectedBrandId ?? selectedBrand['id'],
            selectedModelId: _selectedModelId ?? selectedModel['id'],
          ),
        ),
      );
    }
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
                    Text(
                      'which_car_are_you_selling'.t(fallback: 'Which car are you selling?'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'enter_plate_or_brand_desc'.t(fallback: 'Enter number plate or select brand'),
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
                          ? 'enter_plate_number'.t(fallback: 'Enter your car plate Number')
                          : 'select_car_brand'.t(fallback: 'Select your car brand'),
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
          Text(
            'sell_your_car'.t(fallback: 'Sell Your Car'),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: Colors.black87, size: 20),
              const SizedBox(width: 1),
              Text(
                _savedCity ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _loadSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    // Try to get the city directly from SharedPreferences
    var city = prefs.getString('selected_city');
    // If not available, attempt to extract it from stored member data
    if (city == null || city.isEmpty) {
      final memberDataStr = prefs.getString('member_data');
      if (memberDataStr != null) {
        try {
          final memberData = jsonDecode(memberDataStr);
          // Check possible keys for city information
          city =
              memberData['city']?.toString() ??
              memberData['selected_city']?.toString();
        } catch (e) {
          // ignore parsing errors – fallback to empty string
        }
      }
    }
    setState(() {
      _savedCity = city;
    });
  }

  Future<void> _loadSavedStateKey() async {
    final prefs = await SharedPreferences.getInstance();
    // Try to get state key directly
    var stateKey = prefs.getString('selected_state_key');
    // Fallback to member_data if not present
    if (stateKey == null || stateKey.isEmpty) {
      final memberDataStr = prefs.getString('member_data');
      if (memberDataStr != null) {
        try {
          final memberData = jsonDecode(memberDataStr);
          stateKey =
              memberData['state_key']?.toString() ??
              memberData['selected_state_key']?.toString();
        } catch (e) {
          // ignore parsing errors
        }
      }
    }
    setState(() {
      _savedStateKey = stateKey;
    });
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'step_1_of_4'.t(fallback: 'Step 1 of 4'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'car_info'.t(fallback: 'Car Info'),
              style: const TextStyle(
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
              _getTabTranslation(tab),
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
                    'number_plate'.t(fallback: 'Number Plate'),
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
                    'brand_and_model'.t(fallback: 'Brand & Model'),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Select Brand field
        GestureDetector(
          onTap: _showBrandBottomSheet,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedBrandName ?? 'select_brand'.t(fallback: 'Select Brand'),
                    style: TextStyle(
                      color: _selectedBrandName == null
                          ? Colors.grey.shade500
                          : const Color(0xFF2D2F3A),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_isLoadingBrands)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.grey.shade400,
                    ),
                  )
                else
                  Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade500),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        // Popular brand label
        Text(
          _showModelList
              ? '${'popular'.t(fallback: 'Popular')} $_selectedBrandName ${'models'.t(fallback: 'Models')}'
              : 'popular_brands'.t(fallback: 'Popular Brands'),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 14),
        // Brand / Model grid handling
        if (!_showModelList) ...[
          // Brand UI
          if (_isLoadingBrands)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: Color(0xFFFF3B3B)),
              ),
            )
          else if (_brands.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'no_brands_available'.t(fallback: 'No brands available'),
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _brands.map((brand) {
                final isSelected = _selectedBrandKey == brand['key'];
                return GestureDetector(
                  onTap: () async {
                    setState(() {
                      _selectedBrandName = brand['name'];
                      _selectedBrandKey = brand['key'];
                      _selectedBrandId = brand['id'];
                      _selectedCategoryId = brand['category_id'];
                      _selectedModelName = null;
                      _selectedModelKey = null;
                      _selectedModelId = null;
                      _showModelList = false;
                      _models = [];
                    });
                    await _fetchModelsForBrand(_selectedBrandKey!);
                    setState(() {
                      _showModelList = true;
                    });
                  },
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 50) / 3,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey.shade200,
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
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.blue.shade50
                                : Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              brand['name']!.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          brand['name']!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? const Color(0xFF2D2F3A)
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ] else ...[
          // Model UI
          if (_isLoadingModels)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: Color(0xFFFF3B3B)),
              ),
            )
          else if (_models.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'no_models_available'.t(fallback: 'No models available'),
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _models.map((model) {
                final isSelected = _selectedModelKey == model['key'];
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedModelName = model['name'];
                    _selectedModelKey = model['key'];
                    _selectedModelId = model['id'];
                  }),
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 50) / 3,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey.shade200,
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
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.blue.shade50
                                : Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              model['name']!.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          model['name']!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? const Color(0xFF2D2F3A)
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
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
            child: Center(
              child: Text(
                'ind'.t(fallback: 'IND'),
                style: const TextStyle(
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
                  hintText: 'plate_number_eg'.t(fallback: '(e.g. AB 12 XY 1234)'),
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
                        'john_doe'.t(fallback: 'John Doe'),
                        'name'.t(fallback: 'NAME'),
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        Icons.av_timer_outlined,
                        'wb_21'.t(fallback: 'WB-21'),
                        'rto_code'.t(fallback: 'RTO CODE'),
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
                        'maruti'.t(fallback: 'Maruti'),
                        'brand'.t(fallback: 'BRAND'),
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        Icons.directions_car_outlined,
                        'swift_zxi'.t(fallback: 'Swift ZXi'),
                        'model'.t(fallback: 'MODEL'),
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
                        '2022'.t(fallback: '2022'),
                        'year'.t(fallback: 'YEAR'),
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        Icons.local_gas_station_outlined,
                        'petrol'.t(fallback: 'Petrol'),
                        'fuel_type'.t(fallback: 'FUEL TYPE'),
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
    final bool isModelSelected = _selectedModelKey != null;
    final bool isBrandAndModelMethod = _selectedMethod != 'Number Plate';
    final bool isContinueEnabled = !isBrandAndModelMethod || isModelSelected;

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 28),
      decoration: const BoxDecoration(color: Colors.white),
      child: GestureDetector(
        onTap: isContinueEnabled ? _handleContinue : null,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: isContinueEnabled ? null : Colors.grey.shade300,
            gradient: isContinueEnabled
                ? const LinearGradient(
                    colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
          ),
          child: Center(
            child: Text(
              'continue_btn'.t(fallback: 'Continue'),
              style: TextStyle(
                color: isContinueEnabled ? Colors.white : Colors.grey.shade600,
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
