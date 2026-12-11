import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/theme/app_colors.dart';
import 'package:dbzile/utils/translation_service.dart';

class ComparePage extends StatefulWidget {
  final Map<String, dynamic>? car1;
  final Map<String, dynamic>? car2;

  const ComparePage({super.key, this.car1, this.car2});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  final AuthUser _authUser = AuthUser();
  bool _isLoading = false;
  Map<String, dynamic>? _details1;
  Map<String, dynamic>? _details2;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final id1 = widget.car1?['id']?.toString();
    final id2 = widget.car2?['id']?.toString();

    final isDummy1 = widget.car1?['isDummy'] == true;
    final isDummy2 = widget.car2?['isDummy'] == true;

    if ((id1 == null || isDummy1) && (id2 == null || isDummy2)) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final futures = <Future<dynamic>>[];

      if (id1 != null && !isDummy1) {
        futures.add(
          _authUser.callApi(
            method: 'GET',
            api: 'get_ads_details/',
            data: {'ads_id': id1},
            requireAuth: false,
          ),
        );
      } else {
        futures.add(Future.value(null));
      }

      if (id2 != null && !isDummy2) {
        futures.add(
          _authUser.callApi(
            method: 'GET',
            api: 'get_ads_details/',
            data: {'ads_id': id2},
            requireAuth: false,
          ),
        );
      } else {
        futures.add(Future.value(null));
      }

      final responses = await Future.wait(futures);

