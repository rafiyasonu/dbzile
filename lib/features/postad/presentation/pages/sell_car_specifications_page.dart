import 'package:flutter/material.dart';
import 'package:dbzile/features/postad/presentation/pages/preview_listing_page.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_features_page.dart';

class SellCarSpecificationsPage extends StatefulWidget {
  final String? categoryKey;
  final String? selectedBrandKey;
  final String? selectedModelKey;
  final List<dynamic> staticFields;
  final Map<String, dynamic> selectedValues;
  final List<dynamic>? carImages;

  const SellCarSpecificationsPage({
    super.key,
    this.categoryKey,
    this.selectedBrandKey,
    this.selectedModelKey,
    required this.staticFields,
    required this.selectedValues,
    this.carImages,
  });

  @override
  State<SellCarSpecificationsPage> createState() =>
      _SellCarSpecificationsPageState();
}

class _SellCarSpecificationsPageState extends State<SellCarSpecificationsPage> {
  String _selectedTab = 'Specifications';

  // Store focus nodes in a map to have one per field
  final Map<String, FocusNode> _focusNodes = {};

  final List<String> _tabs = [
    'Car Info',
    'Details',
    'Specifications',
    'Features',
    'Preview',
  ];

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
      'supericharge',
      'supercharger',
      'superi',
      'super',
      'steeringcolumn',
      'length',
      'height',
      'seatingcapacity',
      'width',
      'groundclearanceunladen',
      'noofdoors',
      'wheelsizerear',
      'fueltankcapacity',
    ];

    return specKeywords.any(
      (keyword) => label.contains(keyword) || name.contains(keyword),
    );
  }

  // Helper method to get or create a focus node for a field
  FocusNode _getFocusNode(String fieldName) {
    if (!_focusNodes.containsKey(fieldName)) {
      _focusNodes[fieldName] = FocusNode();
    }
    return _focusNodes[fieldName]!;
  }

  // Unfocus all focus nodes
  void _unfocusAll() {
    for (var node in _focusNodes.values) {
      node.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: GestureDetector(
        onTap: () {
          // Dismiss keyboard when tapping outside
          _unfocusAll();
        },
        child: SafeArea(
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
                        'Car Specifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D2F3A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter your car specifications for sell',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildDynamicFields(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              _buildBottomSection(),
            ],
          ),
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
              'Step 3 of 5',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade600,
              ),
            ),
            const Text(
              'Specifications',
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
              width: MediaQuery.of(context).size.width * 0.75,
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
          return Container(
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

  Widget _buildDynamicFields() {
    if (widget.staticFields.isEmpty) {
      return const SizedBox.shrink();
    }

    final specFields = widget.staticFields.where((field) {
      if (field is! Map) return false;
      return _isSpecificationField(Map<String, dynamic>.from(field));
    }).toList();

    if (specFields.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text(
            'No specification fields found.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...specFields.map<Widget>((field) {
          if (field is! Map) return const SizedBox.shrink();

          final String label = field['label']?.toString() ?? '';
          final String name = field['name']?.toString() ?? '';
          final String type = field['type']?.toString() ?? 'text';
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
              name.toLowerCase().contains('price') ||
              name.toLowerCase().contains('length') ||
              name.toLowerCase().contains('height') ||
              type == 'number') {
            keyboardType = TextInputType.number;
          }

          final lowercaseName = name.toLowerCase();
          final lowercaseLabel = label.toLowerCase();
          final bool isSupercharge =
              lowercaseName.contains('super') ||
              lowercaseLabel.contains('super') ||
              lowercaseName.contains('charge') ||
              lowercaseLabel.contains('charge');

          if (isSupercharge) {
            return Column(
              children: [
                _buildDynamicCheckboxField(
                  label: label,
                  name: name,
                  isRequired: isRequired,
                ),
              ],
            );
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
                    initialValue: widget.selectedValues[name]?.toString(),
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
                    initialValue: widget.selectedValues[name]?.toString(),
                    isRequired: isRequired,
                    suffix: suffix,
                    keyboardType: keyboardType,
                  ),
                  const SizedBox(height: 15),
                ],
              );
          }
        }).toList(),

        // --- Static Engine and Transmission Section ---
        const SizedBox(height: 20),
        const Text(
          'Engine and Transmission',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2D2F3A),
          ),
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Valves per cylinder',
          name: 'valves_per_cylinder',
          values: ['1', '2', '3', '4'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Valve configuration',
          name: 'valve_configuration',
          values: ['DOHC', 'SOHC'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'No. of cylinder',
          name: 'no_of_cylinder',
          values: ['1', '2', '3', '4', '5', '6', '8'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Engine type',
          name: 'engine_type',
          values: ['Diesel Engine', 'Petrol Engine'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Fuel supply system',
          name: 'fuel_supply_system',
          values: [
            'MPFi (Multi-Point Fuel Injection)',
            'DI (Direct Injection)',
          ],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicTextField(
          label: 'Displacement',
          name: 'displacement',
          initialValue: widget.selectedValues['displacement']?.toString(),
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicRadioField(
          label: 'Turbo charger',
          name: 'turbo_charger',
          values: ['Yes', 'No'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicTextField(
          label: 'Max torque',
          name: 'max_torque',
          initialValue: widget.selectedValues['max_torque']?.toString(),
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Clutch type',
          name: 'clutch_type',
          values: ['Single Clutch', 'Double Clutch'],
          isRequired: false,
        ),

        // --- Static Suspension, Steering and brakes Section ---
        const SizedBox(height: 25),
        const Text(
          'Suspension, Steering and brakes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2D2F3A),
          ),
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Turning radius',
          name: 'turning_radius',
          values: ['10.6 m', '11.2 m'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Front suspension',
          name: 'front_suspension',
          values: ['MacPherson Strut', 'Double Wishbone'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Rear suspension',
          name: 'rear_suspension',
          values: ['Coupled Torsion Beam Axle', 'Multi-Link'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Front brake type',
          name: 'front_brake_type',
          values: ['Disc Brakes', 'Drum Brakes'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Rear brake type',
          name: 'rear_brake_type',
          values: ['Disc Brakes', 'Drum Brakes'],
          isRequired: false,
        ),
        const SizedBox(height: 15),
        _buildDynamicSelectField(
          label: 'Shock absorbers type',
          name: 'shock_absorbers_type',
          values: ['Gas-Filled', 'Hydraulic'],
          isRequired: false,
        ),
      ],
    );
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextFormField(
            focusNode: _getFocusNode(name), // Use unique focus node per field
            maxLines: maxLines,
            keyboardType: keyboardType,
            textCapitalization: TextCapitalization.sentences,
            initialValue: initialValue,
            cursorColor: Colors.grey,
            cursorHeight: 18.0,
            onChanged: (val) {
              widget.selectedValues[name] = val;
            },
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
            ),
          ),
        ),
      ],
    );
  }

  void _showSelectBottomSheet(String label, String name, List<String> options) {
    // Unfocus all fields before showing bottom sheet
    _unfocusAll();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        // Check if options are available
        final hasOptions = options.isNotEmpty;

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
                      'Select $label',
                      style: const TextStyle(
                        fontSize: 16,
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

              // Show appropriate content based on whether options exist
              if (hasOptions)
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
                      final isSelected = widget.selectedValues[name] == option;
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
                                color: Colors.green,
                                size: 20,
                              )
                            : Icon(
                                Icons.radio_button_unchecked,
                                color: Colors.grey.shade300,
                                size: 20,
                              ),
                        onTap: () {
                          setState(() {
                            widget.selectedValues[name] = option;
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                )
              else
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Options are not available',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please try again later',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ).then((_) {
      // Ensure all fields remain unfocused after bottom sheet closes
      _unfocusAll();
    });
  }

  Widget _buildDynamicSelectField({
    required String label,
    required String name,
    required List<dynamic> values,
    required bool isRequired,
  }) {
    final currentValue = widget.selectedValues[name];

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        GestureDetector(
          onTap: () {
            // Unfocus all fields before showing bottom sheet
            _unfocusAll();
            _showSelectBottomSheet(label, name, options);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFBFBFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    (currentValue == null || currentValue.toString().isEmpty)
                        ? 'Select $label'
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
        ),
      ],
    );
  }

  Widget _buildDynamicRadioField({
    required String label,
    required String name,
    required List<dynamic> values,
    required bool isRequired,
  }) {
    final currentValue = widget.selectedValues[name] ?? '';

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
                    widget.selectedValues[name] = optKey;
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
                      color: isSelected
                          ? const Color(0xFFFF4B2B)
                          : Colors.grey.shade200,
                    ),
                  ),
                  child: Text(
                    optDisplay,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFFFF4B2B)
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicCheckboxField({
    required String label,
    required String name,
    required bool isRequired,
  }) {
    final currentValue = widget.selectedValues[name];
    final bool isChecked =
        currentValue == true ||
        currentValue?.toString().toLowerCase() == 'yes' ||
        currentValue?.toString() == '1';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              if (isChecked) {
                widget.selectedValues[name] = 'No';
              } else {
                widget.selectedValues[name] = 'Yes';
              }
            });
          },
          child: Row(
            children: [
              Checkbox(
                value: isChecked,
                activeColor: Colors.green,
                onChanged: (bool? checked) {
                  setState(() {
                    widget.selectedValues[name] = (checked == true)
                        ? 'Yes'
                        : 'No';
                  });
                },
              ),
              const SizedBox(width: 0),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 18, 15, 24),
      decoration: const BoxDecoration(color: Colors.white),
      child: GestureDetector(
        onTap: () {
          debugPrint('Collected Values: ${widget.selectedValues}');
          debugPrint('Car Images: ${widget.carImages}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SellCarFeaturesPage(
                categoryKey: widget.categoryKey,
                selectedBrandKey: widget.selectedBrandKey,
                selectedModelKey: widget.selectedModelKey,
                staticFields: widget.staticFields,
                selectedValues: widget.selectedValues,
                carImages: widget.carImages,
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

  @override
  void dispose() {
    // Dispose all focus nodes to prevent memory leaks
    for (var node in _focusNodes.values) {
      node.dispose();
    }
    _focusNodes.clear();
    super.dispose();
  }
}
