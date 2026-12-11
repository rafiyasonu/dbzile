import 'package:flutter/material.dart';
import 'package:dbzile/features/postad/presentation/pages/all_car_details.dart';
import 'package:dbzile/utils/translation_service.dart';


class SellCarFeaturesPage extends StatefulWidget {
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

  const SellCarFeaturesPage({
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
  State<SellCarFeaturesPage> createState() => _SellCarFeaturesPageState();
}

class _SellCarFeaturesPageState extends State<SellCarFeaturesPage> {
  final Map<String, String> _errors = {};
  final String _selectedTab = 'Features';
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

  bool _isFeaturesField(Map<String, dynamic> field) {
    final label = (field['label']?.toString() ?? '').toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final name = (field['name']?.toString() ?? '').toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );

    final List<String> featureKeywords = ['safety', 'interior'];

    return featureKeywords.any(
      (keyword) => label.contains(keyword) || name.contains(keyword),
    );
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
                    Text(
                      'car_features'.t(fallback: 'Car Features'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'enter_car_features_sell_desc'.t(fallback: 'Enter your car features for sell'),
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
              'step_4_of_5'.t(fallback: 'Step 4 of 5'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'features'.t(fallback: 'Features'),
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
              width: MediaQuery.of(context).size.width * 0.8,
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

    final featuresFields = widget.staticFields.where((field) {
      if (field is! Map) return false;
      return _isFeaturesField(Map<String, dynamic>.from(field));
    }).toList();

    if (featuresFields.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Text(
            'no_feature_fields_found'.t(fallback: 'No feature fields found.'),
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...featuresFields.map<Widget>((field) {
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
            case 'checkbox_group':
              return Column(
                children: [
                  _buildCheckboxGroupField(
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
        }),

        // --- Dynamic Exterior Section ---
        ..._buildFieldOptionsSection(
          sectionTitle: 'Exterior',
          fieldKeys: [
            _FieldKeyMeta(key: 'hdlmp_wshrs', label: 'Headlamp Washers'),
            _FieldKeyMeta(key: 'led_drls', label: 'LED DRLs'),
            _FieldKeyMeta(key: 'rear_spoiler', label: 'Rear Spoiler'),
            _FieldKeyMeta(key: 'alloy_wheels', label: 'Alloy Wheels'),
            _FieldKeyMeta(key: 'led_hdlmps', label: 'LED Headlamps'),
            _FieldKeyMeta(key: 'intgrtd_antnne', label: 'Integrated Antenna'),
            _FieldKeyMeta(key: 'led_taillights', label: 'LED Taillights'),
            _FieldKeyMeta(key: 'htd_wing_tailer', label: 'Heated Wing Mirror'),
            _FieldKeyMeta(key: 'color', label: 'Color'),
            _FieldKeyMeta(
              key: 'dy_nght_rear_vw_mr',
              label: 'Day & Night Rear View Mirror',
            ),
            _FieldKeyMeta(key: 'adjustbl_hdlmp', label: 'Adjustable Headlamps'),
            _FieldKeyMeta(key: 'sun_roof', label: 'Sun Roof'),
          ],
        ),

        // --- Dynamic Interior Section ---
        ..._buildFieldOptionsSection(
          sectionTitle: 'Interior',
          fieldKeys: [
            _FieldKeyMeta(
              key: 'elec_multi_trip',
              label: 'Electronic Multi-Tripmeter',
            ),
            _FieldKeyMeta(
              key: 'lthr_wrppd_strng',
              label: 'Leather Wrapped Steering Wheel',
            ),
            _FieldKeyMeta(key: 'digital_clock', label: 'Digital Clock'),
            _FieldKeyMeta(key: 'tachometer', label: 'Tachometer'),
          ],
        ),

        // --- Static Others Section ---
        const SizedBox(height: 20),
        Text(
          'others'.t(fallback: 'Others'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2D2F3A),
          ),
        ),
        const SizedBox(height: 15),

        // Insurance — Yes / No
        // Sync raw key into param name before building
        ...() {
          const insName = 'basic[insurance]';
          const insRaw = 'insurance';
          if (!(widget.selectedValues.containsKey(insName)) ||
              (widget.selectedValues[insName]?.toString().isEmpty ?? true)) {
            final v = widget.selectedValues[insRaw];
            if (v != null && v.toString().isNotEmpty) {
              widget.selectedValues[insName] = v;
            }
          }
          return [
            _buildDynamicRadioField(
              label: 'insurance'.t(fallback: 'Insurance'),
              name: insName,
              isRequired: false,
              values: [
                {'key': 'yes', 'name': 'yes'.t(fallback: 'Yes'), 'value': 'yes'},
                {'key': 'no', 'name': 'no'.t(fallback: 'No'), 'value': 'no'},
              ],
            ),
          ];
        }(),
        const SizedBox(height: 15),

        // Warranty — Yes / No / Does not apply
        ...() {
          const wName = 'advance[warranty]';
          const wRaw = 'warranty';
          if (!(widget.selectedValues.containsKey(wName)) ||
              (widget.selectedValues[wName]?.toString().isEmpty ?? true)) {
            final v = widget.selectedValues[wRaw];
            if (v != null && v.toString().isNotEmpty) {
              widget.selectedValues[wName] = v;
            }
          }
          return [
            _buildDynamicRadioField(
              label: 'warranty'.t(fallback: 'Warranty'),
              name: wName,
              isRequired: false,
              values: [
                {'key': 'yes', 'name': 'yes'.t(fallback: 'Yes'), 'value': 'yes'},
                {'key': 'no', 'name': 'no'.t(fallback: 'No'), 'value': 'no'},
                {
                  'key': 'does_not_apply',
                  'name': 'does_not_apply_label'.t(fallback: 'Does not apply'),
                  'value': 'does_not_apply',
                },
              ],
            ),
          ];
        }(),
        const SizedBox(height: 15),

        // Model Year — year picker
        // Sync raw key
        ...() {
          const mName = 'advance[model_yr]';
          const mRaw = 'model_yr';
          if (!(widget.selectedValues.containsKey(mName)) ||
              (widget.selectedValues[mName]?.toString().isEmpty ?? true)) {
            final v = widget.selectedValues[mRaw];
            if (v != null && v.toString().isNotEmpty) {
              widget.selectedValues[mName] = v;
            }
          }
          return [_buildYearPickerField(label: 'model_year'.t(fallback: 'Model Year'), name: mName)];
        }(),
        const SizedBox(height: 15),

        // RTO — text
        ...() {
          const rName = 'advance[rto]';
          const rRaw = 'rto';
          if (!(widget.selectedValues.containsKey(rName)) ||
              (widget.selectedValues[rName]?.toString().isEmpty ?? true)) {
            final v = widget.selectedValues[rRaw];
            if (v != null && v.toString().isNotEmpty) {
              widget.selectedValues[rName] = v;
            }
          }
          return [
            _buildDynamicTextField(
              label: 'rto'.t(fallback: 'RTO'),
              name: rName,
              initialValue:
                  widget.selectedValues[rName]?.toString() ??
                  widget.selectedValues[rRaw]?.toString(),
              isRequired: false,
            ),
          ];
        }(),
      ],
    );
  }

  /// Builds a titled section of fields driven by [widget.fieldOptions].
  List<Widget> _buildFieldOptionsSection({
    required String sectionTitle,
    required List<_FieldKeyMeta> fieldKeys,
  }) {
    final List<Widget> widgets = [
      const SizedBox(height: 20),
      Text(
        sectionTitle == 'Exterior'
            ? 'exterior'.t(fallback: 'Exterior')
            : sectionTitle == 'Interior'
                ? 'interior'.t(fallback: 'Interior')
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
        fieldName = 'advance[${meta.key}]';
      }
      final List<dynamic> values =
          (fieldData is Map && fieldData['values'] is List)
          ? fieldData['values'] as List<dynamic>
          : [];

      // Sync the raw snake_case value (from project_fields_data) into the API
      // param form name so builders that read selectedValues[fieldName] find it.
      if (!widget.selectedValues.containsKey(fieldName) ||
          (widget.selectedValues[fieldName]?.toString().isEmpty ?? true)) {
        final rawValue = widget.selectedValues[meta.key];
        if (rawValue != null && rawValue.toString().isNotEmpty) {
          widget.selectedValues[fieldName] = rawValue;
        }
      }

      Widget fieldWidget;
      if (meta.key == 'color') {
        fieldWidget = _buildColorPickerField(
          label: meta.label,
          name: fieldName,
        );
      } else if (type == 'radio' && values.isNotEmpty) {
        fieldWidget = _buildDynamicRadioField(
          label: meta.label,
          name: fieldName,
          values: values,
          isRequired: false,
        );
      } else if (type == 'select' && values.isNotEmpty) {
        fieldWidget = _buildDynamicSelectField(
          label: meta.label,
          name: fieldName,
          values: values,
          isRequired: false,
        );
      } else {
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

  // ── Color picker ──────────────────────────────────────────────────────────

  /// Builds a tappable field that opens a color selection bottom-sheet.
  Widget _buildColorPickerField({required String label, required String name}) {
    // Resolve dynamic name and values from fieldOptions if available
    String fieldKey = name;
    if (name.contains('[') && name.contains(']')) {
      fieldKey = name.substring(name.indexOf('[') + 1, name.indexOf(']'));
    }

    final fieldData =
        widget.fieldOptions[fieldKey] ?? widget.fieldOptions[name];
    String actualName = name;
    List<String> colors = [];

    if (fieldData is Map) {
      if (fieldData['name'] != null &&
          fieldData['name'].toString().isNotEmpty) {
        actualName = fieldData['name'].toString();
      }
      if (fieldData['values'] is List) {
        final List<dynamic> vals = fieldData['values'] as List<dynamic>;
        colors = vals
            .map((val) {
              if (val is Map) {
                return val['field_name']?.toString() ??
                    val['name']?.toString() ??
                    val['value']?.toString() ??
                    val['key']?.toString() ??
                    '';
              }
              return val.toString();
            })
            .where((s) => s.isNotEmpty)
            .toList();
      }
    }

    if (colors.isEmpty) {
      colors = const [
        'White',
        'Black',
        'Silver',
        'Grey',
        'Red',
        'Blue',
        'Brown',
        'Gold',
        'Green',
        'Orange',
        'Yellow',
        'Bronze',
        'Other',
      ];
    }

    final currentValue = widget.selectedValues[actualName]?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        GestureDetector(
          onTap: () => _showColorBottomSheet(label, actualName, colors),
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
                    currentValue.isEmpty ? '${'select'.t(fallback: 'Select')} $label' : currentValue,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: currentValue.isEmpty
                          ? FontWeight.w500
                          : FontWeight.w600,
                      color: currentValue.isEmpty
                          ? Colors.grey.shade400
                          : const Color(0xFF2D2F3A),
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

  void _showColorBottomSheet(String label, String name, List<String> colors) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.6,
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
                      onTap: () => Navigator.pop(ctx),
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
                  itemCount: colors.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: Colors.grey.shade100,
                  ),
                  itemBuilder: (_, index) {
                    final color = colors[index];
                    final isSelected =
                        widget.selectedValues[name]?.toString() == color;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      title: Text(
                        color,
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
                          widget.selectedValues[name] = color;
                        });
                        Navigator.pop(ctx);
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

  // ── Year picker ──────────────────────────────────────────────────────────

  /// Builds a tappable field that opens a year selection bottom-sheet.
  Widget _buildYearPickerField({required String label, required String name}) {
    // Resolve dynamic name and values from fieldOptions if available
    String fieldKey = name;
    if (name.contains('[') && name.contains(']')) {
      fieldKey = name.substring(name.indexOf('[') + 1, name.indexOf(']'));
    }

    final fieldData =
        widget.fieldOptions[fieldKey] ?? widget.fieldOptions[name];
    String actualName = name;
    // Store as list of {key, display} pairs to handle duplicate display names
    List<Map<String, String>> yearEntries = [];

    if (fieldData is Map) {
      if (fieldData['name'] != null &&
          fieldData['name'].toString().isNotEmpty) {
        actualName = fieldData['name'].toString();
      }
      if (fieldData['values'] is List) {
        final List<dynamic> vals = fieldData['values'] as List<dynamic>;
        for (int i = 0; i < vals.length; i++) {
          final val = vals[i];
          String key = '';
          String display = '';
          if (val is Map) {
            key =
                val['field_id']?.toString() ??
                val['id']?.toString() ??
                val['key']?.toString() ??
                val['value']?.toString() ??
                '';
            display =
                val['field_name']?.toString() ??
                val['name']?.toString() ??
                val['value']?.toString() ??
                val['key']?.toString() ??
                '';
          } else {
            key = val.toString();
            display = val.toString();
          }
          // Fallback unique key using index if key is empty or duplicated
          if (key.isEmpty) key = '$i';
          if (display.isNotEmpty) {
            yearEntries.add({'key': key, 'display': display});
          }
        }
      }
    }

    if (yearEntries.isEmpty) {
      yearEntries = List.generate(DateTime.now().year - 1969, (i) {
        final yr = (DateTime.now().year - i).toString();
        return {'key': yr, 'display': yr};
      });
    }

    final currentKey = widget.selectedValues[actualName]?.toString() ?? '';
    // Display value for the selected key
    final selectedEntry = yearEntries.firstWhere(
      (e) => e['key'] == currentKey,
      orElse: () => {},
    );
    final displayValue = selectedEntry.isNotEmpty
        ? selectedEntry['display']!
        : currentKey;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        GestureDetector(
          onTap: () => _showYearBottomSheet(label, actualName, yearEntries),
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
                    currentKey.isEmpty ? '${'select'.t(fallback: 'Select')} $label' : displayValue,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: currentKey.isEmpty
                          ? FontWeight.w500
                          : FontWeight.w600,
                      color: currentKey.isEmpty
                          ? Colors.grey.shade400
                          : const Color(0xFF2D2F3A),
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

  void _showYearBottomSheet(
    String label,
    String name,
    List<Map<String, String>> yearEntries,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.6,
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
                      onTap: () => Navigator.pop(ctx),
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
                  itemCount: yearEntries.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: Colors.grey.shade100,
                  ),
                  itemBuilder: (_, index) {
                    final entry = yearEntries[index];
                    final entryKey = entry['key']!;
                    final entryDisplay = entry['display']!;
                    // Compare by unique key, not display string
                    final isSelected =
                        widget.selectedValues[name]?.toString() == entryKey;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      title: Text(
                        entryDisplay,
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
                              size: 22,
                            )
                          : Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1.5,
                                ),
                              ),
                            ),
                      onTap: () {
                        setState(() {
                          // Save the unique key, not the display string
                          widget.selectedValues[name] = entryKey;
                        });
                        Navigator.pop(ctx);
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

  Widget _buildDynamicSelectField({
    required String label,
    required String name,
    required List<dynamic> values,
    required bool isRequired,
  }) {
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

    // Determine currently selected option display value
    final selectedOption = options.firstWhere(
      (opt) => opt['key'] == currentValue || opt['display'] == currentValue,
      orElse: () => {},
    );
    final String? selectVal = selectedOption.isNotEmpty
        ? selectedOption['key']
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<String>(
              value: selectVal,
              hint: Text(
                '${'select'.t(fallback: 'Select')} $label',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              items: options.map((opt) {
                return DropdownMenuItem<String>(
                  value: opt['key'],
                  child: Text(
                    opt['display']!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  widget.selectedValues[name] = val ?? '';
                });
              },
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: Colors.grey.shade600,
              ),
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
                    val['key']?.toString() ?? val['value']?.toString() ?? '';
                optDisplay =
                    val['name']?.toString() ?? val['value']?.toString() ?? '';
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

  Widget _buildCheckboxGroupField({
    required String label,
    required String name,
    required List<dynamic> values,
    required bool isRequired,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(isRequired ? '$label*' : label),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 4.2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: values.length,
          itemBuilder: (context, index) {
            final val = values[index];
            String optKey = '';
            String optDisplay = '';
            if (val is Map) {
              optKey = val['key']?.toString() ?? val['field']?.toString() ?? '';
              optDisplay =
                  val['name']?.toString() ?? val['value']?.toString() ?? '';
              optDisplay = optDisplay.replaceAll('&amp;', '&');
            } else {
              optKey = val.toString();
              optDisplay = val.toString();
            }

            final isChecked = widget.selectedValues[optKey] == 'yes';

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isChecked) {
                    widget.selectedValues.remove(optKey);
                  } else {
                    widget.selectedValues[optKey] = 'yes';
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBFBFB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isChecked ? Colors.green : Colors.grey.shade200,
                    width: isChecked ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isChecked ? Colors.green : Colors.white,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: isChecked
                              ? Colors.green
                              : Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      child: isChecked
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 13,
                            )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        optDisplay,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isChecked
                              ? Colors.green
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // Validate required feature fields before proceeding
  bool _validateRequiredFields() {
    setState(() {
      _errors.clear();
    });
    bool isValid = true;
    for (var field in widget.staticFields) {
      if (field is! Map) continue;
      final mapField = Map<String, dynamic>.from(field);
      if (!_isFeaturesField(mapField)) continue;
      final String name = mapField['name']?.toString() ?? '';
      final String label = mapField['label']?.toString() ?? 'Required field';
      final bool isRequired =
          mapField['is_required'] == 1 ||
          mapField['is_required'] == '1' ||
          mapField['is_required'] == true;
      final val = widget.selectedValues[name];
      if (isRequired) {
        if (val == null || val.toString().trim().isEmpty) {
          setState(() {
            _errors[name] = '${'please_enter'.t(fallback: 'Please enter')} $label';
          });
          isValid = false;
        }
      }
    }
    return isValid;
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 18, 15, 24),
      decoration: const BoxDecoration(color: Colors.white),
      child: GestureDetector(
        onTap: () {
          if (!_validateRequiredFields()) return;
          debugPrint('--- SUBMITTED DATA ---');
          debugPrint('Category Key: ${widget.categoryKey}');
          debugPrint('Selected Brand Key: ${widget.selectedBrandKey}');
          debugPrint('Selected Model Key: ${widget.selectedModelKey}');
          debugPrint('Selected Values: ${widget.selectedValues}');
          debugPrint('Car Images: ${widget.carImages}');
          debugPrint('----------------------');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AllCarDetailsPage(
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
}

/// Simple metadata holder for field_options section builder.
class _FieldKeyMeta {
  final String key;
  final String label;
  const _FieldKeyMeta({required this.key, required this.label});
}
