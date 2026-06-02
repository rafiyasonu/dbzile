import 'package:flutter/material.dart';
import 'preview_listing_page.dart';

class AllCarDetailsPage extends StatefulWidget {
  final String? categoryKey;
  final String? selectedBrandKey;
  final String? selectedModelKey;
  final List<dynamic> staticFields;
  final Map<String, dynamic> selectedValues;
  final List<dynamic>? carImages;
  final Map<String, dynamic> fieldOptions;

  const AllCarDetailsPage({
    super.key,
    this.categoryKey,
    this.selectedBrandKey,
    this.selectedModelKey,
    required this.staticFields,
    required this.selectedValues,
    this.carImages,
    this.fieldOptions = const {},
  });

  @override
  State<AllCarDetailsPage> createState() => _AllCarDetailsPageState();
}

class _AllCarDetailsPageState extends State<AllCarDetailsPage> {
  String? get categoryKey => widget.categoryKey;
  String? get selectedBrandKey => widget.selectedBrandKey;
  String? get selectedModelKey => widget.selectedModelKey;
  List<dynamic> get staticFields => widget.staticFields;
  Map<String, dynamic> get selectedValues => widget.selectedValues;
  List<dynamic>? get carImages => widget.carImages;
  Map<String, dynamic> get fieldOptions => widget.fieldOptions;

