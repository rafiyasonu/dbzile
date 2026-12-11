import 'package:flutter/material.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_features_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class SellCarSpecificationsPage extends StatefulWidget {
  final String? categoryKey;
  final String? selectedBrandKey;
  final String? selectedModelKey;
  final List<dynamic> staticFields;
  final Map<String, dynamic> selectedValues;
  final List<dynamic>? carImages;
  final Map<String, dynamic> fieldOptions;
  final String? categoryId;
  final String? selectedBrandId;
  final String? selectedModelId;
  final String? adId;

  const SellCarSpecificationsPage({
    super.key,
    this.categoryKey,
    this.selectedBrandKey,
    this.selectedModelKey,
    required this.staticFields,
    required this.selectedValues,
    this.carImages,
    this.fieldOptions = const {},
    this.categoryId,
    this.selectedBrandId,
    this.selectedModelId,
    this.adId,
  });

  @override
  State<SellCarSpecificationsPage> createState() =>
      _SellCarSpecificationsPageState();
}

class _SellCarSpecificationsPageState extends State<SellCarSpecificationsPage> {
  final String _selectedTab = 'Specifications';

  // Store focus nodes in a map to have one per field
  final Map<String, FocusNode> _focusNodes = {};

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

  /// Resolves the initial display value for a text field.
  ///
  /// First checks [widget.selectedValues] with the full API param name (e.g.
  /// `basic[seating_capacity]`). If that is empty/null it also tries the raw
  /// snake_case key extracted from bracket notation so that values prefilled
  /// from `project_fields_data` (which uses raw keys like `seating_capacity`)
  /// are found correctly.
  String? _resolveInitialValue(String name) {
    final direct = widget.selectedValues[name]?.toString();
    if (direct != null && direct.isNotEmpty) return direct;

    // Extract raw key from bracket notation, e.g. 'basic[seating_capacity]' → 'seating_capacity'
    final bracketMatch = RegExp(r'\[([^\]]+)\]').firstMatch(name);
    if (bracketMatch != null) {
      final rawKey = bracketMatch.group(1)!;
      final fromRaw = widget.selectedValues[rawKey]?.toString();
      if (fromRaw != null && fromRaw.isNotEmpty) return fromRaw;
    }
    return direct;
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
                      Text(
                        'car_specifications'.t(fallback: 'Car Specifications'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D2F3A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'enter_car_specs_sell_desc'.t(
                          fallback: 'Enter your car specifications for sell',
                        ),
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
          Text(
            'sell_your_car'.t(fallback: 'Sell Your Car'),
            style: const TextStyle(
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
              'step_3_of_5'.t(fallback: 'Step 3 of 5'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'specifications'.t(fallback: 'Specifications'),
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
              _getTabTranslation(tab),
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Text(
            'no_spec_fields_found'.t(
              fallback: 'No specification fields found.',
            ),
            style: const TextStyle(color: Colors.grey),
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
              label.toLowerCase().contains('km') ||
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

          final bool isForceRadio =
              lowercaseName.contains('door') ||
              lowercaseLabel.contains('door') ||
              lowercaseName.contains('clutch') ||
              lowercaseLabel.contains('clutch') ||
              lowercaseName.contains('speed') ||
              lowercaseLabel.contains('speed');

          List<dynamic> activeValues = List.from(values);
          if (isForceRadio && activeValues.isEmpty) {
            if (lowercaseName.contains('door') ||
                lowercaseLabel.contains('door')) {
              activeValues = const [
                {'key': '2', 'name': '2', 'value': '2'},
                {'key': '3', 'name': '3', 'value': '3'},
                {'key': '4', 'name': '4', 'value': '4'},
                {'key': '5', 'name': '5', 'value': '5'},
              ];
            } else if (lowercaseName.contains('clutch') ||
                lowercaseLabel.contains('clutch')) {
              activeValues = [
                {
                  'key': 'Manual',
                  'name': 'manual'.t(fallback: 'Manual'),
                  'value': 'Manual',
                },
                {
                  'key': 'Automatic',
                  'name': 'automatic'.t(fallback: 'Automatic'),
                  'value': 'Automatic',
                },
              ];
            } else if (lowercaseName.contains('speed') ||
                lowercaseLabel.contains('speed')) {
              activeValues = const [
                {'key': '150 km/h', 'name': '150 km/h', 'value': '150 km/h'},
                {'key': '180 km/h', 'name': '180 km/h', 'value': '180 km/h'},
                {'key': '200 km/h', 'name': '200 km/h', 'value': '200 km/h'},
                {'key': '220 km/h', 'name': '220 km/h', 'value': '220 km/h'},
              ];
            }
          }

          if (isForceRadio) {
            return Column(
              children: [
                _buildDynamicRadioField(
                  label: label,
                  name: name,
                  values: activeValues,
                  isRequired: isRequired,
                ),
                const SizedBox(height: 15),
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
                    values: activeValues,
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
                    values: activeValues,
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
                    initialValue: _resolveInitialValue(name),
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
                    initialValue: _resolveInitialValue(name),
                    isRequired: isRequired,
                    suffix: suffix,
                    keyboardType: keyboardType,
                  ),
                  const SizedBox(height: 15),
                ],
              );
          }
        }),

        // --- Dynamic Engine and Transmission Section ---
        ..._buildFieldOptionsSection(
          sectionTitle: 'Engine and Transmission',
          fieldKeys: [
            _FieldKeyMeta(key: 'valves_cylinder', label: 'Valves per cylinder'),
            _FieldKeyMeta(
              key: 'valve_configuration',
              label: 'Valve configuration',
            ),
            _FieldKeyMeta(key: 'no_of_cynlinder', label: 'No. of cylinder'),
            _FieldKeyMeta(key: 'engine_type', label: 'Engine type'),
            _FieldKeyMeta(
              key: 'fuel_supply_system',
              label: 'Fuel supply system',
            ),
            _FieldKeyMeta(key: 'displacement', label: 'Displacement'),
            _FieldKeyMeta(key: 'turbo_charger', label: 'Turbo charger'),
            _FieldKeyMeta(key: 'max_torque', label: 'Max torque'),
            _FieldKeyMeta(key: 'clutch_type', label: 'Clutch type'),
          ],
        ),

        // --- Dynamic Suspension, Steering and brakes Section ---
        ..._buildFieldOptionsSection(
          sectionTitle: 'Suspension, Steering and brakes',
          fieldKeys: [
            _FieldKeyMeta(key: 'turning_radius', label: 'Turning radius'),
            _FieldKeyMeta(key: 'front_suspension', label: 'Front suspension'),
            _FieldKeyMeta(key: 'rear_suspension', label: 'Rear suspension'),
            _FieldKeyMeta(key: 'front_brake_typ', label: 'Front brake type'),
            _FieldKeyMeta(key: 'rear_brake_typ', label: 'Rear brake type'),
            _FieldKeyMeta(
              key: 'shock_absorbers_type',
              label: 'Shock absorbers type',
            ),
            _FieldKeyMeta(
              key: 'emission_norm_compliance',
              label: 'Emission norm compliance',
            ),
            _FieldKeyMeta(key: 'top_speed', label: 'Top speed'),
          ],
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
              hintText: '${'enter'.t(fallback: 'Enter')} $label',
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

        return SizedBox(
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
                      '${'select'.t(fallback: 'Select')} $label',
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
                    separatorBuilder: (_, x) => Divider(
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
                          'options_not_available'.t(
                            fallback: 'Options are not available',
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'please_try_again_later'.t(
                            fallback: 'Please try again later',
                          ),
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
    // Find matching value entry if currentValue is a key (e.g. "47" -> "140 km/h")
    final currentValue = widget.selectedValues[name]?.toString() ?? '';

    // Build list of options with key and display values
    final List<Map<String, String>> options = values
        .map((val) {
          String optKey = '';
          String optDisplay = '';
          if (val is Map) {
            optKey =
                val['field_id']?.toString() ??
                val['id']?.toString() ??
                val['key']?.toString() ??
                val['value']?.toString() ??
                '';
            optDisplay =
                val['field_name']?.toString() ??
                val['name']?.toString() ??
                val['value']?.toString() ??
                '';
          } else {
            optKey = val.toString();
            optDisplay = val.toString();
          }
          return {'key': optKey, 'display': optDisplay};
        })
        .where((opt) => opt['display']!.isNotEmpty)
        .toList();

    // Determine the text to display for the currently selected value
    String displayText = '';
    if (currentValue.isNotEmpty) {
      final match = options.firstWhere(
        (opt) => opt['key'] == currentValue || opt['display'] == currentValue,
        orElse: () => {},
      );
      if (match.isNotEmpty) {
        displayText = match['display']!;
      } else {
        displayText = currentValue;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        GestureDetector(
          onTap: () {
            // Unfocus all fields before showing bottom sheet
            _unfocusAll();

            // Map the parsed options to lists for selection
            final keys = options.map((o) => o['key']!).toList();
            final displays = options.map((o) => o['display']!).toList();

            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (context) {
                final hasOptions = options.isNotEmpty;
                return SizedBox(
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
                              '${'select'.t(fallback: 'Select')} $label',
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
                      if (hasOptions)
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: options.length,
                            separatorBuilder: (_, x) => Divider(
                              height: 1,
                              indent: 20,
                              endIndent: 20,
                              color: Colors.grey.shade100,
                            ),
                            itemBuilder: (context, index) {
                              final optKey = keys[index];
                              final optDisplay = displays[index];
                              final isSelected = currentValue == optKey;
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 4,
                                ),
                                title: Text(
                                  optDisplay,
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
                                    widget.selectedValues[name] = optKey;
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
                                  'options_not_available'.t(
                                    fallback: 'Options are not available',
                                  ),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'please_try_again_later'.t(
                                    fallback: 'Please try again later',
                                  ),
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
              _unfocusAll();
            });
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
                    displayText.isEmpty
                        ? '${'select'.t(fallback: 'Select')} $label'
                        : displayText,
                    style: TextStyle(
                      color: displayText.isEmpty
                          ? Colors.grey.shade400
                          : const Color(0xFF2D2F3A),
                      fontSize: 14,
                      fontWeight: displayText.isEmpty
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
                fieldOptions: widget.fieldOptions,
                categoryId: widget.categoryId,
                selectedBrandId: widget.selectedBrandId,
                selectedModelId: widget.selectedModelId,
                adId: widget.adId,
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
          child: Center(
            child: Text(
              'continue_btn'.t(fallback: 'Continue'),
              style: const TextStyle(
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

  /// Builds a titled section of fields driven by [widget.fieldOptions].
  /// For each key in [fieldKeys], looks up the matching entry in fieldOptions
  /// and renders the appropriate widget based on its type (select/radio/text).
  List<Widget> _buildFieldOptionsSection({
    required String sectionTitle,
    required List<_FieldKeyMeta> fieldKeys,
  }) {
    final List<Widget> widgets = [
      const SizedBox(height: 20),
      Text(
        sectionTitle == 'Engine and Transmission'
            ? 'engine_and_transmission'.t(fallback: 'Engine and Transmission')
            : sectionTitle == 'Suspension, Steering and brakes'
            ? 'suspension_steering_brakes'.t(
                fallback: 'Suspension, Steering and brakes',
              )
            : sectionTitle,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: Color(0xFF2D2F3A),
        ),
      ),
      const SizedBox(height: 15),
    ];

    for (final meta in fieldKeys) {
      final fieldData = widget.fieldOptions[meta.key];
      final String type =
          (fieldData is Map ? fieldData['type']?.toString() : null) ?? 'text';
      String fieldName =
          (fieldData is Map ? fieldData['name']?.toString() : null) ?? '';
      if (fieldName.isEmpty) {
        // Fall back to a default parameter name mapping (e.g. advance[shock_absorbers_type])
        fieldName = 'advance[${meta.key}]';
      }
      final List<dynamic> values =
          (fieldData is Map && fieldData['values'] is List)
          ? fieldData['values'] as List<dynamic>
          : [];

      final bool isRadioField =
          type == 'radio' ||
          meta.key == 'no_of_doors' ||
          meta.key == 'clutch_type' ||
          meta.key == 'top_speed' ||
          meta.key == 'turbo_charger' ||
          meta.key == 'super_charge';

      List<dynamic> activeValues = List.from(values);
      if (isRadioField && activeValues.isEmpty) {
        if (meta.key == 'no_of_doors') {
          activeValues = const [
            {'key': '2', 'name': '2', 'value': '2'},
            {'key': '3', 'name': '3', 'value': '3'},
            {'key': '4', 'name': '4', 'value': '4'},
            {'key': '5', 'name': '5', 'value': '5'},
          ];
        } else if (meta.key == 'clutch_type') {
          activeValues = [
            {
              'key': 'Manual',
              'name': 'manual'.t(fallback: 'Manual'),
              'value': 'Manual',
            },
            {
              'key': 'Automatic',
              'name': 'automatic'.t(fallback: 'Automatic'),
              'value': 'Automatic',
            },
          ];
        } else if (meta.key == 'turbo_charger' || meta.key == 'super_charge') {
          activeValues = [
            {'key': 'yes', 'name': 'yes'.t(fallback: 'Yes'), 'value': 'yes'},
            {'key': 'no', 'name': 'no'.t(fallback: 'No'), 'value': 'no'},
          ];
        } else if (meta.key == 'top_speed') {
          activeValues = const [
            {'key': '150 km/h', 'name': '150 km/h', 'value': '150 km/h'},
            {'key': '180 km/h', 'name': '180 km/h', 'value': '180 km/h'},
            {'key': '200 km/h', 'name': '200 km/h', 'value': '200 km/h'},
            {'key': '220 km/h', 'name': '220 km/h', 'value': '220 km/h'},
          ];
        }
      }

      // Resolve the prefilled value: project_fields_data stores values under the
      // raw snake_case key (e.g. "clutch_type"), but fieldName is the API param
      // form name (e.g. "advance[clutch_type]"). Sync the raw-key value into the
      // fieldName key so builders that read selectedValues[fieldName] will find it.
      if (!widget.selectedValues.containsKey(fieldName) ||
          (widget.selectedValues[fieldName]?.toString().isEmpty ?? true)) {
        final rawValue = widget.selectedValues[meta.key];
        if (rawValue != null && rawValue.toString().isNotEmpty) {
          widget.selectedValues[fieldName] = rawValue;
        }
      }

      Widget fieldWidget;
      if (isRadioField && activeValues.isNotEmpty) {
        fieldWidget = _buildDynamicRadioField(
          label: meta.label,
          name: fieldName,
          values: activeValues,
          isRequired: false,
        );
      } else if (type == 'select' && activeValues.isNotEmpty) {
        fieldWidget = _buildDynamicSelectField(
          label: meta.label,
          name: fieldName,
          values: activeValues,
          isRequired: false,
        );
      } else {
        // 'text', unknown type, or select/radio with no values → free-text input
        fieldWidget = _buildDynamicTextField(
          label: meta.label,
          name: fieldName,
          initialValue:
              widget.selectedValues[fieldName]?.toString() ??
              widget.selectedValues[meta.key]?.toString(),
          isRequired: false,
        );
      }

      widgets.add(fieldWidget);
      widgets.add(const SizedBox(height: 15));
    }

    return widgets;
  }
}

/// Simple metadata holder for field_options section builder.
class _FieldKeyMeta {
  final String key;
  final String label;
  const _FieldKeyMeta({required this.key, required this.label});
}
