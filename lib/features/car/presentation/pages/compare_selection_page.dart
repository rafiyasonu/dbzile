import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/theme/app_colors.dart';
import 'compare_page.dart';
import 'search_page.dart';
import 'car_list_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class CompareSelectionPage extends StatefulWidget {
  const CompareSelectionPage({super.key});

  @override
  State<CompareSelectionPage> createState() => _CompareSelectionPageState();
}

class _CompareSelectionPageState extends State<CompareSelectionPage> {
  final AuthUser _authUser = AuthUser();
  Map<String, dynamic>? _selectedCar1;
  Map<String, dynamic>? _selectedCar2;
  List<Map<String, dynamic>> _carsList = [];
  bool _isLoadingPopular = true;

  @override
  void initState() {
    super.initState();
    _fetchPopularCars();
  }

  Future<void> _fetchPopularCars() async {
    if (!mounted) return;
    setState(() {
      _isLoadingPopular = true;
    });
    try {
      final response = await _authUser.callApi(
        method: 'GET',
        api: 'get_ads_list/',
        extraQuery: {'page': '1'},
        requireAuth: false,
      );
      if (response != null && response['status'] == 1) {
        final List<dynamic> projects = response['data']?['all_projects'] ?? [];
        final List<Map<String, dynamic>> parsed = [];
        for (var project in projects) {
          parsed.add(_parseCarData(project));
        }
        if (mounted) {
          setState(() {
            _carsList = parsed;
            _isLoadingPopular = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingPopular = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingPopular = false;
        });
      }
    }
  }

  Map<String, dynamic> _parseCarData(Map<String, dynamic> project) {
    dynamic highlights = project['highlight_fields_data'] ?? [];
    if (highlights is String) {
      try {
        highlights = jsonDecode(highlights);
      } catch (_) {
        highlights = [];
      }
    }
    if (highlights is! List) {
      highlights = [];
    }

    String kms = '';
    String transmission = '';
    String fuelType = '';
    String modelYear = '';
    String registrationYear = '';
    String owner = '';
    String seatingCapacity = '';
    String displacement = '';

    for (var field in highlights) {
      final name = field['name'] ?? '';
      final value = field['value'] ?? '';

      if (name == 'Kilometers Driven') {
        kms = value;
      } else if (name == 'Transmission Type') {
        transmission = value.replaceAll(' Transmission', '');
      } else if (name == 'Fuel Type') {
        fuelType = value;
      } else if (name == 'Model Year') {
        modelYear = value;
      } else if (name == 'Registration Year') {
        registrationYear = value;
      } else if (name == 'Owner') {
        owner = value;
      } else if (name == 'Seating Capacity') {
        seatingCapacity = value;
      } else if (name == 'Displacement') {
        displacement = value;
      }
    }

    String title = project['project_title'] ?? '';
    if (modelYear.isNotEmpty && !title.contains(modelYear)) {
      title = '$modelYear $title';
    }

    String price = '';
    if (project['price'] != null) {
      final priceValue = double.tryParse(project['price'].toString()) ?? 0;
      final currency = project['price_currency'] ?? 'AED';
      price = '${_formatPrice(priceValue)} $currency';
    }

    String location = project['location_locality'] ?? '';
    if (location.isEmpty && project['state_name'] != null) {
      location = project['state_name'];
    }
    if (location.isEmpty && project['country_name'] != null) {
      location = project['country_name'];
    }

    String imageUrl = '';
    dynamic images = project['images'] ?? [];
    if (images is String) {
      try {
        images = jsonDecode(images);
      } catch (_) {
        images = [];
      }
    }
    if (images is List && images.isNotEmpty) {
      final firstImage = images[0];
      if (firstImage is String) {
        imageUrl = firstImage;
      } else if (firstImage is Map && firstImage['image_url'] != null) {
        imageUrl = firstImage['image_url'].toString();
      }
    }

    if (imageUrl.contains('localhost')) {
      imageUrl = imageUrl
          .replaceAll(
            'https://localhost/car-classified-static',
            'https://stranger-bristle-reference.ngrok-free.dev/car-classified-static',
          )
          .replaceAll(
            'http://localhost/car-classified-static',
            'https://stranger-bristle-reference.ngrok-free.dev/car-classified-static',
          );
    }

    String brand = project['category_subchild_name'] ?? '';
    String model = project['category_sub_subchild_name'] ?? '';

    bool isFavorite = false;
    if (project['is_favorite'] != null) {
      isFavorite =
          project['is_favorite'] == true || project['is_favorite'] == 1;
    }

    return {
      'id': project['project_id'] ?? '',
      'title': title,
      'kms': kms.isNotEmpty ? kms : 'n_a'.t(fallback: 'N/A'),
      'transmission': transmission.isNotEmpty
          ? transmission
          : 'n_a'.t(fallback: 'N/A'),
      'fuelType': fuelType.isNotEmpty ? fuelType : 'n_a'.t(fallback: 'N/A'),
      'price': price.isNotEmpty
          ? price
          : 'price_on_request'.t(fallback: 'Price on request'),
      'priceValue': double.tryParse(project['price'].toString()) ?? 0,
      'currency': project['price_currency'] ?? 'AED',
      'imageUrl': imageUrl,
      'location': location.isNotEmpty
          ? location
          : 'location_not_specified'.t(fallback: 'Location not specified'),
      'modelYear': modelYear,
      'registrationYear': registrationYear,
      'owner': owner,
      'seatingCapacity': seatingCapacity,
      'displacement': displacement,
      'brand': brand,
      'model': model,
      'projectData': project,
      'adsDetailsUrl': project['ads_details_url'] ?? '',
      'adsShareUrl': project['ads_share_url'] ?? '',
      'isFeatured': project['is_featured'] == 1,
      'postedTime': project['posted_time'] ?? '',
      'memberId': project['member_id'] ?? '',
      'categoryId': project['category_id'] ?? '',
      'is_favorite': isFavorite,
    };
  }

  String _formatPrice(double price) {
    if (price >= 10000000) {
      return '${(price / 10000000).toStringAsFixed(2)} Cr';
    } else if (price >= 100000) {
      return '${(price / 100000).toStringAsFixed(2)} Lakh';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(2)} K';
    }
    return price.toStringAsFixed(2);
  }