      if (mounted) {
        setState(() {
          if (responses[0] != null && responses[0]['status'] == 1) {
            _details1 = responses[0]['data'];
          }
          if (responses[1] != null && responses[1]['status'] == 1) {
            _details2 = responses[1]['data'];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('error_loading_details'.t(fallback: 'Error loading details:') + ' $e')));
      }
    }
  }

  String _getDetail(
    Map<String, dynamic>? details,
    String key, {
    String defaultValue = '--',
  }) {
    if (details == null) return defaultValue;
    final carDetails = details['car_details'];
    if (carDetails == null) return defaultValue;
    for (var group in carDetails.values) {
      if (group is List) {
        for (var item in group) {
          if (item is Map && item['key'] == key) {
            final valName = (item['value_name'] ?? '').toString().trim();
            if (valName.isNotEmpty) return valName;
            final val = (item['value'] ?? '').toString().trim();
            if (val.isNotEmpty) return val;
            break;
          }
        }
      }
    }
    return defaultValue;
  }

  bool _hasFeature(
    Map<String, dynamic>? details,
    String categoryKey,
    String label,
  ) {
    if (details == null) return false;
    final carDetails = details['car_details'];
    if (carDetails == null) return false;
    final categoryList = carDetails[categoryKey];
    if (categoryList is List) {
      for (var item in categoryList) {
        if (item is Map &&
            (item['label'] ?? '').toString().toLowerCase().trim() ==
                label.toLowerCase().trim()) {
          final value = item['value'];
          if (value == null) return false;
          final valStr = value.toString().toLowerCase().trim();
          return valStr == 'yes' || valStr == '1' || valStr == 'true';
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildVSSection(),
                          _buildCarDetailsRow(),
                          const SizedBox(height: 25),
                          _buildInfoSections(),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Text(
            'compare_details'.t(fallback: 'Compare Details'),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVSSection() {
    final img1 =
        widget.car1?['imageUrl'] ?? 'assets/images/recommended_car1.png';
    final img2 =
        widget.car2?['imageUrl'] ?? 'assets/images/recommended_car2.png';

    final hasNetwork1 = img1.toString().startsWith('http');
    final hasNetwork2 = img2.toString().startsWith('http');

    return Container(
      height: 190,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: hasNetwork1
                            ? NetworkImage(img1) as ImageProvider
                            : AssetImage(img1),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Container(width: 2, color: Colors.white),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: hasNetwork2
                            ? NetworkImage(img2) as ImageProvider
                            : AssetImage(img2),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'vs'.t(fallback: 'Vs'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarDetailsRow() {
    final title1 = widget.car1?['title'] ?? 'N/A';
    final brand1 = widget.car1?['brand'] ?? 'N/A';
    final fuel1 = widget.car1?['fuelType'] ?? 'N/A';
    final price1 = widget.car1?['price'] ?? 'N/A';

    final title2 = widget.car2?['title'] ?? 'N/A';
    final brand2 = widget.car2?['brand'] ?? 'N/A';
    final fuel2 = widget.car2?['fuelType'] ?? 'N/A';
    final price2 = widget.car2?['price'] ?? 'N/A';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand1.toString().toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title1,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fuel1,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  price1,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  brand2.toString().toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title2,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fuel2,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  price2,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSections() {
    return Column(
      children: [
        _buildSectionCard(
          'basic_information'.t(fallback: 'Basic Information'),
          isExpanded: true,
          content: Column(
            children: [
              _buildDataRow(
                _getDetail(
                  _details1,
                  'displacement',
                  defaultValue: widget.car1?['displacement'] ?? '--',
                ),
                'displacement'.t(fallback: 'Displacement'),
                _getDetail(
                  _details2,
                  'displacement',
                  defaultValue: widget.car2?['displacement'] ?? '--',
                ),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(
                  _details1,
                  'reg_yr',
                  defaultValue: widget.car1?['registrationYear'] ?? '--',
                ),
                'reg_year'.t(fallback: 'Reg. Year'),
                _getDetail(
                  _details2,
                  'reg_yr',
                  defaultValue: widget.car2?['registrationYear'] ?? '--',
                ),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(
                  _details1,
                  'kilo_drvn',
                  defaultValue: widget.car1?['kms'] ?? '--',
                ),
                'kms_driven'.t(fallback: 'Kms Driven'),
                _getDetail(
                  _details2,
                  'kilo_drvn',
                  defaultValue: widget.car2?['kms'] ?? '--',
                ),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(
                  _details1,
                  'transmission_type',
                  defaultValue: widget.car1?['transmission'] ?? '--',
                ),
                'transmission'.t(fallback: 'Transmission'),
                _getDetail(
                  _details2,
                  'transmission_type',
                  defaultValue: widget.car2?['transmission'] ?? '--',
                ),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(
                  _details1,
                  'seating_capacity',
                  defaultValue: widget.car1?['seatingCapacity'] ?? '--',
                ),
                'seating'.t(fallback: 'Seating'),
                _getDetail(
                  _details2,
                  'seating_capacity',
                  defaultValue: widget.car2?['seatingCapacity'] ?? '--',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _buildSectionCard(
          'features_comparison'.t(fallback: 'Features Comparison'),
          isExpanded: false,
          content: Column(
            children: [
              _buildFeatureRow(
                'air_conditioner'.t(fallback: 'Air Conditioner'),
                'interior_comfort',
                'Air Conditioner',
              ),
              _buildDivider(),
              _buildFeatureRow(
                'power_steering'.t(fallback: 'Power Steering'),
                'interior_comfort',
                'Power Steering',
              ),
              _buildDivider(),
              _buildFeatureRow(
                'anti_lock_braking_system'.t(fallback: 'Anti Lock Braking System'),
                'safety',
                'Anti Lock Braking System',
              ),
              _buildDivider(),
              _buildFeatureRow('driver_airbag'.t(fallback: 'Driver Airbag'), 'safety', 'Driver Airbag'),
              _buildDivider(),
              _buildFeatureRow(
                'passenger_airbag'.t(fallback: 'Passenger Airbag'),
                'safety',
                'Passenger Airbag',
              ),
              _buildDivider(),
              _buildFeatureRow('alloy_wheels'.t(fallback: 'Alloy Wheels'), 'exterior', 'Alloy Wheels'),
              _buildDivider(),
              _buildFeatureRow('touch_screen'.t(fallback: 'Touch Screen'), 'entertainment', 'Touch Screen'),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _buildSectionCard(
          'technical_specifications'.t(fallback: 'Technical Specifications'),
          isExpanded: false,
          content: Column(
            children: [
              _buildDataRow(
                _getDetail(_details1, 'engine_type'),
                'engine_type'.t(fallback: 'Engine Type'),
                _getDetail(_details2, 'engine_type'),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(_details1, 'turbo_charger'),
                'turbo_charger'.t(fallback: 'Turbo Charger'),
                _getDetail(_details2, 'turbo_charger'),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(_details1, 'valve_configuration'),
                'valves'.t(fallback: 'Valves'),
                _getDetail(_details2, 'valve_configuration'),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(_details1, 'fuel_tank_capacity'),
                'fuel_tank_cap'.t(fallback: 'Fuel Tank Cap.'),
                _getDetail(_details2, 'fuel_tank_capacity'),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(_details1, 'front_brake_typ'),
                'front_brakes'.t(fallback: 'Front Brakes'),
                _getDetail(_details2, 'front_brake_typ'),
              ),
              _buildDivider(),
              _buildDataRow(
                _getDetail(_details1, 'rear_brake_typ'),
                'rear_brakes'.t(fallback: 'Rear Brakes'),
                _getDetail(_details2, 'rear_brake_typ'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard(
    String title, {
    required bool isExpanded,
    Widget? content,
  }) {
    return _SectionCard(title: title, isExpanded: isExpanded, content: content);
  }

  Widget _buildDataRow(String left, String label, String right) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              left,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              right,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(
    String label,
    String categoryKey,
    String featureName,
  ) {
    final has1 = _hasFeature(_details1, categoryKey, featureName);
    final has2 = _hasFeature(_details2, categoryKey, featureName);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: has1
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  has1 ? Icons.check : Icons.close,
                  color: has1 ? Colors.green : Colors.red.shade400,
                  size: 14,
                ),
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: has2
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  has2 ? Icons.check : Icons.close,
                  color: has2 ? Colors.green : Colors.red.shade400,
                  size: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, color: AppColors.divider);
  }
}

class _SectionCard extends StatefulWidget {
  final String title;
  final bool isExpanded;
  final Widget? content;

  const _SectionCard({
    required this.title,
    required this.isExpanded,
    this.content,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 3,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    _isExpanded ? Icons.remove : Icons.add,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded && widget.content != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: widget.content,
            ),
        ],
      ),
    );
  }
}
