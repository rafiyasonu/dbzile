import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/utils/translation_service.dart';

class FilterPage extends StatefulWidget {
  final int? initialCategoryIndex;
  const FilterPage({super.key, this.initialCategoryIndex});

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late int _selectedCategoryIndex;
  List<Map<String, String>> _dynamicBrands = [];
  List<Map<String, String>> _dynamicModels = [];
  bool _isLoadingBrands = false;
  bool _isLoadingModels = false;
  Map<String, dynamic> _fieldOptions = {};
  bool _isLoadingFieldOptions = false;
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;

  Future<void> _fetchFieldOptions(String brandKey, String modelKey) async {
    setState(() {
      _isLoadingFieldOptions = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberDataStr = prefs.getString('member_data');
      String memberId = '1';
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        memberId = memberData['member_id']?.toString() ?? '1';
      }
      var stateKey = prefs.getString('selected_state_key') ?? '';
      if (stateKey.isEmpty && memberDataStr != null) {
        try {
          final memberData = jsonDecode(memberDataStr);
          stateKey = memberData['state_key']?.toString() ?? '';
        } catch (_) {}
      }

      final authUser = AuthUser();
      final response = await authUser.callApi(
        method: 'GET',
        api: 'post_ads',
        data: {
          'originatesoft_location': stateKey,
          'member_id': memberId,
          'category_key': 'used-car',
          'category_subchild_key': brandKey,
          'category_sub_subchild_key': modelKey,
        },
        requireAuth: false,
      );

      if (response != null && response['status'] == 1) {
        final data = response['data'];
        final Map<String, dynamic> extractedFieldOptions = {};

        if (data != null && data is Map && data['field_options'] is Map) {
          extractedFieldOptions.addAll(
            Map<String, dynamic>.from(data['field_options']),
          );
        }

        if (data != null && data is Map && data['static_field'] is List) {
          final List<dynamic> steps = data['static_field'];
          for (var step in steps) {
            if (step is Map && step['fields'] is List) {
              for (var field in step['fields']) {
                if (field is Map) {
                  final String? name = field['name']?.toString();
                  if (name != null) {
                    extractedFieldOptions[name] = field;
                    if (name.contains('[') && name.contains(']')) {
                      final shortName = name.substring(
                        name.indexOf('[') + 1,
                        name.indexOf(']'),
                      );
                      extractedFieldOptions[shortName] = field;
                    }
                  }
                }
              }
            }
          }
        }

        setState(() {
          _fieldOptions = extractedFieldOptions;
        });
      }
    } catch (e) {
      debugPrint('Error fetching field options: $e');
    } finally {
      setState(() => _isLoadingFieldOptions = false);
    }
  }

