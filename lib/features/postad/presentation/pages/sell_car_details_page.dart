import 'package:dbzile/core/api_config.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_specifications_page.dart';
import 'package:dbzile/utils/translation_service.dart';


class SellCarDetailsPage extends StatefulWidget {
  const SellCarDetailsPage({
    super.key,
    this.categoryKey,
    this.selectedBrandKey,
    this.selectedModelKey,
    this.categoryId,
    this.selectedBrandId,
    this.selectedModelId,
    this.adId,
  });

  final String? categoryKey;
  final String? selectedBrandKey;
  final String? selectedModelKey;
  final String? categoryId;
  final String? selectedBrandId;
  final String? selectedModelId;
  final String? adId;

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

  // --- Location autocomplete state ---
  final Map<String, TextEditingController> _locationControllers = {};
  final Map<String, List<Map<String, dynamic>>> _locationSuggestions = {};
  final Map<String, bool> _locationSearching = {};
  final Map<String, bool> _locationSelected = {};
  Timer? _locationDebounce;
  List<dynamic> _allLocations = [];
  bool _allLocationsFetched = false;

  @override
  void initState() {
    super.initState();
    if (widget.categoryId != null) {
      _selectedValues['category_id'] = widget.categoryId;
    }
    if (widget.selectedBrandId != null) {
      _selectedValues['selected_brand_id'] = widget.selectedBrandId;
    }
    if (widget.selectedModelId != null) {
      _selectedValues['selected_model_id'] = widget.selectedModelId;
    }
    _fetchStaticFields();
  }