  Future<void> _selectCar(int slot) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const CarListPage(isSelectionMode: true),
      ),
    );

    if (result != null) {
      setState(() {
        if (slot == 1) {
          _selectedCar1 = result;
        } else {
          _selectedCar2 = result;
        }
      });
    }
  }

  void _clearSlot(int slot) {
    setState(() {
      if (slot == 1) {
        _selectedCar1 = null;
      } else {
        _selectedCar2 = null;
      }
    });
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 30),
                children: [
                  _buildInteractiveSelectionSection(),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'popular_comparisons'.t(
                            fallback: 'Popular Comparisons',
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  if (_isLoadingPopular)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (_carsList.length < 2)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          'no_dynamic_comparisons_available'.t(
                            fallback: 'No dynamic comparisons available',
                          ),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    ...List.generate(_carsList.length ~/ 2, (index) {
                      final car1 = _carsList[index * 2];
                      final car2 = _carsList[index * 2 + 1];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _buildComparisonCard(
                          context,
                          car1: car1,
                          car2: car2,
                        ),
                      );
                    }),
                ],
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
            'compare_to_buy_the_right_car'.t(
              fallback: 'Compare to buy the right car',
            ),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveSelectionSection() {
    final hasBoth = _selectedCar1 != null && _selectedCar2 != null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildSelectionSlot(1, _selectedCar1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: hasBoth
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : const Color(0xFFF2F2F2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    'vs'.t(fallback: 'VS'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: hasBoth
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              Expanded(child: _buildSelectionSlot(2, _selectedCar2)),
            ],
          ),
          if (_selectedCar1 != null || _selectedCar2 != null) ...[
            const SizedBox(height: 24),
            GestureDetector(
              onTap: hasBoth
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ComparePage(
                            car1: _selectedCar1,
                            car2: _selectedCar2,
                          ),
                        ),
                      );
                    }
                  : null,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: hasBoth
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : [],
                  gradient: hasBoth
                      ? const LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primaryGradientEnd,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : LinearGradient(
                          colors: [Colors.grey.shade300, Colors.grey.shade400],
                        ),
                ),
                child: Center(
                  child: Text(
                    'compare_selected_cars'.t(
                      fallback: 'Compare Selected Cars',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectionSlot(int slot, Map<String, dynamic>? car) {
    if (car == null) {
      return GestureDetector(
        onTap: () => _selectCar(slot),
        child: Container(
          height: 130,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9F8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${'select_car'.t(fallback: 'Select Car')} $slot',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final hasNetworkImage =
        car['imageUrl'] != null &&
        car['imageUrl'].toString().isNotEmpty &&
        car['imageUrl'].toString().startsWith('http');

    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: hasNetworkImage
                  ? Image.network(
                      car['imageUrl'],
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.directions_car,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : Image.asset(
                      car['imageUrl'] ?? 'assets/images/recommended_car1.png',
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.directions_car,
                          color: Colors.grey,
                        ),
                      ),
                    ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.05),
                    Colors.black.withOpacity(0.75),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  car['brand'].toString().toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  car['title'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => _clearSlot(slot),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard(
    BuildContext context, {
    required Map<String, dynamic> car1,
    required Map<String, dynamic> car2,
  }) {
    final title1 = car1['title'] ?? '';
    final brand1 = car1['brand'] ?? '';
    final image1 = car1['imageUrl'] ?? '';
    final price1 = car1['price'] ?? '';

    final title2 = car2['title'] ?? '';
    final brand2 = car2['brand'] ?? '';
    final image2 = car2['imageUrl'] ?? '';
    final price2 = car2['price'] ?? '';

    final hasNetwork1 = image1.toString().startsWith('http');
    final hasNetwork2 = image2.toString().startsWith('http');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            child: SizedBox(
              height: 145,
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
                                  ? NetworkImage(image1) as ImageProvider
                                  : AssetImage(image1),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Container(width: 2, color: Colors.grey.shade100),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: hasNetwork2
                                  ? NetworkImage(image2) as ImageProvider
                                  : AssetImage(image2),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primaryGradientEnd,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'vs'.t(fallback: 'Vs'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            brand1.toString().toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            title1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            price1,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            brand2.toString().toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            title2,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            price2,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ComparePage(car1: car1, car2: car2),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        'compare_now'.t(fallback: 'COMPARE NOW'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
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
}
