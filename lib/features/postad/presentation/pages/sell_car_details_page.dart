import 'package:dbzile/utils/auth_user.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_specifications_page.dart';

class SellCarDetailsPage extends StatefulWidget {
  const SellCarDetailsPage({
    super.key,
    this.categoryKey,
    this.selectedBrandKey,
    this.selectedModelKey,
  });

  final String? categoryKey;
  final String? selectedBrandKey;
  final String? selectedModelKey;

  @override
  State<SellCarDetailsPage> createState() => _SellCarDetailsPageState();
}

class _SellCarDetailsPageState extends State<SellCarDetailsPage> {
  String _selectedTab = 'Details';
  List<String> _currencyOptions = [];
  String _fuelType = 'Petrol';
  String _transmission = 'Automatic';
  String _owners = '1st';
  List<dynamic> _staticFields = [];
  Map<String, dynamic> _selectedValues = {};
  Map<String, dynamic> _fieldOptions = {};
  final Map<String, String> _errors = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStaticFields();
  }

  Future<void> _fetchStaticFields() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final memberDataStr = prefs.getString('member_data');
      // Retrieve origin location (state key) for API call
      String stateKey = prefs.getString('selected_state_key') ?? '';
      String memberId = '1';
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        memberId = memberData['member_id']?.toString() ?? '1';
        if (stateKey.isEmpty) {
          // Fallback to the member's saved state_key if no city selected yet
          try {
            stateKey = memberData['state_key']?.toString() ?? '';
          } catch (_) {}
        }
      }
      final authUser = AuthUser();
      print('DEBUG categoryKey: ${widget.categoryKey}');
      print('DEBUG selectedBrandKey: ${widget.selectedBrandKey}');
      print('DEBUG selectedModelKey: ${widget.selectedModelKey}');
      final Map<String, dynamic> requestData = {
        'originatesoft_location': stateKey,
        'member_id': memberId,
        'category_key': widget.categoryKey ?? '',
        'category_subchild_key': widget.selectedBrandKey ?? '',
        'category_sub_subchild_key': widget.selectedModelKey ?? '',
      };
      // No conditional needed; always send the key (empty if not selected)
      final response = await authUser.callApi(
        method: 'GET',
        api: 'post_ads',
        data: requestData,
        requireAuth: false,
      );
      if (response != null && response['status'] == 1) {
        final data = response['data'];
        final List<dynamic> steps = (data != null && data is Map)
            ? (data['static_field'] ?? [])
            : [];
        final List<dynamic> flattenedFields = [];
        for (var step in steps) {
          if (step is Map && step['fields'] is List) {
            flattenedFields.addAll(step['fields']);
          }
        }
        // Extract currency options from backend response using all_currency
        List<String> fetchedCurrencies = [];
        if (data != null && data is Map && data['all_currency'] is List) {
          fetchedCurrencies = (data['all_currency'] as List)
              .map((c) => c['currency_code']?.toString() ?? '')
              .where((code) => code.isNotEmpty)
              .toList();
        }
        // Extract field options if present
        Map<String, dynamic> fetchedFieldOptions = {};
        if (data != null && data is Map && data['field_options'] is Map) {
          fetchedFieldOptions = Map<String, dynamic>.from(
            data['field_options'],
          );
        }
        setState(() {
          _staticFields = flattenedFields;
          _currencyOptions = fetchedCurrencies;
          _fieldOptions = fetchedFieldOptions;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error fetching static fields: $e');
    }
  }

  final List<String> _tabs = [
    'Car Info',
    'Details',
    'Specifications',
    'Features',
    'Preview',
  ];

  List<dynamic> _carImages = [];

  bool _isUploadImageField(Map<String, dynamic> field) {
    final label = (field['label']?.toString() ?? '').toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final name = (field['name']?.toString() ?? '').toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );

    final List<String> uploadKeywords = ['image', 'photo', 'upload', 'pic'];

    return uploadKeywords.any(
      (keyword) => label.contains(keyword) || name.contains(keyword),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _carImages.add(File(image.path));
        });
      }
    } catch (e) {
      print('Error picking image: $e');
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
                    const SizedBox(height: 20),
                    const Text(
                      'Basic Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter your car details for sell',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    // Show loader or dynamic fields
                    _isLoading ? _buildLoader() : _buildDynamicFields(),
                    _buildPriceField(),
                    _buildPriceSuggestion(),
                    const SizedBox(height: 20),

                    _buildUploadSection(),
                    const SizedBox(height: 25),

                    _buildImageGrid(),
                    const SizedBox(height: 20),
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

  Widget _buildLoader() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 35, bottom: 50),
        child: CircularProgressIndicator(color: const Color(0xFFFF4B2B)),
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
                color: Color.fromARGB(255, 240, 240, 240),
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
              'Step 2 of 5',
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
              width: MediaQuery.of(context).size.width * 0.5,
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626),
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Color(0xFF2D2F3A),
        ),
      ),
    );
  }

  bool _isSpecificationField(Map<String, dynamic> field) {
    final label = (field['label']?.toString() ?? '').toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final name = (field['name']?.toString() ?? '').toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );

    final List<String> specKeywords = [
      'gearbox',
      'acceleration',
      'supercharge',
      'steeringcolumn',
      'length',
      'height',
      'seatingcapacity',
      'width',
      'groundclearanceunladen',
      'noofdoors',
      'wheelsizerear',
      'fueltankcapacity',
      'safety',
      'interior',
    ];

    return specKeywords.any(
      (keyword) => label.contains(keyword) || name.contains(keyword),
    );
  }

  // Dynamically build fields based on API static fields
  Widget _buildDynamicFields() {
    if (_staticFields.isEmpty) {
      return const SizedBox.shrink();
    }

    final detailsFields = _staticFields.where((field) {
      if (field is! Map) return false;
      final mapField = Map<String, dynamic>.from(field);
      final String name = (mapField['name']?.toString() ?? '').trim();
      final String label = (mapField['label']?.toString() ?? '').trim();

      if (name.isEmpty || label.isEmpty) {
        return false;
      }

      final String lowercaseName = name.toLowerCase();
      final String lowercaseLabel = label.toLowerCase();
      if (lowercaseName.contains('price') ||
          lowercaseLabel.contains('price') ||
          lowercaseName.contains('currency') ||
          lowercaseLabel.contains('currency')) {
        return false;
      }
      return !_isSpecificationField(mapField) && !_isUploadImageField(mapField);
    }).toList();

    if (detailsFields.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: detailsFields.map<Widget>((field) {
        if (field is! Map) return const SizedBox.shrink();

        final String label = field['label']?.toString() ?? '';
        final String name = field['name']?.toString() ?? '';
        String type = field['type']?.toString() ?? 'text';
        if (label.toLowerCase().contains('posted as') ||
            name.toLowerCase().contains('posted as') ||
            label.toLowerCase().contains('posted_as') ||
            name.toLowerCase().contains('posted_as')) {
          type = 'radio';
        }
        final bool isRequired =
            field['is_required'] == 1 ||
            field['is_required'] == '1' ||
            field['is_required'] == true;
        final List<dynamic> values = field['values'] is List
            ? field['values']
            : [];

        // Check for specific suffix needs
        String? suffix;
        if (name.toLowerCase().contains('km') ||
            label.toLowerCase().contains('km')) {
          suffix = 'km';
        }

        TextInputType keyboardType = TextInputType.text;
        if (name.toLowerCase().contains('km') ||
            name.toLowerCase().contains('kilo') ||
            name.toLowerCase().contains('drvn') ||
            label.toLowerCase().contains('km') ||
            label.toLowerCase().contains('kilo') ||
            label.toLowerCase().contains('drvn') ||
            name.toLowerCase().contains('price') ||
            name.toLowerCase().contains('mobile') ||
            name.toLowerCase().contains('whatsapp') ||
            name.toLowerCase().contains('phone') ||
            label.toLowerCase().contains('mobile') ||
            label.toLowerCase().contains('whatsapp') ||
            label.toLowerCase().contains('phone') ||
            label.toLowerCase().contains('length') ||
            label.toLowerCase().contains('height') ||
            name.toLowerCase().contains('length') ||
            name.toLowerCase().contains('height') ||
            type == 'number') {
          keyboardType = TextInputType.number;
        }

        switch (type) {
          case 'select':
            return Column(
              children: [
                const SizedBox(height: 20),
                _buildDynamicSelectField(
                  label: label,
                  name: name,
                  values: values,
                  isRequired: isRequired,
                ),
                const SizedBox(height: 15),
              ],
            );
          case 'radio':
            return Column(
              children: [
                _buildDynamicRadioField(
                  label: label,
                  name: name,
                  values: values,
                  isRequired: isRequired,
                ),
                const SizedBox(height: 15),
              ],
            );
          case 'textarea':
            return Column(
              children: [
                _buildDynamicTextField(
                  label: label,
                  name: name,
                  initialValue: _selectedValues[name]?.toString(),
                  isRequired: isRequired,
                  maxLines: 4,
                ),
                const SizedBox(height: 15),
              ],
            );
          case 'text':
          default:
            return Column(
              children: [
                _buildDynamicTextField(
                  label: label,
                  name: name,
                  initialValue: _selectedValues[name]?.toString(),
                  isRequired: isRequired,
                  suffix: suffix,
                  keyboardType: keyboardType,
                ),
                const SizedBox(height: 15),
              ],
            );
        }
      }).toList(),
    );
  }

  String? _validatePhoneNumber(String? value, String name) {
    final lowercaseName = name.toLowerCase();
    final isPhoneField =
        lowercaseName.contains('mobile') ||
        lowercaseName.contains('whatsapp') ||
        lowercaseName.contains('phone');

    if (!isPhoneField) return null;

    if (value == null || value.isEmpty) return null;

    final onlyDigits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (onlyDigits.length < 10) {
      return 'Number should be 10 digits';
    } else if (onlyDigits.length > 10) {
      return 'Number should be 10 digits';
    }

    return null;
  }

  Widget _buildDynamicTextField({
    required String label,
    required String name,
    required String? initialValue,
    required bool isRequired,
    String? suffix,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    TextCapitalization textCapitalization = TextCapitalization.none;
    final lowercaseName = name.toLowerCase();
    final lowercaseLabel = label.toLowerCase();
    if (lowercaseName.contains('title') ||
        lowercaseLabel.contains('title') ||
        lowercaseName.contains('description') ||
        lowercaseLabel.contains('description') ||
        lowercaseName.contains('location') ||
        lowercaseLabel.contains('location') ||
        lowercaseName.contains('address') ||
        lowercaseLabel.contains('address') ||
        lowercaseName.contains('city') ||
        lowercaseLabel.contains('city') ||
        lowercaseName.contains('state') ||
        lowercaseLabel.contains('state')) {
      textCapitalization = TextCapitalization.sentences;
    }

    final isPhoneField =
        lowercaseName.contains('mobile') ||
        lowercaseName.contains('whatsapp') ||
        lowercaseName.contains('phone');

    final hasError = _errors.containsKey(name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: hasError ? Colors.orange : Colors.grey.shade200,
              width: hasError ? 1.5 : 1.0,
            ),
          ),
          child: TextFormField(
            maxLines: maxLines,
            keyboardType: keyboardType,
            initialValue: initialValue,
            textCapitalization: textCapitalization,
            cursorColor: Colors.grey,
            cursorHeight: 18.0,
            onChanged: (val) {
              _selectedValues[name] = val;
              if (_errors.containsKey(name)) {
                setState(() {
                  _errors.remove(name);
                });
              }
            },
            validator: isPhoneField
                ? (value) => _validatePhoneNumber(value, name)
                : null,
            decoration: InputDecoration(
              hintText: 'Enter $label',
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              suffixText: suffix,
              suffixStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 12,
              ),
              border: InputBorder.none,
              errorStyle: const TextStyle(
                color: Color(0xFFFF3B3B),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 5),
          Text(
            _errors[name]!,
            style: const TextStyle(
              color: Colors.orange,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  void _showYearBottomSheet(String label, String name, List<String> options) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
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
                      label,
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
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: options.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: Colors.grey.shade100,
                  ),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = _selectedValues[name] == option;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      title: Text(
                        option,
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
                      onTap: () {
                        setState(() {
                          _selectedValues[name] = option;
                          _errors.remove(name);
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPostedAsBottomSheet(
    String label,
    String name,
    List<String> options,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.3,
          child: Column(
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
                      label,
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
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: options.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: Colors.grey.shade100,
                  ),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = _selectedValues[name] == option;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      title: Text(
                        option,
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
                      onTap: () {
                        setState(() {
                          _selectedValues[name] = option;
                          _errors.remove(name);
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDynamicSelectField({
    required String label,
    required String name,
    required List<dynamic> values,
    required bool isRequired,
  }) {
    final currentValue = _selectedValues[name];
    final hasError = _errors.containsKey(name);

    // Ensure all options are parsed as Strings
    final List<String> options = values
        .map((val) {
          if (val is Map) {
            return val['field_name']?.toString() ??
                val['name']?.toString() ??
                val['value']?.toString() ??
                '';
          }
          return val.toString();
        })
        .where((s) => s.isNotEmpty)
        .toList();

    final isYearField =
        label.toLowerCase().contains('year') ||
        name.toLowerCase().contains('year');

    final isPostedAsField =
        label.toLowerCase().contains('posted as') ||
        name.toLowerCase().contains('posted as') ||
        label.toLowerCase().contains('posted_as') ||
        name.toLowerCase().contains('posted_as');

    Widget fieldWidget;

    if (isYearField) {
      fieldWidget = GestureDetector(
        onTap: () => _showYearBottomSheet(label, name, options),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: hasError ? Colors.orange : Colors.grey.shade200,
              width: hasError ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  (currentValue == null || currentValue.toString().isEmpty)
                      ? label
                      : currentValue.toString(),
                  style: TextStyle(
                    color:
                        (currentValue == null ||
                            currentValue.toString().isEmpty)
                        ? Colors.grey.shade400
                        : const Color(0xFF2D2F3A),
                    fontSize: 14,
                    fontWeight:
                        (currentValue == null ||
                            currentValue.toString().isEmpty)
                        ? FontWeight.w500
                        : FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
            ],
          ),
        ),
      );
    } else if (isPostedAsField) {
      fieldWidget = GestureDetector(
        onTap: () => _showPostedAsBottomSheet(label, name, options),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: hasError ? Colors.orange : Colors.grey.shade200,
              width: hasError ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  (currentValue == null || currentValue.toString().isEmpty)
                      ? label
                      : currentValue.toString(),
                  style: TextStyle(
                    color:
                        (currentValue == null ||
                            currentValue.toString().isEmpty)
                        ? Colors.grey.shade400
                        : const Color(0xFF2D2F3A),
                    fontSize: 14,
                    fontWeight:
                        (currentValue == null ||
                            currentValue.toString().isEmpty)
                        ? FontWeight.w500
                        : FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
            ],
          ),
        ),
      );
    } else {
      fieldWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFFBFBFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasError ? Colors.orange : Colors.grey.shade200,
            width: hasError ? 1.5 : 1.0,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButtonFormField<String>(
            value: options.contains(currentValue) ? currentValue : null,
            hint: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            items: options.map((option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(
                  option,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedValues[name] = val ?? '';
                _errors.remove(name);
              });
            },
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        fieldWidget,
        if (hasError) ...[
          const SizedBox(height: 5),
          Text(
            _errors[name]!,
            style: const TextStyle(
              color: Colors.orange,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDynamicRadioField({
    required String label,
    required String name,
    required List<dynamic> values,
    required bool isRequired,
  }) {
    final currentValue = _selectedValues[name] ?? '';
    final hasError = _errors.containsKey(name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: values.map<Widget>((val) {
              String optKey = '';
              String optDisplay = '';
              if (val is Map) {
                optKey =
                    val['field_id']?.toString() ??
                    val['key']?.toString() ??
                    val['value']?.toString() ??
                    '';
                optDisplay =
                    val['field_name']?.toString() ??
                    val['name']?.toString() ??
                    val['value']?.toString() ??
                    '';
                optDisplay = optDisplay.replaceAll('&amp;', '&');
              } else {
                optKey = val.toString();
                optDisplay = val.toString();
              }

              final isSelected = currentValue == optKey;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedValues[name] = optKey;
                    _errors.remove(name);
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : const Color(0xFFFBFBFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.blue : Colors.grey.shade200,
                    ),
                  ),
                  child: Text(
                    optDisplay,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.blue : Colors.grey.shade600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 5),
          Text(
            _errors[name]!,
            style: const TextStyle(
              color: Colors.orange,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPriceSuggestion() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF3FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF3B82F6), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF3B82F6),
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(text: 'Cars like yours sell for '),
                  TextSpan(
                    text: '₹6.80 - ₹8.00L',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection() {
    return GestureDetector(
      onTap: _pickImage,
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: Colors.grey.shade300,
          borderRadius: 15,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Image.asset('assets/images/upload_icon.png', height: 50),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Upload Car Image',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2D2F3A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                          children: const [
                            TextSpan(text: 'Drag & drop files here or '),
                            TextSpan(
                              text: 'Click',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2D2F3A),
                              ),
                            ),
                            TextSpan(text: ' to select files'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _carImages.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final img = _carImages[index];
        final bool isAsset = img is String && img.startsWith('assets/');

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3F3),
                borderRadius: BorderRadius.circular(15),
                image: DecorationImage(
                  image: isAsset ? AssetImage(img) : FileImage(img),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 5,
              right: 5,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _carImages.removeAt(index);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  bool _validateRequiredFields() {
    setState(() {
      _errors.clear();
    });

    bool isValid = true;
    for (var field in _staticFields) {
      if (field is! Map) continue;
      final mapField = Map<String, dynamic>.from(field);

      // Only validate details page fields
      if (_isSpecificationField(mapField) || _isUploadImageField(mapField)) {
        continue;
      }

      final String name = mapField['name']?.toString() ?? '';
      final String label = mapField['label']?.toString() ?? 'Required field';
      final val = _selectedValues[name];

      // Check phone/mobile/whatsapp fields validation (even if not required)
      final lowercaseName = name.toLowerCase();
      final isPhoneField =
          lowercaseName.contains('mobile') ||
          lowercaseName.contains('whatsapp') ||
          lowercaseName.contains('phone');

      if (isPhoneField && val != null && val.toString().trim().isNotEmpty) {
        final onlyDigits = val.toString().replaceAll(RegExp(r'[^0-9]'), '');
        if (onlyDigits.length != 10) {
          setState(() {
            _errors[name] = 'Number should be 10 digits';
          });
          isValid = false;
        }
      }

      final bool isRequired =
          mapField['is_required'] == 1 ||
          mapField['is_required'] == '1' ||
          mapField['is_required'] == true;

      if (isRequired) {
        if (val == null || val.toString().trim().isEmpty) {
          final lowercaseName = name.toLowerCase();
          final lowercaseLabel = label.toLowerCase();

          final bool isSelectType =
              lowercaseName.contains('fuel') ||
              lowercaseLabel.contains('fuel') ||
              lowercaseName.contains('transmission') ||
              lowercaseLabel.contains('transmission') ||
              lowercaseName.contains('owner') ||
              lowercaseLabel.contains('owner') ||
              lowercaseName.contains('posted') ||
              lowercaseLabel.contains('posted');

          setState(() {
            _errors[name] = isSelectType
                ? 'Please select $label'
                : 'Please enter $label';
          });
          isValid = false;
        }
      }
    }
    return isValid;
  }

  Widget _buildPriceField() {
    final List<String> currencyOptions = _currencyOptions;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Price*'),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFBFBFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _errors.containsKey('price')
                    ? Colors.orange
                    : Colors.grey.shade200,
                width: _errors.containsKey('price') ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                // Currency dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedValues['price_currency'] as String?,
                      hint: const Text(
                        'Currency',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      items: currencyOptions
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedValues['price_currency'] = val;
                          if (_errors.containsKey('price_currency')) {
                            _errors.remove('price_currency');
                          }
                        });
                      },
                    ),
                  ),
                ),
                Container(width: 1, height: 24, color: Colors.grey.shade300),
                const SizedBox(width: 0),
                // Price input field
                Expanded(
                  child: TextFormField(
                    keyboardType: TextInputType.number,
                    initialValue: _selectedValues['price']?.toString(),
                    textCapitalization: TextCapitalization.none,
                    cursorColor: Colors.grey,
                    cursorHeight: 18.0,
                    onChanged: (val) {
                      _selectedValues['price'] = val;
                      if (_errors.containsKey('price')) {
                        setState(() {
                          _errors.remove('price');
                        });
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: 'Enter Price',
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_errors.containsKey('price')) ...[
            const SizedBox(height: 5),
            Text(
              _errors['price']!,
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 18, 15, 24),
      decoration: const BoxDecoration(color: Colors.white),
      child: GestureDetector(
        onTap: () {
          if (!_validateRequiredFields()) return;

          print('--- SUBMITTED DATA ---');
          print('Category Key: ${widget.categoryKey}');
          print('Selected Brand Key: ${widget.selectedBrandKey}');
          print('Selected Model Key: ${widget.selectedModelKey}');
          print('Selected Values: $_selectedValues');
          print('Car Images: $_carImages');
          print('----------------------');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SellCarSpecificationsPage(
                categoryKey: widget.categoryKey,
                selectedBrandKey: widget.selectedBrandKey,
                selectedModelKey: widget.selectedModelKey,
                staticFields: _staticFields,
                selectedValues: _selectedValues,
                carImages: _carImages,
                fieldOptions: _fieldOptions,
              ),
            ),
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

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;
  final double borderRadius;

  DashedBorderPainter({
    this.color = Colors.grey,
    this.strokeWidth = 1.5,
    this.gap = 4,
    this.dash = 4,
    this.borderRadius = 15,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(borderRadius),
        ),
      );

    final dashPath = Path();
    for (final pathMetric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < pathMetric.length) {
        dashPath.addPath(
          pathMetric.extractPath(distance, distance + dash),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