  String _getValue(List<String> keywords, {required String defaultValue}) {
    for (var field in staticFields) {
      if (field is! Map) continue;
      final mapField = Map<String, dynamic>.from(field);
      final String name = mapField['name']?.toString() ?? '';
      final String label = mapField['label']?.toString() ?? '';

      final bool matches = keywords.any((kw) {
        final lowerKw = kw.toLowerCase();
        return name.toLowerCase().contains(lowerKw) ||
            label.toLowerCase().contains(lowerKw);
      });

      if (matches) {
        final val = selectedValues[name];
        if (val != null && val.toString().trim().isNotEmpty) {
          return val.toString();
        }
      }
    }

    // Fallback: search selectedValues keys directly
    for (var entry in selectedValues.entries) {
      final key = entry.key.toLowerCase();
      final bool matchesDirect = keywords.any(
        (kw) => key.contains(kw.toLowerCase()),
      );
      if (matchesDirect &&
          entry.value != null &&
          entry.value.toString().trim().isNotEmpty) {
        return entry.value.toString();
      }
    }

    return defaultValue;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildProgressIndicator(context),
                    const SizedBox(height: 24),
                    _buildTabs(),
                    const SizedBox(height: 24),
                    _buildCarInfoSection(context),
                    const SizedBox(height: 24),
                    _buildEngineTransmissionSection(context),
                    const SizedBox(height: 24),
                    _buildFuelPerformanceSection(context),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios,
                size: 18,
                color: Color(0xFF2D2F3A),
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Sell Your Car',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1C2B),
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step 5 of 5',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
            Text(
              'Preview',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFFF4B2B),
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
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Container(
              height: 4,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTabs() {
    final List<String> tabs = [
      'Car Info',
      'Details',
      'Specifications',
      'Features',
      'Preview',
    ];
    String selectedTab = 'Preview';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          final isSelected = selectedTab == tab;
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

  void _showEditBottomSheet(
    BuildContext context, {
    required String title,
    required List<dynamic> fields,
    bool includePrice = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                            'Edit $title',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D2F3A),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (includePrice) ...[
                              _buildBottomSheetPriceField(setBottomSheetState),
                              const SizedBox(height: 20),
                            ],
                            ...fields.map((field) {
                              if (field is! Map) return const SizedBox.shrink();
                              final String label =
                                  field['label']?.toString() ?? '';
                              final String name =
                                  field['name']?.toString() ?? '';
                              final String type =
                                  field['type']?.toString() ?? 'text';
                              final List<dynamic> values =
                                  field['values'] is List
                                  ? field['values']
                                  : [];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: _buildBottomSheetField(
                                  label: label,
                                  name: name,
                                  type: type,
                                  values: values,
                                  setBottomSheetState: setBottomSheetState,
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: GestureDetector(
                        onTap: () {
                          // Save changes & refresh the main screen
                          setState(() {});
                          Navigator.pop(context);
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
                              'Save Changes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomSheetPriceField(
    void Function(void Function()) setBottomSheetState,
  ) {
    final priceVal = selectedValues['price']?.toString() ?? '';
    final currencyVal = selectedValues['price_currency']?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Price',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D2F3A),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (currencyVal.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBFBFB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  currencyVal,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFBFBFB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: TextFormField(
                  initialValue: priceVal,
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    setBottomSheetState(() {
                      selectedValues['price'] = val;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: 'Enter Price',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomSheetField({
    required String label,
    required String name,
    required String type,
    required List<dynamic> values,
    required void Function(void Function()) setBottomSheetState,
  }) {
    final currentValue = selectedValues[name]?.toString() ?? '';
    final lowercaseLabel = label.toLowerCase();
    final lowercaseName = name.toLowerCase();

    final bool isCheckbox =
        type == 'checkbox' ||
        ((lowercaseName.contains('super') ||
                lowercaseLabel.contains('super') ||
                lowercaseName.contains('charge') ||
                lowercaseLabel.contains('charge')) &&
            !lowercaseName.contains('turbo') &&
            !lowercaseLabel.contains('turbo') &&
            !lowercaseName.contains('charger') &&
            !lowercaseLabel.contains('charger'));

    if (isCheckbox) {
      final bool isChecked =
          currentValue.toLowerCase() == 'yes' ||
          currentValue == 'true' ||
          currentValue == '1';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              setBottomSheetState(() {
                if (isChecked) {
                  selectedValues[name] = 'No';
                } else {
                  selectedValues[name] = 'Yes';
                }
              });
            },
            child: Row(
              children: [
                Checkbox(
                  value: isChecked,
                  activeColor: Colors.green,
                  onChanged: (bool? checked) {
                    setBottomSheetState(() {
                      selectedValues[name] = (checked == true) ? 'Yes' : 'No';
                    });
                  },
                ),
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

    final bool isRadio =
        type == 'radio' ||
        type == 'checkbox_group' ||
        (lowercaseLabel.contains('fuel') &&
            !lowercaseLabel.contains('capacity') &&
            !lowercaseLabel.contains('supply') &&
            !lowercaseLabel.contains('system') &&
            !lowercaseLabel.contains('tank')) ||
        (lowercaseName.contains('fuel') &&
            !lowercaseName.contains('capacity') &&
            !lowercaseName.contains('supply') &&
            !lowercaseName.contains('system') &&
            !lowercaseName.contains('tank')) ||
        lowercaseLabel.contains('transmission') ||
        lowercaseName.contains('transmission') ||
        lowercaseLabel.contains('owner') ||
        lowercaseName.contains('owner') ||
        lowercaseLabel.contains('posted as') ||
        lowercaseName.contains('posted as') ||
        lowercaseLabel.contains('posted_as') ||
        lowercaseName.contains('posted_as') ||
        lowercaseLabel.contains('safety') ||
        lowercaseName.contains('safety') ||
        lowercaseLabel.contains('interior') ||
        lowercaseName.contains('interior') ||
        lowercaseLabel.contains('feature') ||
        lowercaseName.contains('feature') ||
        lowercaseLabel.contains('doors') ||
        lowercaseName.contains('doors') ||
        lowercaseLabel.contains('clutch') ||
        lowercaseName.contains('clutch') ||
        lowercaseLabel.contains('speed') ||
        lowercaseName.contains('speed') ||
        lowercaseLabel.contains('turbo') ||
        lowercaseName.contains('turbo') ||
        lowercaseLabel.contains('charger') ||
        lowercaseName.contains('charger');

    if (isRadio) {
      final List<Map<String, String>> options = [];
      for (var val in values) {
        String optKey = '';
        String optDisplay = '';
        if (val is Map) {
          optKey =
              val['field_id']?.toString() ??
              val['key']?.toString() ??
              val['value']?.toString() ??
              val['id']?.toString() ??
              val['name']?.toString() ??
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
        if (optKey.isNotEmpty) {
          options.add({'key': optKey, 'value': optDisplay});
        }
      }

      if (options.isEmpty) {
        if (lowercaseLabel.contains('fuel') || lowercaseName.contains('fuel')) {
          options.addAll([
            {'key': 'Petrol', 'value': 'Petrol'},
            {'key': 'Diesel', 'value': 'Diesel'},
            {'key': 'CNG', 'value': 'CNG'},
            {'key': 'Electric', 'value': 'Electric'},
            {'key': 'Hybrid', 'value': 'Hybrid'},
          ]);
        } else if (lowercaseLabel.contains('transmission') ||
            lowercaseName.contains('transmission')) {
          options.addAll([
            {'key': 'Manual', 'value': 'Manual'},
            {'key': 'Automatic', 'value': 'Automatic'},
          ]);
        } else if (lowercaseLabel.contains('owner') ||
            lowercaseName.contains('owner')) {
          options.addAll([
            {'key': '1st', 'value': '1st'},
            {'key': '2nd', 'value': '2nd'},
            {'key': '3rd', 'value': '3rd'},
            {'key': '4th', 'value': '4th'},
            {'key': '4+', 'value': '4+'},
          ]);
        } else if (lowercaseLabel.contains('posted') ||
            lowercaseName.contains('posted')) {
          options.addAll([
            {'key': 'Individual', 'value': 'Individual'},
            {'key': 'Dealer', 'value': 'Dealer'},
          ]);
        } else if (lowercaseLabel.contains('turbo') ||
            lowercaseName.contains('turbo') ||
            lowercaseLabel.contains('charger') ||
            lowercaseName.contains('charger')) {
          options.addAll([
            {'key': 'Yes', 'value': 'Yes'},
            {'key': 'No', 'value': 'No'},
          ]);
        }
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.map<Widget>((opt) {
                final optKey = opt['key']!;
                final optDisplay = opt['value']!;
                final isSelected = currentValue == optKey;

                return GestureDetector(
                  onTap: () {
                    setBottomSheetState(() {
                      selectedValues[name] = optKey;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFFFBFBFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey.shade200,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Text(
                      optDisplay,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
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

    if (type == 'select') {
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
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: const Color(0xFFFBFBFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                value: selectVal,
                hint: Text(
                  'Select $label',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.grey.shade600,
                ),
                items: options.map((opt) {
                  return DropdownMenuItem<String>(
                    value: opt['key'],
                    child: Text(
                      opt['display']!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setBottomSheetState(() {
                    selectedValues[name] = val ?? '';
                  });
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D2F3A),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextFormField(
            initialValue: currentValue,
            keyboardType:
                (name.toLowerCase().contains('km') ||
                    name.toLowerCase().contains('price'))
                ? TextInputType.number
                : TextInputType.text,
            onChanged: (val) {
              setBottomSheetState(() {
                selectedValues[name] = val;
              });
            },
            decoration: InputDecoration(
              hintText: 'Enter $label',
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

  IconData _getIconForField(String name, String label) {
    final n = name.toLowerCase();
    final l = label.toLowerCase();

    if (n.contains('price')) return Icons.attach_money;
    if (n.contains('km') ||
        l.contains('km') ||
        n.contains('mile') ||
        l.contains('mile'))
      return Icons.speed;
    if (n.contains('year') ||
        l.contains('year') ||
        n.contains('reg') ||
        l.contains('reg'))
      return Icons.calendar_today;
    if (n.contains('owner') || l.contains('owner')) return Icons.people_outline;
    if (n.contains('fuel') || l.contains('fuel'))
      return Icons.local_gas_station;
    if (n.contains('transmission') ||
        l.contains('transmission') ||
        n.contains('gear') ||
        l.contains('gear'))
      return Icons.settings;
    if (n.contains('color') || l.contains('color')) return Icons.color_lens;
    if (n.contains('engine') ||
        l.contains('engine') ||
        n.contains('cc') ||
        l.contains('cc'))
      return Icons.bolt;
    if (n.contains('phone') ||
        l.contains('phone') ||
        n.contains('mobile') ||
        l.contains('mobile') ||
        n.contains('whatsapp') ||
        l.contains('whatsapp'))
      return Icons.phone;
    if (n.contains('location') ||
        l.contains('location') ||
        n.contains('city') ||
        l.contains('city') ||
        n.contains('address') ||
        l.contains('address'))
      return Icons.location_on;

    return Icons.drive_eta;
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFFFF4B2B)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1C2B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCarInfoSection(BuildContext context) {
    final detailsFields = staticFields.where((field) {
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

    // Extract price and currency
    final priceVal = selectedValues['price']?.toString() ?? '';
    final currencyVal = selectedValues['price_currency']?.toString() ?? '';
    final hasPrice = priceVal.trim().isNotEmpty;

    // Collect all detail items to layout in 2 columns
    final List<Widget> items = [];

    if (hasPrice) {
      items.add(
        _buildDetailItem(
          icon: Icons.attach_money,
          label: 'Price',
          value: currencyVal.isNotEmpty ? '$currencyVal $priceVal' : priceVal,
        ),
      );
    }

    for (var field in detailsFields) {
      if (field is! Map) continue;
      final String label = field['label']?.toString() ?? '';
      final String name = field['name']?.toString() ?? '';
      final val = selectedValues[name]?.toString() ?? 'N/A';

      String displayVal = val;
      if (val != 'N/A' && val.isNotEmpty) {
        final dynamic valuesList = field['values'];
        if (valuesList is List) {
          final matchedOption = valuesList.firstWhere((item) {
            if (item is Map) {
              final itemId =
                  item['field_id']?.toString() ??
                  item['key']?.toString() ??
                  item['value']?.toString() ??
                  item['id']?.toString() ??
                  '';
              return itemId == val;
            }
            return item.toString() == val;
          }, orElse: () => null);

          if (matchedOption != null) {
            if (matchedOption is Map) {
              displayVal =
                  matchedOption['field_name']?.toString() ??
                  matchedOption['name']?.toString() ??
                  matchedOption['value']?.toString() ??
                  val;
            } else {
              displayVal = matchedOption.toString();
            }
          }
        }
      }

      if (displayVal != 'N/A' &&
          (name.toLowerCase().contains('km') ||
              label.toLowerCase().contains('km'))) {
        displayVal = '$displayVal km';
      }

      items.add(
        _buildDetailItem(
          icon: _getIconForField(name, label),
          label: label,
          value: displayVal,
        ),
      );
    }

    final List<Widget> rows = [];
    for (int i = 0; i < items.length; i += 2) {
      final isLastSingle = (i + 1) == items.length;
      rows.add(
        Row(
          children: [
            Expanded(child: items[i]),
            const SizedBox(width: 16),
            Expanded(
              child: isLastSingle ? const SizedBox.shrink() : items[i + 1],
            ),
          ],
        ),
      );
      if (i + 2 < items.length) {
        rows.add(const SizedBox(height: 16));
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4B2B),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Car Basic Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1C2B),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showEditBottomSheet(
                    context,
                    title: 'Basic Details',
                    fields: detailsFields,
                    includePrice: true,
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: Color(0xFFFF4B2B),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          const SizedBox(height: 5),
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rows,
              ),
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildSpecItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFFFF4B2B)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1C2B),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEngineTransmissionSection(BuildContext context) {
    final specKeys = [
      'gearbox',
      'acceleration',
      'super_charge',
      'supercharge',
      'steering_column',
      'length',
      'height',
      'seating_capacity',
      'width',
      'ground_clearance_unladen',
      'no_of_doors',
      'wheel_size_rear',
      'fuel_tank_capacity',
      'valves_cylinder',
      'valve_configuration',
      'no_of_cynlinder',
      'no_of_cylinder',
      'engine_type',
      'fuel_supply_system',
      'displacement',
      'turbo_charger',
      'max_torque',
      'clutch_type',
      'turning_radius',
      'front_suspension',
      'rear_suspension',
      'front_brake_typ',
      'front_brake_type',
      'rear_brake_typ',
      'rear_brake_type',
      'shock_absorbers_type',
      'emission_norm_compliance',
      'top_speed',
    ];

    final List<Map<String, dynamic>> allSpecFields = [];
    final Set<String> seenLabels = {};
    for (final key in specKeys) {
      String foundName = '';
      if (selectedValues.containsKey('basic[$key]')) {
        foundName = 'basic[$key]';
      } else if (selectedValues.containsKey('advance[$key]')) {
        foundName = 'advance[$key]';
      } else if (selectedValues.containsKey(key)) {
        foundName = key;
      }
      if (foundName.isEmpty) {
        foundName = 'advance[$key]';
      }

      final staticField = staticFields.firstWhere(
        (field) =>
            field is Map &&
            (field['name'] == foundName ||
                field['name'] == key ||
                field['name'] == 'basic[$key]'),
        orElse: () => null,
      );

      if (staticField is Map) {
        final Map<String, dynamic> modifiedField = Map<String, dynamic>.from(
          staticField,
        );
        String label = modifiedField['label']?.toString() ?? '';
        if (label == 'Front Brake Typ') label = 'Front Brake Type';
        if (label == 'Rear Brake Typ') label = 'Rear Brake Type';
        modifiedField['label'] = label;

        String normLabel = label.toLowerCase().replaceAll(
          RegExp(r'[^a-z0-9]'),
          '',
        );
        normLabel = normLabel.replaceAll('cynlinder', 'cylinder');
        if (normLabel.endsWith('typ')) {
          normLabel = '${normLabel}e';
        }

        if (normLabel.isNotEmpty) {
          if (seenLabels.contains(normLabel)) {
            continue;
          }
          seenLabels.add(normLabel);
        }
        allSpecFields.add(modifiedField);
      } else {
        final fieldData =
            widget.fieldOptions[key] ?? widget.fieldOptions[foundName];
        String label = key.replaceAll('_', ' ');
        label = label
            .split(' ')
            .map((word) {
              if (word.isEmpty) return '';
              return word[0].toUpperCase() + word.substring(1);
            })
            .join(' ');

        if (label.toLowerCase() == 'rto') label = 'RTO';
        if (label.toLowerCase() == 'km') label = 'KM';
        if (label == 'Front Brake Typ') label = 'Front Brake Type';
        if (label == 'Rear Brake Typ') label = 'Rear Brake Type';

        String normLabel = label.toLowerCase().replaceAll(
          RegExp(r'[^a-z0-9]'),
          '',
        );
        normLabel = normLabel.replaceAll('cynlinder', 'cylinder');
        if (normLabel.endsWith('typ')) {
          normLabel = '${normLabel}e';
        }

        if (normLabel.isNotEmpty) {
          if (seenLabels.contains(normLabel)) {
            continue;
          }
          seenLabels.add(normLabel);
        }

        allSpecFields.add({
          'name': (fieldData is Map && fieldData['name'] != null)
              ? fieldData['name'].toString()
              : foundName,
          'label': label,
          'type': (fieldData is Map && fieldData['type'] != null)
              ? fieldData['type'].toString()
              : 'text',
          'values': (fieldData is Map && fieldData['values'] is List)
              ? fieldData['values'] as List<dynamic>
              : [],
        });
      }
    }

    final List<Widget> items = [];

    for (final key in specKeys) {
      String foundName = '';
      String val = '';
      if (selectedValues.containsKey('basic[$key]')) {
        foundName = 'basic[$key]';
        val = selectedValues['basic[$key]']?.toString() ?? '';
      } else if (selectedValues.containsKey('advance[$key]')) {
        foundName = 'advance[$key]';
        val = selectedValues['advance[$key]']?.toString() ?? '';
      } else if (selectedValues.containsKey(key)) {
        foundName = key;
        val = selectedValues[key]?.toString() ?? '';
      }

      if (val.trim().isEmpty) continue;

      // Determine default label
      String label = key.replaceAll('_', ' ');
      label = label
          .split(' ')
          .map((word) {
            if (word.isEmpty) return '';
            return word[0].toUpperCase() + word.substring(1);
          })
          .join(' ');

      if (label.toLowerCase() == 'rto') label = 'RTO';
      if (label.toLowerCase() == 'km') label = 'KM';
      if (label == 'Front Brake Typ') label = 'Front Brake Type';
      if (label == 'Rear Brake Typ') label = 'Rear Brake Type';

      List<dynamic> valuesList = [];

      final staticField = staticFields.firstWhere(
        (field) =>
            field is Map &&
            (field['name'] == foundName || field['name'] == key),
        orElse: () => null,
      );
      if (staticField is Map) {
        label = (staticField['label']?.toString() ?? label)
            .replaceAll('Front Brake Typ', 'Front Brake Type')
            .replaceAll('Rear Brake Typ', 'Rear Brake Type');
        if (staticField['values'] is List) {
          valuesList = staticField['values'] as List<dynamic>;
        }
      }

      final fieldData =
          widget.fieldOptions[key] ?? widget.fieldOptions[foundName];
      if (fieldData is Map) {
        if (fieldData['values'] is List) {
          valuesList = fieldData['values'] as List<dynamic>;
        }
      }

      String displayVal = val;
      if (valuesList.isNotEmpty) {
        final matchedOption = valuesList.firstWhere((item) {
          if (item is Map) {
            final itemId =
                item['field_id']?.toString() ??
                item['key']?.toString() ??
                item['value']?.toString() ??
                item['id']?.toString() ??
                '';
            return itemId == val;
          }
          return item.toString() == val;
        }, orElse: () => null);

        if (matchedOption != null) {
          if (matchedOption is Map) {
            displayVal =
                matchedOption['field_name']?.toString() ??
                matchedOption['name']?.toString() ??
                matchedOption['value']?.toString() ??
                val;
          } else {
            displayVal = matchedOption.toString();
          }
        }
      }

      items.add(
        _buildDetailItem(
          icon: _getIconForField(foundName.isNotEmpty ? foundName : key, label),
          label: label,
          value: displayVal,
        ),
      );
    }

    if (items.isEmpty) {
      // Fallback
      items.add(
        _buildDetailItem(
          icon: Icons.bolt,
          label: 'Engine',
          value: _getValue(['engine', 'cc'], defaultValue: '999cc'),
        ),
      );
      items.add(
        _buildDetailItem(
          icon: Icons.offline_bolt,
          label: 'Max Power',
          value: _getValue(['power', 'bhp'], defaultValue: '67 bhp @ 5500 rpm'),
        ),
      );
    }

    final List<Widget> rows = [];
    for (int i = 0; i < items.length; i += 2) {
      final isLastSingle = (i + 1) == items.length;
      rows.add(
        Row(
          children: [
            Expanded(child: items[i]),
            const SizedBox(width: 16),
            Expanded(
              child: isLastSingle ? const SizedBox.shrink() : items[i + 1],
            ),
          ],
        ),
      );
      if (i + 2 < items.length) {
        rows.add(const SizedBox(height: 16));
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4B2B),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Specifications',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1C2B),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showEditBottomSheet(
                    context,
                    title: 'Specifications',
                    fields: allSpecFields,
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: Color(0xFFFF4B2B),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildFuelPerformanceSection(BuildContext context) {
    final featuresFields = staticFields.where((field) {
      if (field is! Map) return false;
      final mapField = Map<String, dynamic>.from(field);

      final label = (mapField['label']?.toString() ?? '')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '');
      final name = (mapField['name']?.toString() ?? '')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '');

      final List<String> featureKeywords = [
        'safety',
        'interior',
        'exterior',
        'comfort',
        'others',
        'kilodrvn',
        'insurance',
        'owner',
        'warranty',
        'regyr',
        'modelyr',
        'rto',
      ];

      return featureKeywords.any(
        (keyword) => label.contains(keyword) || name.contains(keyword),
      );
    }).toList();

    final List<Widget> items = [];

    final featureKeys = [
      'engine_imoblizr',
      'side_airbag',
      'Speed_alert',
      'seat_belt_wrng',
      'spd_snsng_ato_dr_lk',
      'vw_cam',
      'hill_ast',
      'chld_sfty_lck',
      'abs',
      'isofix_chld_st_mount',
      'hdlmp_wshrs',
      'led_drls',
      'rear_spoiler',
      'alloy_wheels',
      'led_hdlmps',
      'intgrtd_antnne',
      'led_taillights',
      'htd_wing_tailer',
      'color',
      'dy_nght_rear_vw_mr',
      'adjustbl_hdlmp',
      'sun_roof',
      'elec_multi_trip',
      'lthr_wrppd_strng',
      'digital_clock',
      'tachometer',
      'srt_stp_btn',
      'adju_hdset',
      'cruise_con',
      'voice_command',
      'rear_ac_vnt',
      'pwr_strng',
      'heater',
      'cntrl_cnsl_armset',
      'lumbar_sprt',
      'vanity_mirr',
      'auto_climt_cntrl',
      'keyls_entry',
      'rer_st_hdst',
      'hds_fre_tlgt',
      'accesry_pwr_otlt',
      'insurance',
      'warranty',
      'model_yr',
      'rto',
    ];

    for (final key in featureKeys) {
      String foundName = '';
      String val = '';
      if (selectedValues.containsKey('basic[$key]')) {
        foundName = 'basic[$key]';
        val = selectedValues['basic[$key]']?.toString() ?? '';
      } else if (selectedValues.containsKey('advance[$key]')) {
        foundName = 'advance[$key]';
        val = selectedValues['advance[$key]']?.toString() ?? '';
      } else if (selectedValues.containsKey(key)) {
        foundName = key;
        val = selectedValues[key]?.toString() ?? '';
      }

      if (val.trim().isEmpty) continue;

      // Determine default label
      String label = key.replaceAll('_', ' ');
      label = label
          .split(' ')
          .map((word) {
            if (word.isEmpty) return '';
            return word[0].toUpperCase() + word.substring(1);
          })
          .join(' ');

      if (label.toLowerCase() == 'rto') label = 'RTO';
      if (label.toLowerCase() == 'km') label = 'KM';

      List<dynamic> valuesList = [];

      final staticField = staticFields.firstWhere(
        (field) =>
            field is Map &&
            (field['name'] == foundName || field['name'] == key),
        orElse: () => null,
      );
      if (staticField is Map) {
        label = staticField['label']?.toString() ?? label;
        if (staticField['values'] is List) {
          valuesList = staticField['values'] as List<dynamic>;
        }
      }

      final fieldData =
          widget.fieldOptions[key] ?? widget.fieldOptions[foundName];
      if (fieldData is Map) {
        if (fieldData['values'] is List) {
          valuesList = fieldData['values'] as List<dynamic>;
        }
      }

      String displayVal = val;
      if (valuesList.isNotEmpty) {
        final matchedOption = valuesList.firstWhere((item) {
          if (item is Map) {
            final itemId =
                item['field_id']?.toString() ??
                item['key']?.toString() ??
                item['value']?.toString() ??
                item['id']?.toString() ??
                '';
            return itemId == val;
          }
          return item.toString() == val;
        }, orElse: () => null);

        if (matchedOption != null) {
          if (matchedOption is Map) {
            displayVal =
                matchedOption['field_name']?.toString() ??
                matchedOption['name']?.toString() ??
                matchedOption['value']?.toString() ??
                val;
          } else {
            displayVal = matchedOption.toString();
          }
        }
      }

      items.add(
        _buildDetailItem(
          icon: _getIconForField(foundName.isNotEmpty ? foundName : key, label),
          label: label,
          value: displayVal,
        ),
      );
    }

    final bool hasFeatures = items.isNotEmpty;

    if (!hasFeatures) {
      return const SizedBox.shrink();
    }

    final List<Widget> rows = [];
    for (int i = 0; i < items.length; i += 2) {
      final isLastSingle = (i + 1) == items.length;
      rows.add(
        Row(
          children: [
            Expanded(child: items[i]),
            const SizedBox(width: 16),
            Expanded(
              child: isLastSingle ? const SizedBox.shrink() : items[i + 1],
            ),
          ],
        ),
      );
      if (i + 2 < items.length) {
        rows.add(const SizedBox(height: 16));
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4B2B),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Features',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1C2B),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showEditBottomSheet(
                    context,
                    title: 'Features',
                    fields: featuresFields,
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: Color(0xFFFF4B2B),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildDimensionsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dimensions & Capacity',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Length',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getValue(['length'], defaultValue: '3845 mm'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1C2B),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Width',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getValue(['width'], defaultValue: '1735 mm'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1C2B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuspensionBrakesSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suspension & Brakes',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Front Suspension',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getValue([
                            'front suspension',
                            'front_suspension',
                          ], defaultValue: 'MacPherson Strut'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1C2B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rear Suspension',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getValue([
                            'rear suspension',
                            'rear_suspension',
                          ], defaultValue: 'Torsion Beam'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1C2B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PreviewListingPage(
                categoryKey: categoryKey,
                selectedBrandKey: selectedBrandKey,
                selectedModelKey: selectedModelKey,
                staticFields: staticFields,
                selectedValues: selectedValues,
                carImages: carImages,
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
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF4B2B).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'Preview Ad',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
