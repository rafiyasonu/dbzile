import 'package:dbzile/features/profile/presentation/pages/payment_method_page.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:dbzile/features/profile/presentation/pages/plans_page.dart';
import 'dart:convert';
import 'package:dbzile/features/postad/presentation/pages/ad_success_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/utils/translation_service.dart';


class PreviewListingPage extends StatelessWidget {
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

  const PreviewListingPage({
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
          final valuesList = mapField['values'];
          if (valuesList is List && valuesList.isNotEmpty) {
            final matchedOption = valuesList.firstWhere((item) {
              if (item is Map) {
                final itemId =
                    item['field_id']?.toString() ??
                    item['key']?.toString() ??
                    item['value']?.toString() ??
                    item['id']?.toString() ??
                    '';
                return itemId == val.toString();
              }
              return item.toString() == val.toString();
            }, orElse: () => null);

            if (matchedOption != null) {
              if (matchedOption is Map) {
                return matchedOption['field_name']?.toString() ??
                    matchedOption['name']?.toString() ??
                    matchedOption['value']?.toString() ??
                    val.toString();
              } else {
                return matchedOption.toString();
              }
            }
          }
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
        final val = entry.value;
        for (var field in staticFields) {
          if (field is! Map) continue;
          final mapField = Map<String, dynamic>.from(field);
          final String name = mapField['name']?.toString() ?? '';
          if (name.toLowerCase() == entry.key.toLowerCase()) {
            final valuesList = mapField['values'];
            if (valuesList is List && valuesList.isNotEmpty) {
              final matchedOption = valuesList.firstWhere((item) {
                if (item is Map) {
                  final itemId =
                      item['field_id']?.toString() ??
                      item['key']?.toString() ??
                      item['value']?.toString() ??
                      item['id']?.toString() ??
                      '';
                  return itemId == val.toString();
                }
                return item.toString() == val.toString();
              }, orElse: () => null);

              if (matchedOption != null) {
                if (matchedOption is Map) {
                  return matchedOption['field_name']?.toString() ??
                      matchedOption['name']?.toString() ??
                      matchedOption['value']?.toString() ??
                      val.toString();
                } else {
                  return matchedOption.toString();
                }
              }
            }
          }
        }
        return val.toString();
      }
    }