  Future<void> _fetchInitialFieldOptions(String brandKey) async {
    setState(() {
      _isLoadingFieldOptions = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberDataStr = prefs.getString('member_data');
      String memberId = '1';
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        memberId = memberData['member_id']?.toString() ?? '1';
      }
      var stateKey = prefs.getString('selected_state_key') ?? '';
      if (stateKey.isEmpty && memberDataStr != null) {
        try {
          final memberData = jsonDecode(memberDataStr);
          stateKey = memberData['state_key']?.toString() ?? '';
        } catch (_) {}
      }

      final authUser = AuthUser();
      final response = await authUser.callApi(
        method: 'GET',
        api: 'post_ads',
        data: {
          'originatesoft_location': stateKey,
          'member_id': memberId,
          'category_key': 'used-car',
          'category_subchild_key': brandKey,
        },
        requireAuth: false,
      );

      String modelKey = '';
      if (response != null && response['status'] == 1) {
        final data = response['data'];
        if (data is List && data.isNotEmpty) {
          modelKey = data.first['category_sub_subchild_key']?.toString() ?? '';
        }
      }

      await _fetchFieldOptions(brandKey, modelKey);
    } catch (e) {
      debugPrint('Error fetching initial field options: $e');
      setState(() => _isLoadingFieldOptions = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedCategoryIndex = widget.initialCategoryIndex ?? 0;
    _minPriceController = TextEditingController(
      text: _minPrice.toInt().toString(),
    );
    _maxPriceController = TextEditingController(
      text: _maxPrice.toInt().toString(),
    );
    _fetchBrands();
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  Future<void> _fetchBrands() async {
    setState(() => _isLoadingBrands = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberDataStr = prefs.getString('member_data');
      String memberId = '1';
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        memberId = memberData['member_id']?.toString() ?? '1';
      }
      var stateKey = prefs.getString('selected_state_key') ?? '';
      if (stateKey.isEmpty && memberDataStr != null) {
        try {
          final memberData = jsonDecode(memberDataStr);
          stateKey = memberData['state_key']?.toString() ?? '';
        } catch (_) {}
      }

      final authUser = AuthUser();
      final response = await authUser.callApi(
        method: 'GET',
        api: 'post_ads',
        data: {
          'originatesoft_location': stateKey,
          'member_id': memberId,
          'category_key': 'used-car',
        },
        requireAuth: false,
      );

      if (response != null && response['status'] == 1) {
        final data = response['data'];
        if (data is List) {
          setState(() {
            _dynamicBrands = data.map<Map<String, String>>((e) {
              return {
                'id': e['category_subchild_id'].toString(),
                'key': e['category_subchild_key'].toString(),
                'name': e['category_subchild_name'].toString(),
                'icon': e['category_subchild_icon']?.toString() ?? '',
              };
            }).toList();
          });

          if (_dynamicBrands.isNotEmpty) {
            final firstBrandKey = _dynamicBrands.first['key']!;
            await _fetchInitialFieldOptions(firstBrandKey);
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching brands for filter: $e');
    } finally {
      setState(() => _isLoadingBrands = false);
    }
  }

  Future<void> _fetchModelsForBrand(String brandKey) async {
    setState(() {
      _isLoadingModels = true;
      _dynamicModels.clear();
      _selections['Model']!.clear();
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberDataStr = prefs.getString('member_data');
      String memberId = '1';
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        memberId = memberData['member_id']?.toString() ?? '1';
      }
      var stateKey = prefs.getString('selected_state_key') ?? '';
      if (stateKey.isEmpty && memberDataStr != null) {
        try {
          final memberData = jsonDecode(memberDataStr);
          stateKey = memberData['state_key']?.toString() ?? '';
        } catch (_) {}
      }

      final authUser = AuthUser();
      final response = await authUser.callApi(
        method: 'GET',
        api: 'post_ads',
        data: {
          'originatesoft_location': stateKey,
          'member_id': memberId,
          'category_key': 'used-car',
          'category_subchild_key': brandKey,
        },
        requireAuth: false,
      );

      if (response != null && response['status'] == 1) {
        final data = response['data'];
        if (data is List) {
          setState(() {
            _dynamicModels = data.map<Map<String, String>>((e) {
              return {
                'id': e['category_sub_subchild_id']?.toString() ?? '',
                'key': e['category_sub_subchild_key']?.toString() ?? '',
                'name': e['category_sub_subchild_name']?.toString() ?? '',
              };
            }).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching models: $e');
    } finally {
      setState(() => _isLoadingModels = false);
    }
  }

  double _minPrice = 50000;
  double _maxPrice = 7000000;
  final double _absMin = 50000;
  final double _absMax = 10000000;

  final List<String> _categories = [
    'Price Range',
    'Brand',
    'Model',
    'Registration Year',
    'Kilometer Driven',
    'Fuel Type',
    'Transmission',
    'Color',
  ];

  // State for selections
  final Map<String, Set<String>> _selections = {
    'Brand': {},
    'Model': {},
    'Registration Year': {},
    'Kilometer Driven': {},
    'Fuel Type': {},
    'Transmission': {},
    'Color': {},
  };

  final Map<String, List<String>> _dummyOptions = {
    'Brand': [
      'Maruti Suzuki',
      'Hyundai',
      'Tata',
      'Honda',
      'Mahindra',
      'Toyota',
      'Kia',
      'Skoda',
    ],
    'Model': [
      'Swift',
      'i20',
      'Nexon',
      'City',
      'Thar',
      'Fortuner',
      'Seltos',
      'Slavia',
    ],
    'Registration Year': [
      '2024',
      '2023',
      '2022',
      '2021',
      '2020',
      '2019',
      '2018',
      '2017',
    ],
    'Kilometer Driven': [
      '0 - 10,000',
      '10,000 - 30,000',
      '30,000 - 50,000',
      '50,000 - 75,000',
      '75,000+',
    ],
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
                  Expanded(child: _buildContent()),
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
              child: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Text(
            'filter'.t(fallback: 'Filter'),
            style: const TextStyle(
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
            child: Text(
              'clear_all'.t(fallback: 'CLEAR ALL'),
              style: const TextStyle(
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
                border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
              ),
              child: Text(
                _categories[index].toLowerCase().replaceAll(' ', '_').t(fallback: _categories[index]),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                  color: isSelected
                      ? const Color(0xFF2D2F3A)
                      : const Color(0xFF2D2F3A).withValues(alpha: 0.8),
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
    } else if (category == 'Brand') {
      return _buildBrandContent();
    } else if (category == 'Model') {
      return _buildModelContent();
    } else {
      return _buildListContent(category);
    }
  }

  Widget _buildBrandContent() {
    if (_isLoadingBrands) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF4B2B)),
      );
    }
    if (_dynamicBrands.isEmpty) {
      return Center(child: Text('failed_to_load_brands'.t(fallback: 'Failed to load brands')));
    }
    Set<String> currentSelection = _selections['Brand']!;

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: _dynamicBrands.length,
      itemBuilder: (context, index) {
        final brand = _dynamicBrands[index];
        final brandKey = brand['key']!;
        final brandName = brand['name']!;
        bool isSelected = currentSelection.contains(brandKey);

        return InkWell(
          onTap: () {
            setState(() {
              currentSelection.clear(); // Only single selection for brand
              if (isSelected) {
                _dynamicModels.clear();
                _selections['Model']!.clear();
                _fetchFieldOptions('', '');
              } else {
                currentSelection.add(brandKey);
                _fetchModelsForBrand(brandKey);
                _fetchFieldOptions(brandKey, '');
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
                    color: isSelected
                        ? const Color(0xFFFF4B2B)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF4B2B)
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    brandName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF2D2F3A)
                          : const Color(0xFF2D2F3A).withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModelContent() {
    final brandSelections = _selections['Brand'] ?? {};
    if (brandSelections.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            'please_select_a_brand_first'.t(fallback: 'Please select a brand first'),
            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
    if (_isLoadingModels) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF4B2B)),
      );
    }
    if (_dynamicModels.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            'no_models_found_for_this_brand'.t(fallback: 'No models found for this brand'),
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    Set<String> currentSelection = _selections['Model']!;

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: _dynamicModels.length,
      itemBuilder: (context, index) {
        final model = _dynamicModels[index];
        final modelKey = model['key']!;
        final modelName = model['name']!;
        bool isSelected = currentSelection.contains(modelKey);

        return InkWell(
          onTap: () {
            setState(() {
              currentSelection.clear(); // Only single selection for model
              if (isSelected) {
                final brandKey = brandSelections.first;
                _fetchFieldOptions(brandKey, '');
              } else {
                currentSelection.add(modelKey);
                final brandKey = brandSelections.first;
                _fetchFieldOptions(brandKey, modelKey);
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
                    color: isSelected
                        ? const Color(0xFFFF4B2B)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF4B2B)
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    modelName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF2D2F3A)
                          : const Color(0xFF2D2F3A).withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _getApiFieldKey(String category) {
    switch (category) {
      case 'Registration Year':
        return 'reg_yr';
      case 'Kilometer Driven':
        return 'kilo_drvn';
      case 'Fuel Type':
        return 'fuel_type';
      case 'Transmission':
        return 'transmission_type';
      case 'Color':
        return 'color';
      default:
        return null;
    }
  }

  String _getOptionLabel(dynamic option) {
    if (option is Map) {
      return (option['field_name'] ?? option['name'] ?? option['value'] ?? '')
          .toString();
    }
    return option.toString();
  }

  String _getOptionValue(dynamic option) {
    if (option is Map) {
      return (option['field_id'] ?? option['key'] ?? option['value'] ?? '')
          .toString();
    }
    return option.toString();
  }

  Widget _buildListContent(String category) {
    if (_isLoadingFieldOptions) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF4B2B)),
      );
    }

    final apiFieldKey = _getApiFieldKey(category);
    List<dynamic> options = [];

    if (apiFieldKey != null &&
        _fieldOptions[apiFieldKey] != null &&
        _fieldOptions[apiFieldKey]['values'] is List &&
        (_fieldOptions[apiFieldKey]['values'] as List).isNotEmpty) {
      options = _fieldOptions[apiFieldKey]['values'];
    } else if (apiFieldKey == 'transmission_type' &&
        _fieldOptions['transmission_typ'] != null &&
        _fieldOptions['transmission_typ']['values'] is List &&
        (_fieldOptions['transmission_typ']['values'] as List).isNotEmpty) {
      options = _fieldOptions['transmission_typ']['values'];
    } else if (apiFieldKey == 'fuel_type' &&
        _fieldOptions['fuel_tank_capacity'] != null &&
        _fieldOptions['fuel_tank_capacity']['values'] is List &&
        (_fieldOptions['fuel_tank_capacity']['values'] as List).isNotEmpty) {
      options = _fieldOptions['fuel_tank_capacity']['values'];
    } else {
      options = _dummyOptions[category] ?? [];
    }

    Set<String> currentSelection = _selections[category]!;

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        final optionLabel = _getOptionLabel(option);
        final optionValue = _getOptionValue(option);
        bool isSelected = currentSelection.contains(optionValue);

        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                currentSelection.remove(optionValue);
              } else {
                if (category == 'Registration Year' ||
                    category == 'Kilometer Driven') {
                  currentSelection.clear();
                }
                currentSelection.add(optionValue);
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
                    color: isSelected
                        ? const Color(0xFFFF4B2B)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF4B2B)
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    _translateOptionLabel(category, optionLabel),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF2D2F3A)
                          : const Color(0xFF2D2F3A).withValues(alpha: 0.8),
                    ),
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
    if (_isLoadingFieldOptions) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF4B2B)),
      );
    }

    final apiFieldKey = _getApiFieldKey('Color');
    List<dynamic> options = [];
    if (apiFieldKey != null &&
        _fieldOptions[apiFieldKey] != null &&
        _fieldOptions[apiFieldKey]['values'] is List &&
        (_fieldOptions[apiFieldKey]['values'] as List).isNotEmpty) {
      options = _fieldOptions[apiFieldKey]['values'];
    } else {
      options = _dummyOptions['Color'] ?? [];
    }

    Set<String> currentSelection = _selections['Color']!;

    final Map<String, Color> colorMap = {
      'white': Colors.white,
      'black': Colors.black,
      'silver': const Color(0xFFC0C0C0),
      'grey': Colors.grey,
      'gray': Colors.grey,
      'red': Colors.red,
      'blue': Colors.blue,
      'brown': Colors.brown,
      'gold': const Color(0xFFFFD700),
      'green': Colors.green,
      'orange': Colors.orange,
      'yellow': Colors.yellow,
      'bronze': const Color(0xFFCD7F32),
    };

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        final optionLabel = _getOptionLabel(option);
        final optionValue = _getOptionValue(option);
        bool isSelected = currentSelection.contains(optionValue);

        Color? colorValue;
        for (var key in colorMap.keys) {
          if (optionLabel.toLowerCase().contains(key.toLowerCase())) {
            colorValue = colorMap[key];
            break;
          }
        }

        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                currentSelection.remove(optionValue);
              } else {
                currentSelection.clear();
                currentSelection.add(optionValue);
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
                    color: isSelected
                        ? const Color(0xFFFF4B2B)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF4B2B)
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(width: 15),
                if (colorValue != null) ...[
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
                ],
                Text(
                  _translateOptionLabel('Color', optionLabel),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF2D2F3A)
                        : const Color(0xFF2D2F3A).withValues(alpha: 0.8),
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
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'price_range'.t(fallback: 'Price Range'),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '₹${_minPrice.toInt()} – ₹${_maxPrice.toInt()}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tall vertical slider on the left
                Container(
                  width: 50,
                  alignment: Alignment.center,
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: const Color(0xFFFF4B2B),
                      inactiveTrackColor: Colors.grey.shade200,
                      thumbColor: const Color(0xFFFF4B2B),
                      overlayColor: const Color(0xFFFF4B2B).withOpacity(0.2),
                      valueIndicatorColor: const Color(0xFF2D2B2A),
                      valueIndicatorTextStyle: const TextStyle(
                        color: Colors.white,
                      ),
                      rangeTrackShape: const RectangularRangeSliderTrackShape(),
                    ),
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: RangeSlider(
                        values: RangeValues(_minPrice, _maxPrice),
                        min: _absMin,
                        max: _absMax,
                        divisions: 100,
                        labels: RangeLabels(
                          '₹${_minPrice.toInt()}',
                          '₹${_maxPrice.toInt()}',
                        ),
                        onChanged: (RangeValues values) {
                          setState(() {
                            _minPrice = values.start;
                            _maxPrice = values.end;
                            _minPriceController.text = _minPrice
                                .toInt()
                                .toString();
                            _maxPriceController.text = _maxPrice
                                .toInt()
                                .toString();
                          });
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                // Price labels and Quick Budgets on the right
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        // Input field for Min
                        _buildPriceInputField(
                          'min_price'.t(fallback: 'Min Price'),
                          _minPriceController,
                          true,
                        ),
                        const SizedBox(height: 15),
                        // Input field for Max
                        _buildPriceInputField(
                          'max_price'.t(fallback: 'Max Price'),
                          _maxPriceController,
                          false,
                        ),
                        const SizedBox(height: 25),
                        Text(
                          'quick_budgets'.t(fallback: 'Quick Budgets'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2D2F3A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildBudgetChip('under_5l'.t(fallback: 'Under 5L'), 50000, 500000),
                            _buildBudgetChip('5l_10l'.t(fallback: '5L - 10L'), 500000, 1000000),
                            _buildBudgetChip('10l_20l'.t(fallback: '10L - 20L'), 1000000, 2000000),
                            _buildBudgetChip('above_20l'.t(fallback: 'Above 20L'), 2000000, 10000000),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInputField(
    String label,
    TextEditingController controller,
    bool isMin,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              const Text(
                '₹',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D2F3A),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D2F3A),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val);
                    if (parsed != null) {
                      setState(() {
                        if (isMin) {
                          _minPrice = parsed.clamp(_absMin, _absMax);
                        } else {
                          _maxPrice = parsed.clamp(_absMin, _absMax);
                        }
                      });
                    }
                  },
                  onSubmitted: (val) {
                    final parsed =
                        double.tryParse(val) ?? (isMin ? _absMin : _absMax);
                    setState(() {
                      if (isMin) {
                        _minPrice = parsed.clamp(_absMin, _maxPrice - 10000);
                        _minPriceController.text = _minPrice.toInt().toString();
                      } else {
                        _maxPrice = parsed.clamp(_minPrice + 10000, _absMax);
                        _maxPriceController.text = _maxPrice.toInt().toString();
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetChip(String label, double min, double max) {
    final isSelected = _minPrice == min && _maxPrice == max;
    return GestureDetector(
      onTap: () {
        setState(() {
          _minPrice = min;
          _maxPrice = max;
          _minPriceController.text = min.toInt().toString();
          _maxPriceController.text = max.toInt().toString();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF5F1) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFFFF4B2B) : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? const Color(0xFFFF4B2B) : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _collectFilters() {
    final Map<String, dynamic> filters = {};

    // 1. Price Range
    filters['min'] = _minPrice.toInt().toString();
    filters['max'] = _maxPrice.toInt().toString();

    // 2. Brand mapping
    final brandSelections = _selections['Brand'] ?? {};
    if (brandSelections.isNotEmpty) {
      final selectedBrandKey = brandSelections.first;
      final selectedBrand = _dynamicBrands.firstWhere(
        (b) => b['key'] == selectedBrandKey,
        orElse: () => {},
      );
      if (selectedBrand.isNotEmpty && selectedBrand['id'] != null) {
        filters['brand_id'] = selectedBrand['id'];
      }
    }

    // 2b. Model mapping
    final modelSelections = _selections['Model'] ?? {};
    if (modelSelections.isNotEmpty) {
      final selectedModelKey = modelSelections.first;
      final selectedModel = _dynamicModels.firstWhere(
        (m) => m['key'] == selectedModelKey,
        orElse: () => {},
      );
      if (selectedModel.isNotEmpty && selectedModel['id'] != null) {
        filters['model_id'] = selectedModel['id'];
      }
    }

    // 3. Registration Year mapping
    final yearSelections = _selections['Registration Year'] ?? {};
    if (yearSelections.isNotEmpty) {
      final selectedValue = yearSelections.first;
      final Map<String, String> yearMap = {
        '2024': '60',
        '2023': '59',
        '2022': '58',
        '2021': '57',
        '2020': '56',
        '2019': '55',
        '2018': '54',
        '2017': '53',
      };
      filters['year_id'] = yearMap[selectedValue] ?? selectedValue;
    }

    // 4. Kilometer Driven mapping
    final kmSelections = _selections['Kilometer Driven'] ?? {};
    if (kmSelections.isNotEmpty) {
      final selectedValue = kmSelections.first;
      String selectedName = selectedValue;
      final apiFieldKey = _getApiFieldKey('Kilometer Driven');
      if (apiFieldKey != null &&
          _fieldOptions[apiFieldKey] != null &&
          _fieldOptions[apiFieldKey]['values'] is List) {
        final opt = (_fieldOptions[apiFieldKey]['values'] as List).firstWhere(
          (o) => _getOptionValue(o) == selectedValue,
          orElse: () => null,
        );
        if (opt != null) {
          selectedName = _getOptionLabel(opt);
        }
      }

      final Map<String, Map<String, String>> kmMap = {
        '0 - 10,000': {'km_min': '0', 'km_max': '10000'},
        '10,000 - 30,000': {'km_min': '10000', 'km_max': '30000'},
        '30,000 - 50,000': {'km_min': '30000', 'km_max': '50000'},
        '50,000 - 75,000': {'km_min': '50000', 'km_max': '75000'},
        '75,000+': {'km_min': '75000', 'km_max': '999999'},
      };

      if (kmMap.containsKey(selectedName)) {
        filters['km_min'] = kmMap[selectedName]!['km_min'];
        filters['km_max'] = kmMap[selectedName]!['km_max'];
      } else {
        final cleaned = selectedName.replaceAll(RegExp(r'[^0-9\-]'), '');
        final parts = cleaned.split('-');
        if (parts.length == 2) {
          filters['km_min'] = parts[0];
          filters['km_max'] = parts[1];
        } else {
          filters['km_min'] = '0';
          filters['km_max'] = '999999';
        }
      }
    }

    // 5. Fuel Type mapping - fuel_type_id[]
    final fuelSelections = _selections['Fuel Type'] ?? {};
    if (fuelSelections.isNotEmpty) {
      final Map<String, String> fuelMap = {
        'Petrol': '45',
        'Diesel': '46',
        'CNG': '47',
        'Electric': '48',
        'Hybrid': '49',
      };
      filters['fuel_type_id[]'] = fuelSelections.map((f) {
        return fuelMap[f] ?? f;
      }).toList();
    }

    // 6. Transmission mapping - transmission_id[]
    final transSelections = _selections['Transmission'] ?? {};
    if (transSelections.isNotEmpty) {
      final Map<String, String> transMap = {'Manual': '22', 'Automatic': '23'};
      filters['transmission_id[]'] = transSelections.map((t) {
        return transMap[t] ?? t;
      }).toList();
    }

    // 7. Color mapping
    final colorSelections = _selections['Color'] ?? {};
    if (colorSelections.isNotEmpty) {
      final selectedValue = colorSelections.first;
      final Map<String, String> colorMap = {
        'White': '47',
        'Black': '48',
        'Silver': '49',
        'Gray': '50',
        'Red': '51',
        'Blue': '52',
        'Brown': '53',
      };
      filters['color'] = colorMap[selectedValue] ?? selectedValue;
    }

    // Default category_id of 17 if not specified
    filters['category_id'] = '17';

    return filters;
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
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context, _collectFilters());
        },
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
          child: Center(
            child: Text(
              'apply'.t(fallback: 'Apply'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _translateOptionLabel(String category, String label) {
    if (category == 'Brand' || category == 'Model') {
      return label;
    }
    return label.toLowerCase().replaceAll(' ', '_').t(fallback: label);
  }
}
