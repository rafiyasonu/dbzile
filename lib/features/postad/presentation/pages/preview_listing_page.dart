import 'package:flutter/material.dart';
import 'dart:io';
import 'package:dbzile/features/profile/presentation/pages/plans_page.dart';
import 'dart:convert';
import 'package:dbzile/features/postad/presentation/pages/ad_success_page.dart';
import 'package:dbzile/utils/auth_user.dart';

class PreviewListingPage extends StatelessWidget {
  final String? categoryKey;
  final String? selectedBrandKey;
  final String? selectedModelKey;
  final List<dynamic> staticFields;
  final Map<String, dynamic> selectedValues;
  final List<dynamic>? carImages;

  const PreviewListingPage({
    super.key,
    this.categoryKey,
    this.selectedBrandKey,
    this.selectedModelKey,
    required this.staticFields,
    required this.selectedValues,
    this.carImages,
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
              children: const [
                Text(
                  'Preview your listing',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1C2B),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Looks great! Ready to publish?',
                  style: TextStyle(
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
                  ? (carImages![0] is File
                        ? Image.file(carImages![0] as File, fit: BoxFit.cover)
                        : Image.network(
                            carImages![0].toString(),
                            fit: BoxFit.cover,
                          ))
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
          const Text(
            'Details',
            style: TextStyle(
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
                  label: 'KM Driven',
                  value:
                      '${_getValue(['km', 'mileage'], defaultValue: '50,000')} km',
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.local_gas_station_outlined,
                  label: 'Fuel',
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
                  label: 'Owner',
                  value: _getValue(['owner'], defaultValue: '1st Owner'),
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.settings_outlined,
                  label: 'Transmission',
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

  Widget _buildKeyFeaturesSection() {
    final List<Map<String, dynamic>> features = [];

    // Dynamically retrieve safety, interior and other checklist values
    for (var field in staticFields) {
      if (field is! Map) continue;
      final String label = field['label']?.toString() ?? '';
      final String name = field['name']?.toString() ?? '';
      final val = selectedValues[name]?.toString() ?? '';

      final lowercaseLabel = label.toLowerCase();
      final lowercaseName = name.toLowerCase();
      final isFeature =
          lowercaseLabel.contains('safety') ||
          lowercaseName.contains('safety') ||
          lowercaseLabel.contains('interior') ||
          lowercaseName.contains('interior') ||
          lowercaseLabel.contains('feature') ||
          lowercaseName.contains('feature');

      if (isFeature && val.trim().isNotEmpty && val.toLowerCase() != 'no') {
        features.add({
          'icon': lowercaseLabel.contains('safety')
              ? Icons.security
              : Icons.drive_eta,
          'label': val,
        });
      }
    }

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
          const Text(
            'Key Features',
            style: TextStyle(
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
                const Text(
                  'Location',
                  style: TextStyle(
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
                const SizedBox(height: 4),
                Text(
                  'Posted today',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade400,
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
                final response = await AuthUser().callApi(
                  method: 'POST',
                  api: 'check_post_ads',
                  extraQuery: {
                    'originatesoft_location': 'dubai',
                    'member_id': '1',
                  },
                  data: {
                    'categoryKey': categoryKey ?? '',
                    'selectedBrandKey': selectedBrandKey ?? '',
                    'selectedModelKey': selectedModelKey ?? '',
                    'selectedValues': jsonEncode(selectedValues),
                  },
                  requireAuth: false,
                );

                if (!context.mounted) return;

                if (Navigator.canPop(context)) {
                  Navigator.pop(context); // Close loading dialog
                }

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
                      ? (response['message'] ?? 'Failed to publish ad')
                      : 'Failed to publish ad';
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
                    content: Text('Error publishing ad: $e'),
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
              child: const Center(
                child: Text(
                  'Publish for Free',
                  style: TextStyle(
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
                MaterialPageRoute(builder: (context) => const PlansPage()),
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
              child: const Center(
                child: Text(
                  'Boost My Ad - \$499',
                  style: TextStyle(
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