    return defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildPreviewCard(),
                    const SizedBox(height: 20),
                    _buildDetailsSection(),
                    const SizedBox(height: 20),
                    _buildKeyFeaturesSection(),
                    const SizedBox(height: 20),
                    _buildLocationSection(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            _buildBottomButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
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
                color: Color(0xFF1A1C2B),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'preview_your_listing'.t(fallback: 'Preview your listing'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1C2B),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'preview_ready_publish_desc'.t(fallback: 'Looks great! Ready to publish?'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    final hasImages = carImages != null && carImages!.isNotEmpty;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: Container(
              height: 180,
              width: double.infinity,
              color: const Color(0xFFE8ECEF),
              child: hasImages
                  ? (() {
                      final firstImage = carImages![0];
                      if (firstImage is Map) {
                        final file = firstImage['file'];
                        if (file is File) {
                          return Image.file(file, fit: BoxFit.cover);
                        } else {
                          final url =
                              firstImage['url'] ?? firstImage['file_url'] ?? '';
                          return Image.network(
                            url.toString(),
                            fit: BoxFit.cover,
                          );
                        }
                      } else if (firstImage is File) {
                        return Image.file(firstImage, fit: BoxFit.cover);
                      } else {
                        return Image.network(
                          firstImage.toString(),
                          fit: BoxFit.cover,
                        );
                      }
                    })()
                  : Image.network(
                      'https://imgd.aeplcdn.com/664x374/n/cw/ec/130591/fronx-exterior-right-front-three-quarter-2.jpeg?isig=0&q=80',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.directions_car,
                            size: 60,
                            color: Color(0xFFB0B8C1),
                          ),
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_getValue(['price_currency', 'currency'], defaultValue: '₹')}${_getValue(['price'], defaultValue: '5,00,000')}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1C2B),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_getValue(['brand'], defaultValue: 'Maruti Suzuki')} ${_getValue(['model'], defaultValue: 'Swift')}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1C2B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_getValue(['year', 'registration_year'], defaultValue: '2019')} • ${_getValue(['km', 'mileage'], defaultValue: '50,000')} km • ${_getValue(['fuel'], defaultValue: 'Petrol')} • ${_getValue(['transmission'], defaultValue: 'Manual')}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'details'.t(fallback: 'Details'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1C2B),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.speed_outlined,
                  label: 'km_driven'.t(fallback: 'KM Driven'),
                  value:
                      '${_getValue(['km', 'mileage'], defaultValue: '50,000')} km',
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.local_gas_station_outlined,
                  label: 'fuel'.t(fallback: 'Fuel'),
                  value: _getValue(['fuel'], defaultValue: 'Petrol'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.person_outline,
                  label: 'owner'.t(fallback: 'Owner'),
                  value: _getValue(['owner'], defaultValue: '1st Owner'),
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.settings_outlined,
                  label: 'transmission'.t(fallback: 'Transmission'),
                  value: _getValue(['transmission'], defaultValue: 'Manual'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 3,
                softWrap: true,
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

  Widget _buildKeyFeaturesSection() {
    final List<Map<String, dynamic>> features = [];
    final Set<String> seenFeatureLabels = {};

    void addFeature(IconData icon, String label) {
      final norm = label.trim().toLowerCase();
      if (norm.isEmpty || norm == 'no' || norm == 'yes') return;
      if (!seenFeatureLabels.contains(norm)) {
        seenFeatureLabels.add(norm);
        features.add({'icon': icon, 'label': label.trim()});
      }
    }

    // 1. Check dynamic fields in staticFields
    for (var field in staticFields) {
      if (field is! Map) continue;
      final String label = field['label']?.toString() ?? '';
      final String name = field['name']?.toString() ?? '';
      final String type = field['type']?.toString() ?? '';

      final lowercaseLabel = label.toLowerCase();
      final lowercaseName = name.toLowerCase();
      final isFeatureField =
          lowercaseLabel.contains('safety') ||
          lowercaseName.contains('safety') ||
          lowercaseLabel.contains('interior') ||
          lowercaseName.contains('interior') ||
          lowercaseLabel.contains('feature') ||
          lowercaseName.contains('feature');

      if (isFeatureField) {
        if (type == 'checkbox_group') {
          final List<dynamic> valuesList = field['values'] is List
              ? field['values'] as List<dynamic>
              : [];
          for (final opt in valuesList) {
            String optKey = '';
            String optDisplay = '';
            if (opt is Map) {
              optKey = opt['key']?.toString() ?? opt['field']?.toString() ?? '';
              optDisplay =
                  opt['name']?.toString() ?? opt['value']?.toString() ?? '';
              optDisplay = optDisplay.replaceAll('&amp;', '&');
            } else {
              optKey = opt.toString();
              optDisplay = opt.toString();
            }

            final isChecked =
                selectedValues[optKey]?.toString().toLowerCase() == 'yes' ||
                selectedValues[optKey] == true ||
                selectedValues[optKey]?.toString() == '1';

            if (isChecked && optDisplay.isNotEmpty) {
              addFeature(
                lowercaseLabel.contains('safety')
                    ? Icons.security
                    : Icons.drive_eta,
                optDisplay,
              );
            }
          }
        } else {
          final val = selectedValues[name]?.toString() ?? '';
          if (val.trim().isNotEmpty && val.toLowerCase() != 'no') {
            String displayVal = val;
            if (val.toLowerCase() == 'yes') {
              displayVal = label;
            }
            addFeature(
              lowercaseLabel.contains('safety')
                  ? Icons.security
                  : Icons.drive_eta,
              displayVal,
            );
          }
        }
      }
    }

    // 2. Check the specific feature keys from sell_car_features_page
    final Map<String, String> extraFeatureKeys = {
      'hdlmp_wshrs': 'Headlamp Washers',
      'led_drls': 'LED DRLs',
      'rear_spoiler': 'Rear Spoiler',
      'alloy_wheels': 'Alloy Wheels',
      'led_hdlmps': 'LED Headlamps',
      'intgrtd_antnne': 'Integrated Antenna',
      'led_taillights': 'LED Taillights',
      'htd_wing_tailer': 'Heated Wing Mirror',
      'dy_nght_rear_vw_mr': 'Day & Night Rear View Mirror',
      'adjustbl_hdlmp': 'Adjustable Headlamps',
      'sun_roof': 'Sun Roof',
      'elec_multi_trip': 'Electronic Multi-Tripmeter',
      'lthr_wrppd_strng': 'Leather Wrapped Steering Wheel',
      'digital_clock': 'Digital Clock',
      'tachometer': 'Tachometer',
    };

    extraFeatureKeys.forEach((key, label) {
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

      final val = selectedValues[foundName]?.toString() ?? '';
      if (val.toLowerCase() == 'yes' || val == 'true' || val == '1') {
        final isSafety = label.toLowerCase().contains('safety');
        addFeature(isSafety ? Icons.security : Icons.drive_eta, label);
      }
    });

    if (features.isEmpty) {
      features.addAll([
        {'icon': Icons.car_repair, 'label': 'ABS'},
        {'icon': Icons.security, 'label': 'Airbags'},
        {'icon': Icons.ac_unit, 'label': 'AC'},
        {'icon': Icons.power_settings_new, 'label': 'Power Windows'},
      ]);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'key_features'.t(fallback: 'Key Features'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1C2B),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: features.map((feature) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      feature['icon'] as IconData,
                      size: 14,
                      color: const Color(0xFFFF4B2B),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      feature['label'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              size: 20,
              color: Color(0xFFFF4B2B),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'location'.t(fallback: 'Location'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF8E8E93),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _getValue([
                    'location',
                    'city',
                    'state',
                    'address',
                  ], defaultValue: 'Mumbai, Maharashtra'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1C2B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () async {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFFF4B2B),
                    ),
                  ),
                ),
              );

              try {
                final prefs = await SharedPreferences.getInstance();
                final memberDataStr = prefs.getString('member_data');
                String memberId = '1';
                String stateKey = prefs.getString('selected_state_key') ?? '';
                if (memberDataStr != null) {
                  try {
                    final memberData = jsonDecode(memberDataStr);
                    memberId = memberData['member_id']?.toString() ?? '1';
                    if (stateKey.isEmpty) {
                      stateKey = memberData['state_key']?.toString() ?? '';
                    }
                  } catch (_) {}
                }
                if (stateKey.isEmpty) {
                  stateKey = 'dubai';
                }

                final String savedCity = prefs.getString('selected_city') ?? '';
                final String savedLat = prefs.getString('selected_lat') ?? '';
                final String savedLng = prefs.getString('selected_lng') ?? '';

                String _getCategoryId(String? key) {
                  switch (key) {
                    case 'used-car':
                      return '11';
                    case 'new-car':
                      return '10';
                    case 'car-accessories':
                      return '12';
                    case 'rent-a-car':
                      return '13';
                    case 'heavy-vehicles':
                      return '14';
                    default:
                      return '11';
                  }
                }

                // ── Build FormData fields (Dio handles List → repeated MapEntry) ─
                // Dio's FormData.fields.addAll(List<MapEntry>) sends:
                //   MapEntry("selected_category[]", "17")
                //   MapEntry("selected_category[]", "547")
                //   MapEntry("selected_category[]", "1187")
                // which PHP reads as $_POST['selected_category'] = ['17','547','1187']
                final Map<String, dynamic> requestData = {
                  'selected_category[]': [
                    selectedValues['category_id'] ??
                        categoryId ??
                        _getCategoryId(categoryKey),
                    selectedValues['selected_brand_id'] ??
                        selectedBrandId ??
                        selectedBrandKey ??
                        '',
                    selectedValues['selected_model_id'] ??
                        selectedModelId ??
                        selectedModelKey ??
                        '',
                  ],
                };

                // ── Map all selectedValues → requestData ─────────────────────
                // Keys to skip (handled explicitly elsewhere or internal-only)
                const skipKeys = {
                  'address',
                  'latitude',
                  'longitude',
                  'category_id',
                  'selected_brand_id',
                  'selected_model_id',
                  'state_key',
                  'locality',
                  'city',
                  'lat',
                  'lng',
                  'location_addr',
                  // projectfileprevious[] comes from edit_ads API pre_value —
                  // it must NOT be forwarded as a form field (server ignores
                  // it as a raw list; the file_ids are already on the server).
                  'projectfileprevious[]',
                };

                // Build a set of all bracket-notation keys already in
                // selectedValues so we can skip their raw duplicates below.
                final bracketKeys = <String>{};
                for (final k in selectedValues.keys) {
                  if (k.contains('[') && k.contains(']')) {
                    bracketKeys.add(k);
                    // extract inner raw key: basic[foo] → foo
                    final inner = RegExp(
                      r'\[([^\]]+)\]',
                    ).firstMatch(k)?.group(1);
                    if (inner != null) bracketKeys.add(inner);
                  }
                }

                selectedValues.forEach((key, value) {
                  if (value == null) return;
                  if (skipKeys.contains(key)) return;

                  final String valStr = value.toString();
                  if (valStr.isEmpty) return;

                  // Server reads post('currency'), not post('price_currency')
                  if (key == 'price_currency') {
                    requestData['currency'] = valStr;
                    return;
                  }

                  // ── Normalise edit-mode contact/posting keys ───────────────
                  // In edit mode these are stored under their bracket form;
                  // the server always expects the flat key names.
                  if (key == 'basic[contact_phone]') {
                    requestData['phone'] = valStr;
                    return;
                  }
                  if (key == 'basic[contact_whatsapp]') {
                    requestData['whatsapp'] = valStr;
                    return;
                  }
                  if (key == 'basic[posted_as]') {
                    requestData['posted_as'] = valStr;
                    return;
                  }

                  // ── Skip raw duplicates when bracket form already present ──
                  // e.g. skip raw 'seating_capacity' when
                  // 'basic[seating_capacity]' is already in selectedValues.
                  if (!key.contains('[') && bracketKeys.contains(key)) {
                    return;
                  }

                  requestData[key] = valStr;
                });

                // ── Ensure title & description are present ────────────────────
                // In edit mode these may be stored under bracket-notation keys
                // (e.g. 'basic[title]'). Surface them as flat keys the server
                // expects if not already present.
                if (!requestData.containsKey('title') ||
                    requestData['title'].toString().isEmpty) {
                  for (final entry in selectedValues.entries) {
                    final k = entry.key.toLowerCase();
                    if ((k == 'title' ||
                            k == 'basic[title]' ||
                            k == 'advance[title]') &&
                        entry.value.toString().trim().isNotEmpty) {
                      requestData['title'] = entry.value.toString();
                      break;
                    }
                  }
                }
                if (!requestData.containsKey('description') ||
                    requestData['description'].toString().isEmpty) {
                  for (final entry in selectedValues.entries) {
                    final k = entry.key.toLowerCase();
                    if ((k == 'description' ||
                            k == 'basic[description]' ||
                            k == 'advance[description]') &&
                        entry.value.toString().trim().isNotEmpty) {
                      requestData['description'] = entry.value.toString();
                      break;
                    }
                  }
                }

                // ── Remap raw snake_case feature keys → proper API param names ──
                // field_options maps each raw key (e.g. 'side_airbag') to its
                // server param name (e.g. 'basic[side_airbag]'). Any feature
                // value stored under the raw key must be resent under the mapped
                // name so the server sees it correctly.
                fieldOptions.forEach((rawKey, fieldData) {
                  if (fieldData is! Map) return;
                  final String mappedName = fieldData['name']?.toString() ?? '';
                  if (mappedName.isEmpty || mappedName == rawKey) return;

                  // If the payload already has the mapped name, skip
                  if (requestData.containsKey(mappedName)) return;

                  // Check if raw key has a value in selectedValues
                  final rawVal = selectedValues[rawKey]?.toString();
                  if (rawVal != null && rawVal.isNotEmpty) {
                    requestData[mappedName] = rawVal;
                    // Remove the raw key to avoid sending duplicates
                    requestData.remove(rawKey);
                  }
                });

                // ── Currency (always send — PHP requires it) ──────────────────
                if (!requestData.containsKey('currency')) {
                  requestData['currency'] = '';
                }

                // ── Resolve location fields ───────────────────────────────────
                final String rawLocality =
                    selectedValues['locality']?.toString() ??
                    selectedValues['city']?.toString() ??
                    savedCity;
                // city name only: 'Kolkata' from 'Kolkata, West Bengal, India'
                final String locality = rawLocality.contains(',')
                    ? rawLocality.split(',').first.trim()
                    : rawLocality;
                final String latitude =
                    selectedValues['lat']?.toString() ??
                    selectedValues['latitude']?.toString() ??
                    savedLat;
                final String longitude =
                    selectedValues['lng']?.toString() ??
                    selectedValues['longitude']?.toString() ??
                    savedLng;
                final String locAddr =
                    selectedValues['location_addr']?.toString() ??
                    selectedValues['address']?.toString() ??
                    rawLocality;

                if (locality.isNotEmpty) requestData['locality'] = locality;
                if (latitude.isNotEmpty) requestData['lat'] = latitude;
                if (longitude.isNotEmpty) requestData['lng'] = longitude;
                if (locAddr.isNotEmpty) requestData['location_addr'] = locAddr;

                // ── Attach image files ────────────────────────────────────────
                // For both new posts and edits, all images (new uploads AND
                // previously-uploaded images from the server) are sent as
                // individual JSON entries under projectfile[].
                // The server uses the file_name/original_name values to link
                // existing files; no separate projectfileprevious[] is needed.
                bool hasFiles = false;
                if (carImages != null && carImages!.isNotEmpty) {
                  final List<String> fileJsons = [];
                  for (var img in carImages!) {
                    if (img is Map && img['upload_response'] != null) {
                      fileJsons.add(jsonEncode(img['upload_response']));
                    } else if (img is File) {
                      // Fallback just in case
                    }
                  }
                  if (fileJsons.isNotEmpty) {
                    requestData['projectfile[]'] = fileJsons;
                    hasFiles = true;
                  }
                }

                if (adId != null) {
                  requestData['dataid'] = adId;
                }

                // ── Single concise log (auth_user.dart prints full payload) ──
                print(
                  '▶ POST check_post_ads | member=$memberId | state=$stateKey | files=$hasFiles | fields=${requestData.length} | adId=$adId',
                );

                final response = await AuthUser().callApi(
                  method: 'CUSTOM_POST',
                  api: 'check_post_ads',
                  extraQuery: {
                    'originatesoft_location': stateKey,
                    'member_id': memberId,
                    if (adId != null) 'dataid': adId,
                  },
                  data: requestData,
                  requireAuth: true,
                );

                if (!context.mounted) return;

                if (Navigator.canPop(context)) {
                  Navigator.pop(context); // Close loading dialog
                }
                print(response);
                if (response != null &&
                    response is Map &&
                    (response['status'] == 1 ||
                        response['status'] == 200 ||
                        response['status'] == 'success')) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdSuccessPage(),
                    ),
                  );
                } else {
                  final errorMsg = response != null && response is Map
                      ? (response['message'] ?? 'failed_to_publish_ad'.t(fallback: 'Failed to publish ad'))
                      : 'failed_to_publish_ad'.t(fallback: 'Failed to publish ad');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(errorMsg.toString()),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } catch (e) {
                if (!context.mounted) return;
                if (Navigator.canPop(context)) {
                  Navigator.pop(context); // Close loading dialog
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${'error_publishing_ad'.t(fallback: 'Error publishing ad')}: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.grey.shade300, width: 1),
              ),
              child: Center(
                child: Text(
                  'publish_for_free'.t(fallback: 'Publish for Free'),
                  style: const TextStyle(
                    color: Color(0xFF1A1C2B),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PaymentMethodPage(amount: '499'),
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
                    color: const Color(0xFFFF4B2B).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'boost_my_ad_499'.t(fallback: 'Boost My Ad - \$499'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