  @override
  void dispose() {
    _locationDebounce?.cancel();
    for (final c in _locationControllers.values) {
      c.dispose();
    }
    super.dispose();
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

      final response;
      if (widget.adId != null) {
        response = await authUser.callApi(
          method: 'GET',
          api: 'edit_ads',
          extraQuery: {
            'originatesoft_lang': 'en',
            'originatesoft_location': stateKey.isEmpty ? 'dubai' : stateKey,
            'member_id': memberId,
            'dataid': widget.adId!,
          },
          requireAuth: true,
        );
      } else {
        final Map<String, dynamic> requestData = {
          'originatesoft_location': stateKey,
          'member_id': memberId,
          'category_key': widget.categoryKey ?? '',
          'category_subchild_key': widget.selectedBrandKey ?? '',
          'category_sub_subchild_key': widget.selectedModelKey ?? '',
        };
        response = await authUser.callApi(
          method: 'GET',
          api: 'post_ads',
          data: requestData,
          requireAuth: false,
        );
      }

      if (response != null && response['status'] == 1) {
        final data = response['data'];

        // Extract database IDs for category, brand, and model from the filter object returned by the API
        if (data != null && data is Map && data['filter'] is Map) {
          final filter = data['filter'];
          if (filter['level_1'] != null && filter['level_1']['id'] != null) {
            _selectedValues['category_id'] = filter['level_1']['id'].toString();
          }
          if (filter['level_2'] != null && filter['level_2']['id'] != null) {
            _selectedValues['selected_brand_id'] = filter['level_2']['id']
                .toString();
          }
          if (filter['level_3'] != null && filter['level_3']['id'] != null) {
            _selectedValues['selected_model_id'] = filter['level_3']['id']
                .toString();
          }
        }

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

        // Prefill values if editing
        if (widget.adId != null && data != null && data is Map) {
          // 1. Prefill from static_field values
          for (var field in flattenedFields) {
            if (field is Map && field['name'] != null) {
              final name = field['name'].toString();
              if (field['pre_value'] != null &&
                  field['pre_value'].toString().isNotEmpty) {
                _selectedValues[name] = field['pre_value'].toString();
              }
            }
          }

          // 2. Prefill custom details from projectData
          final projectData = data['projectData'];
          if (projectData is Map) {
            final project = projectData['project'];
            if (project is Map) {
              if (project['price'] != null) {
                _selectedValues['price'] = project['price'].toString();
              }
              if (project['price_currency'] != null) {
                _selectedValues['price_currency'] = project['price_currency']
                    .toString();
              }
              if (project['posted_as'] != null) {
                _selectedValues['basic[posted_as]'] = project['posted_as']
                    .toString();
              }
            }

            final contact = projectData['project_contact'];
            if (contact is Map) {
              if (contact['contact_phone'] != null) {
                _selectedValues['basic[contact_phone]'] =
                    contact['contact_phone'].toString();
              }
              if (contact['contact_whatsapp'] != null) {
                _selectedValues['basic[contact_whatsapp]'] =
                    contact['contact_whatsapp'].toString();
              }
            }

            // 2b. Prefill spec/feature fields from project_fields_data.
            //     The API returns these under raw snake_case keys
            //     (e.g. "clutch_type", "engine_type"). The SellCarSpecificationsPage
            //     and SellCarFeaturesPage builders map those to their API param names
            //     (advance[clutch_type] etc.) at render time.
            final fieldsData = projectData['project_fields_data'];
            if (fieldsData is Map) {
              fieldsData.forEach((key, value) {
                if (value != null && value.toString().isNotEmpty) {
                  _selectedValues[key.toString()] = value.toString();
                }
              });
            }

            final location = projectData['project_location'];
            if (location is Map) {
              final locAddr = location['location_locality']?.toString() ?? '';
              final lat = location['location_lat']?.toString() ?? '';
              final lng = location['location_long']?.toString() ?? '';
              final stateKey = location['state_key']?.toString() ?? '';

              if (lat.isNotEmpty) {
                _selectedValues['lat'] = lat;
                _selectedValues['latitude'] = lat;
              }
              if (lng.isNotEmpty) {
                _selectedValues['lng'] = lng;
                _selectedValues['longitude'] = lng;
              }
              if (stateKey.isNotEmpty) {
                _selectedValues['state_key'] = stateKey;
              }

              // Bind location fields dynamically.
              // Skip specification fields so that fields like seating_capacity
              // (whose label/name might incidentally match 'city' or 'location')
              // are never overwritten with the location address string.
              for (var field in flattenedFields) {
                if (field is Map && field['name'] != null) {
                  final name = field['name'].toString();
                  final label = field['label']?.toString() ?? '';
                  final lowN = name.toLowerCase();
                  final lowL = label.toLowerCase();

                  // Skip if this is a specification field (e.g. seating_capacity)
                  if (_isSpecificationField(
                    Map<String, dynamic>.from(field),
                  )) {
                    continue;
                  }

                  final isLocationField =
                      lowN.contains('location') ||
                      lowL.contains('location') ||
                      lowN.contains('address') ||
                      lowL.contains('address') ||
                      lowN.contains('city') ||
                      lowL.contains('city');
                  if (isLocationField && locAddr.isNotEmpty) {
                    _selectedValues[name] = locAddr;
                    _selectedValues['address'] = locAddr;
                    _locationControllers.putIfAbsent(
                      name,
                      () => TextEditingController(text: locAddr),
                    );
                    _locationControllers[name]?.text = locAddr;
                    _locationSelected[name] = true;
                  }
                }
              }
            }

            // 3. Populate pre-existing files/images from the hidden
            //    'projectfileprevious[]' static field (contains full URL +
            //    file_name/original_name as returned by edit_ads API).
            for (var field in flattenedFields) {
              if (field is! Map) continue;
              final fieldName = field['name']?.toString() ?? '';
              if (fieldName != 'projectfileprevious[]') continue;

              final preValue = field['pre_value'];
              if (preValue is! List) break;

              final String siteBase = ApiConfig.baseUrl.replaceAll('/app/', '/');

              for (var fileObj in preValue) {
                if (fileObj is! Map) continue;

                // Use the URL provided; replace localhost with real host.
                String url = fileObj['url']?.toString() ?? '';
                if (url.isEmpty) continue;

                if (url.contains('localhost')) {
                  url = url
                      .replaceAll(
                        'https://localhost/car-classified-static/',
                        siteBase,
                      )
                      .replaceAll(
                        'http://localhost/car-classified-static/',
                        siteBase,
                      );
                  // Fallback: replace bare localhost with actual host
                  if (url.contains('localhost')) {
                    final uri = Uri.parse(siteBase);
                    url = url.replaceAll('localhost', uri.host);
                  }
                }

                _carImages.add({
                  'file': null,
                  'url': url,
                  'upload_response': {
                    'file_name': fileObj['file_name']?.toString() ?? '',
                    'original_name': fileObj['original_name']?.toString() ?? '',
                  },
                });
              }
              break; // Only one such field exists
            }
          }
        }

        setState(() {
          _staticFields = flattenedFields;
          _currencyOptions = fetchedCurrencies;
          _fieldOptions = fetchedFieldOptions;
          if ((_selectedValues['price_currency'] == null ||
                  _selectedValues['price_currency'].toString().isEmpty) &&
              fetchedCurrencies.isNotEmpty) {
            _selectedValues['price_currency'] = fetchedCurrencies.first;
          }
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
    final type = (field['type']?.toString() ?? '').toLowerCase();

    final List<String> uploadKeywords = [
      'image',
      'photo',
      'upload',
      'pic',
      'file',
      'document',
    ];

    return uploadKeywords.any(
      (keyword) =>
          label.contains(keyword) ||
          name.contains(keyword) ||
          type.contains(keyword),
    );
  }

  bool _isUploadingImage = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _isUploadingImage = true;
        });

        final File fileObj = File(image.path);
        final authUser = AuthUser();

        final response = await authUser.callApi(
          method: 'CUSTOM_POST',
          api: 'uploadattachment',
          data: {'fileinput': fileObj},
          extraQuery: {'from': 'postads'},
          requireAuth: false,
        );

        if (response != null &&
            response['status'] == 1 &&
            response['upload_response'] != null) {
          final uploadResponse = response['upload_response'];
          setState(() {
            _carImages.add({
              'file': fileObj,
              'upload_response': {
                'file_name': uploadResponse['file_name']?.toString() ?? '',
                'original_name':
                    uploadResponse['original_name']?.toString() ?? '',
              },
            });
            _isUploadingImage = false;
          });
        } else {
          setState(() {
            _isUploadingImage = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  response?['message']?.toString() ?? 'failed_to_upload_image'.t(fallback: 'Failed to upload image'),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      setState(() {
        _isUploadingImage = false;
      });
      print('Error picking/uploading image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'error_uploading_image'.t(fallback: 'Error uploading image')}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
                    Text(
                      'basic_details'.t(fallback: 'Basic Details'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'enter_car_details_sell_desc'.t(fallback: 'Enter your car details for sell'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    // Show loader or dynamic fields
                    if (_isLoading)
                      _buildLoader()
                    else ...[
                      _buildDynamicFields(),
                      _buildPriceField(),
                      _buildPriceSuggestion(),
                      const SizedBox(height: 20),
                      _buildUploadSection(),
                      const SizedBox(height: 25),
                      _buildImageGrid(),
                      const SizedBox(height: 20),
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
              'step_2_of_5'.t(fallback: 'Step 2 of 5'),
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
            {
              // Detect location / address / city fields → use autocomplete
              final lowN = name.toLowerCase();
              final lowL = label.toLowerCase();
              final isLocationField =
                  lowN.contains('location') ||
                  lowL.contains('location') ||
                  lowN.contains('address') ||
                  lowL.contains('address') ||
                  lowN.contains('city') ||
                  lowL.contains('city');
              if (isLocationField) {
                return Column(
                  children: [
                    _buildLocationAutocompleteField(
                      label: label,
                      name: name,
                      isRequired: isRequired,
                    ),
                    const SizedBox(height: 15),
                  ],
                );
              }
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
        }
      }).toList(),
    );
  }

  // ───────────────────────────────────────────────
  //  Location Autocomplete helpers
  // ───────────────────────────────────────────────

  /// Lazily fetch all locations from backend once and cache them.
  Future<void> _ensureAllLocationsFetched() async {
    if (_allLocationsFetched) return;
    try {
      final res = await AuthUser().callApi(
        method: 'GET',
        api: 'get_all_location',
        requireAuth: false,
      );
      if (res != null && res['status'].toString() == '1') {
        _allLocations = res['data'] ?? [];
      }
    } catch (_) {}
    _allLocationsFetched = true;
  }

  /// Searches Nominatim (OpenStreetMap) for address suggestions.
  Future<List<Map<String, dynamic>>> _searchNominatim(String query) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(query)}'
        '&format=json&addressdetails=1&limit=6',
      );
      final response = await http
          .get(uri, headers: {'User-Agent': 'dbzile-app/1.0'})
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final List<dynamic> results = jsonDecode(response.body);
        return results
            .map<Map<String, dynamic>>(
              (r) => {
                'display_name': r['display_name']?.toString() ?? '',
                'lat': r['lat']?.toString() ?? '',
                'lon': r['lon']?.toString() ?? '',
                'city':
                    (r['address']?['city'] ??
                            r['address']?['town'] ??
                            r['address']?['village'] ??
                            r['address']?['county'] ??
                            r['address']?['state'] ??
                            '')
                        .toString(),
                'state': (r['address']?['state'] ?? '').toString(),
                'country': (r['address']?['country'] ?? '').toString(),
              },
            )
            .where((r) => r['display_name']!.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  /// Tries to match a city name against the app's location list to get state_key.
  String _matchStateKey(String city, String state) {
    if (_allLocations.isEmpty) return '';
    final cityLow = city.toLowerCase();
    final stateLow = state.toLowerCase();
    // Exact city match first
    for (final loc in _allLocations) {
      final name = (loc['state_name'] ?? '').toString().toLowerCase();
      if (name == cityLow || name == stateLow) {
        return loc['state_key']?.toString() ?? '';
      }
    }
    // Partial match
    for (final loc in _allLocations) {
      final name = (loc['state_name'] ?? '').toString().toLowerCase();
      if (cityLow.isNotEmpty && name.contains(cityLow)) {
        return loc['state_key']?.toString() ?? '';
      }
      if (stateLow.isNotEmpty && name.contains(stateLow)) {
        return loc['state_key']?.toString() ?? '';
      }
    }
    return '';
  }

  void _onLocationQueryChanged(String query, String name) {
    _locationDebounce?.cancel();
    if (query.length < 3) {
      setState(() {
        _locationSuggestions[name] = [];
        _locationSearching[name] = false;
      });
      return;
    }
    setState(() {
      _locationSearching[name] = true;
      _locationSelected[name] = false;
    });
    _locationDebounce = Timer(const Duration(milliseconds: 500), () async {
      await _ensureAllLocationsFetched();
      final results = await _searchNominatim(query);
      if (mounted) {
        setState(() {
          _locationSuggestions[name] = results;
          _locationSearching[name] = false;
        });
      }
    });
  }

  void _onLocationSelected(String name, Map<String, dynamic> suggestion) async {
    final address = suggestion['display_name'] ?? '';
    final lat = suggestion['lat'] ?? '';
    final lon = suggestion['lon'] ?? '';
    final city = suggestion['city'] ?? '';
    final state = suggestion['state'] ?? '';

    await _ensureAllLocationsFetched();
    final stateKey = _matchStateKey(city, state);

    setState(() {
      _selectedValues[name] = address;
      _selectedValues['address'] = address;
      _selectedValues['latitude'] = lat;
      _selectedValues['longitude'] = lon;
      _selectedValues['lat'] = lat;
      _selectedValues['lng'] = lon;
      if (stateKey.isNotEmpty) {
        _selectedValues['state_key'] = stateKey;
      }
      _locationControllers[name]?.text = address;
      _locationSuggestions[name] = [];
      _locationSelected[name] = true;
      _errors.remove(name);
    });

    // Also persist to SharedPreferences (matches existing app pattern)
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_city', city.isNotEmpty ? city : state);
      await prefs.setString('selected_lat', lat);
      await prefs.setString('selected_lng', lon);
      if (stateKey.isNotEmpty) {
        await prefs.setString('selected_state_key', stateKey);
      }
    } catch (_) {}
  }

  Widget _buildLocationAutocompleteField({
    required String label,
    required String name,
    required bool isRequired,
  }) {
    _locationControllers.putIfAbsent(
      name,
      () =>
          TextEditingController(text: _selectedValues[name]?.toString() ?? ''),
    );
    final controller = _locationControllers[name]!;
    final suggestions = _locationSuggestions[name] ?? [];
    final isSearching = _locationSearching[name] ?? false;
    final isSelected = _locationSelected[name] ?? false;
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
              color: hasError
                  ? Colors.orange
                  : isSelected
                  ? const Color(0xFF4CAF50)
                  : Colors.grey.shade200,
              width: hasError || isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 12),
                child: Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFFFF4B2B),
                  size: 18,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  cursorColor: Colors.grey,
                  cursorHeight: 18,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (val) {
                    _selectedValues[name] = val;
                    _onLocationQueryChanged(val, name);
                  },
                  decoration: InputDecoration(
                    hintText: '${'search'.t(fallback: 'Search')} $label',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (isSearching)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFFF4B2B),
                      ),
                    ),
                  ),
                )
              else if (isSelected)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    size: 18,
                  ),
                )
              else if (controller.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    controller.clear();
                    setState(() {
                      _selectedValues.remove(name);
                      _locationSuggestions[name] = [];
                      _locationSelected[name] = false;
                    });
                  },
                  child: const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Icon(Icons.close, color: Colors.grey, size: 18),
                  ),
                ),
            ],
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
        // Suggestions dropdown
        if (suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: suggestions.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  final suggestion = suggestions[index];
                  final displayName = suggestion['display_name'] ?? '';
                  return InkWell(
                    onTap: () => _onLocationSelected(name, suggestion),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: Color(0xFFFF4B2B),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF2D2F3A),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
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
      return 'number_should_be_10_digits'.t(fallback: 'Number should be 10 digits');
    } else if (onlyDigits.length > 10) {
      return 'number_should_be_10_digits'.t(fallback: 'Number should be 10 digits');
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
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF3B82F6),
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(text: 'cars_like_yours_sell_for'.t(fallback: 'Cars like yours sell for ')),
                  const TextSpan(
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
      onTap: _isUploadingImage ? null : _pickImage,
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
                _isUploadingImage
                    ? const SizedBox(
                        height: 50,
                        width: 50,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFF4B2B),
                          ),
                        ),
                      )
                    : Image.asset('assets/images/upload_icon.png', height: 50),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isUploadingImage
                            ? 'uploading_image'.t(fallback: 'Uploading Image...')
                            : 'upload_car_image'.t(fallback: 'Upload Car Image'),
                        style: const TextStyle(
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
                          children: [
                            TextSpan(
                              text: _isUploadingImage
                                  ? 'please_wait_upload_desc'.t(fallback: 'Please wait while we upload your image')
                                  : 'drag_drop_files_desc'.t(fallback: 'Drag & drop files here or '),
                            ),
                            if (!_isUploadingImage) ...[
                              TextSpan(
                                text: 'click'.t(fallback: 'Click'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF2D2F3A),
                                ),
                              ),
                              TextSpan(text: 'to_select_files'.t(fallback: ' to select files')),
                            ],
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
        final imgObj = _carImages[index];
        final File? file = imgObj is Map
            ? imgObj['file'] as File?
            : (imgObj is File ? imgObj : null);
        final String? assetPath = imgObj is String ? imgObj : null;
        final bool isAsset =
            assetPath != null && assetPath.startsWith('assets/');

        ImageProvider imageProvider;
        if (isAsset) {
          imageProvider = AssetImage(assetPath!);
        } else if (file != null) {
          imageProvider = FileImage(file);
        } else {
          final String url = imgObj is Map
              ? (imgObj['url'] ?? imgObj['file_url'] ?? '').toString()
              : imgObj.toString();
          imageProvider = NetworkImage(url);
        }

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3F3),
                borderRadius: BorderRadius.circular(15),
                image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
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
            _errors[name] = 'number_should_be_10_digits'.t(fallback: 'Number should be 10 digits');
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
                ? '${'please_select'.t(fallback: 'Please select')} $label'
                : '${'please_enter'.t(fallback: 'Please enter')} $label';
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
          _buildLabel('${'price'.t(fallback: 'Price')}*'),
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
                // Currency selector styled using PopupMenuButton to open below the field
                PopupMenuButton<String>(
                  offset: const Offset(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  color: Colors.white,
                  onSelected: (val) {
                    setState(() {
                      _selectedValues['price_currency'] = val;
                      if (_errors.containsKey('price_currency')) {
                        _errors.remove('price_currency');
                      }
                    });
                  },
                  itemBuilder: (BuildContext context) {
                    return currencyOptions.map((c) {
                      return PopupMenuItem<String>(
                        value: c,
                        child: Text(
                          c,
                          style: const TextStyle(
                            color: Color(0xFF2D2F3A),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          (currencyOptions.contains(
                                    _selectedValues['price_currency'],
                                  ) &&
                                  (_selectedValues['price_currency']
                                          ?.toString()
                                          .isNotEmpty ??
                                      false))
                              ? (_selectedValues['price_currency'] as String)
                              : (currencyOptions.isNotEmpty
                                    ? currencyOptions.first
                                    : 'Currency'),
                          style: const TextStyle(
                            color: Color(0xFF2D2F3A),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF2D2F3A),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                Container(width: 1.5, height: 28, color: Colors.grey.shade200),
                const SizedBox(width: 4),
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
                    style: const TextStyle(
                      color: Color(0xFF2D2F3A),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'enter_price'.t(fallback: 'Enter Price'),
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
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
