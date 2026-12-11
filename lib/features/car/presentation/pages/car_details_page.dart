import 'dart:math';
import 'package:dbzile/utils/auth_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'highlighted_features_page.dart';
import 'book_test_drive_page.dart';
import 'gallery_page.dart';
import 'contact_seller_page.dart';
import 'car_list_page.dart';
import 'package:dbzile/utils/translation_service.dart';

import 'package:dbzile/features/home/presentation/widgets/home_widgets.dart';

class CarDetailsPage extends StatefulWidget {
  final String adId;
  const CarDetailsPage({super.key, this.adId = '616'});

  @override
  State<CarDetailsPage> createState() => _CarDetailsPageState();
}

class _CarDetailsPageState extends State<CarDetailsPage> {
  bool _isFeaturesSelected = true;
  bool _isDescriptionExpanded = false;
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _projectData;
  Map<String, dynamic>? _carDetails;
  String? _adsShareUrl;
  String? _loggedInMemberId;
  bool _isFavorite = false;
  bool _isFavoriteLoading = false;
  final AuthUser _authUser = AuthUser();
  List<dynamic> _recommendedAds = [];

  bool get _isCurrentAdOwner {
    if (!_authUser.isLoggedIn ||
        _loggedInMemberId == null ||
        _loggedInMemberId!.isEmpty) {
      return false;
    }
    final owner = _projectData?['project_owner'];
    if (owner == null) return false;
    final ownerId = (owner['member_id'] ?? '').toString();
    return _loggedInMemberId == ownerId;
  }

  @override
  void initState() {
    super.initState();
    _fetchAdDetails();
  }

  Future<void> _fetchAdDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final results = await Future.wait([
        _authUser.callApi(
          method: 'GET',
          api: 'get_ads_details/',
          data: {'ads_id': widget.adId, 'member_id': memberId},
          requireAuth: false,
        ),
        _authUser.callApi(
          method: 'GET',
          api: 'home/',
          extraQuery: _authUser.isLoggedIn ? {'member_id': memberId} : {},
          requireAuth: _authUser.isLoggedIn,
        ),
      ]);

      final response = results[0];
      final homeResponse = results[1];

      if (response != null && response['status'] == 1) {
        List<dynamic> recommended = [];
        if (homeResponse != null &&
            homeResponse['status'] == 1 &&
            homeResponse['data'] != null) {
          recommended = homeResponse['data']['recommended_ads'] ?? [];
        }

        setState(() {
          _projectData = response['data']?['projectData'];
          _carDetails = response['data']?['car_details'];
          _loggedInMemberId = _authUser.isLoggedIn
              ? (memberData?['member_id']?.toString() ?? '')
              : '';
          var shareUrl = (response['data']?['ads_share_url'] ?? '').toString();
          if (shareUrl.contains('localhost')) {
            shareUrl = shareUrl.replaceAll(
              'https://localhost/car-classified-static',
              'https://stranger-bristle-reference.ngrok-free.dev/car-classified-static',
            );
            shareUrl = shareUrl.replaceAll(
              'http://localhost/car-classified-static',
              'https://stranger-bristle-reference.ngrok-free.dev/car-classified-static',
            );
          }
          _adsShareUrl = shareUrl.isNotEmpty ? shareUrl : null;
          _isFavorite = response['data']?['is_favorite'] ?? false;
          _recommendedAds = recommended;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response?['message'] ??
              'failed_to_load_details'.t(fallback: 'Failed to load details');
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'network_error'.t(fallback: 'Network error:') + ' $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isFavoriteLoading) return;

    if (!_authUser.isLoggedIn) {
      _showLoginRequiredDialog();
      return;
    }

    setState(() {
      _isFavoriteLoading = true;
    });

    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '';

      final requestData = {
        "project_id": widget.adId,
        "cmd": _isFavorite ? "remove" : "add",
        "action_type": "favorite",
      };

      Map<String, dynamic> extraQuery = {};
      if (memberId.isNotEmpty) {
        extraQuery['member_id'] = memberId;
      }

      print(
        "📤 Toggling favorite - Project ID: ${widget.adId}, CMD: ${requestData['cmd']}",
      );

      final response = await _authUser.callApi(
        method: "POST",
        api: "add_remove_fav_search/",
        data: requestData,
        extraQuery: extraQuery,
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        final newFavoriteState = !_isFavorite;

        setState(() {
          _isFavorite = newFavoriteState;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newFavoriteState
                  ? 'added_to_favorites'.t(fallback: 'Added to favorites')
                  : 'removed_from_favorites'.t(
                      fallback: 'Removed from favorites',
                    ),
            ),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final errorMsg =
            response?['message'] ??
            'failed_to_update_favorite'.t(
              fallback: 'Failed to update favorite',
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('network_error'.t(fallback: 'Network error:') + ' $e'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFavoriteLoading = false;
        });
      }
    }
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('login_required'.t(fallback: 'Login Required')),
          content: Text(
            'please_login_to_add_favorites'.t(
              fallback: 'Please login to add cars to your favorites.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('cancel'.t(fallback: 'Cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('login'.t(fallback: 'Login')),
            ),
          ],
        );
      },
    );
  }

  void _showReportBottomSheet() {
    final project = _projectData?['project'] ?? {};
    final title = project['project_title'] ?? '';
    final owner = _projectData?['project_owner'] ?? {};
    final memberId = owner['member_id']?.toString() ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReportBottomSheet(
        carId: widget.adId,
        carTitle: title,
        memberId: memberId,
      ),
    );
  }

  String _formatPrice(double price) {
    if (price == 0) return '0';
    final String priceStr = price.toStringAsFixed(0);
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return priceStr.replaceAllMapped(reg, (Match match) => '${match[1]},');
  }

  String _getAnyDetailValueName(String key, {String defaultValue = '--'}) {
    if (_carDetails == null) return defaultValue;
    for (var group in _carDetails!.values) {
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.orange)),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchAdDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF3B3B),
                ),
                child: Text('retry'.t(fallback: 'Retry')),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageHeader(context),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Color(0xFF322929),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildCarInfo(),
                    _buildCarImagesSection(),
                    _buildSellerSection(),
                    _buildMapSection(),
                    _buildAdInfo(),
                    _buildHighlightedFeatures(),
                    _buildDescription(),
                    _buildFeaturesAndSpecs(),
                    _buildRecommendedSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _isCurrentAdOwner
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                  child: Row(
                    children: [
                      // Contact Now Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            final project = _projectData?['project'] ?? {};
                            final fields =
                                _projectData?['project_fields_data'] ?? {};
                            final category =
                                _projectData?['project_category'] ?? {};

                            final title =
                                project['project_title'] ?? 'No Title';

                            final brand =
                                category['category_subchild_name'] ?? '';
                            final model =
                                category['category_sub_subchild_name'] ?? '';
                            String subtitle = '';
                            if (brand.isNotEmpty && model.isNotEmpty) {
                              subtitle = "$brand • $model";
                            } else if (brand.isNotEmpty) {
                              subtitle = brand;
                            } else if (model.isNotEmpty) {
                              subtitle = model;
                            }
                            if (subtitle.isEmpty) {
                              subtitle = category['category_name'] ?? '';
                            }

                            final kmsVal = fields['kilo_drvn'];
                            final kms = kmsVal != null
                                ? "$kmsVal Kms"
                                : 'N/A Kms';

                            String transmission =
                                fields['gearbox'] ??
                                fields['transmission_type'] ??
                                'N/A';
                            if (transmission == '22') {
                              transmission = 'Automatic';
                            } else if (transmission == '21') {
                              transmission = 'Manual';
                            }

                            String fuel = fields['fuel_type'] ?? 'N/A';
                            if (fuel == '45') {
                              fuel = 'Petrol';
                            } else if (fuel == '46') {
                              fuel = 'Diesel';
                            }

                            final specsStr = "$kms  •  $transmission  •  $fuel";
                            final priceVal = project['price'] ?? '0.00';
                            final currency = (project['price_currency'] ?? '')
                                .toString()
                                .trim();
                            final displayCurrency = currency.isNotEmpty
                                ? currency
                                : 'AED';
                            double parsedPrice =
                                double.tryParse(priceVal.toString()) ?? 0;
                            final String formattedPriceVal = _formatPrice(
                              parsedPrice,
                            );
                            final priceStr = parsedPrice > 0
                                ? "$formattedPriceVal $displayCurrency"
                                : "N/A";

                            final files =
                                _projectData?['project_files']
                                    as List<dynamic>?;
                            String? imageUrl;
                            if (files != null && files.isNotEmpty) {
                              imageUrl = files[0]?.toString();
                              if (imageUrl != null &&
                                  imageUrl.contains('localhost')) {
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
                            }

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ContactSellerPage(
                                  projectId: widget.adId,
                                  carTitle: title,
                                  carSubtitle: subtitle,
                                  carSpecs: specsStr,
                                  carPrice: priceStr,
                                  imageUrl: imageUrl,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            height: 50,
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
                                'contact_now'.t(fallback: 'Contact Now'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Free Test Drive Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            final project = _projectData?['project'] ?? {};
                            final fields =
                                _projectData?['project_fields_data'] ?? {};

                            final title =
                                project['project_title'] ?? 'No Title';

                            final kmsVal = fields['kilo_drvn'];
                            final kms = kmsVal != null
                                ? "$kmsVal Kms"
                                : 'N/A Kms';

                            String transmission =
                                fields['gearbox'] ??
                                fields['transmission_type'] ??
                                'N/A';
                            if (transmission == '22') {
                              transmission = 'Automatic';
                            } else if (transmission == '21') {
                              transmission = 'Manual';
                            }

                            String fuel = fields['fuel_type'] ?? 'N/A';
                            if (fuel == '45') {
                              fuel = 'Petrol';
                            } else if (fuel == '46') {
                              fuel = 'Diesel';
                            }

                            final specsStr = "$kms  •  $transmission  •  $fuel";
                            final priceVal = project['price'] ?? '0.00';
                            final currency = (project['price_currency'] ?? '')
                                .toString()
                                .trim();
                            final displayCurrency = currency.isNotEmpty
                                ? currency
                                : 'AED';
                            double parsedPrice =
                                double.tryParse(priceVal.toString()) ?? 0;
                            final String formattedPriceVal = _formatPrice(
                              parsedPrice,
                            );
                            final priceStr = parsedPrice > 0
                                ? "$formattedPriceVal $displayCurrency"
                                : "N/A";

                            final files =
                                _projectData?['project_files']
                                    as List<dynamic>?;
                            String? imageUrl;
                            if (files != null && files.isNotEmpty) {
                              imageUrl = files[0]?.toString();
                              if (imageUrl != null &&
                                  imageUrl.contains('localhost')) {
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
                            }

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookTestDrivePage(
                                  projectId: widget.adId,
                                  carTitle: title,
                                  carSpecs: specsStr,
                                  carPrice: priceStr,
                                  imageUrl: imageUrl,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF991C22), Color(0xFFFF2E39)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'free_test_drive'.t(
                                  fallback: 'Free Test Drive',
                                ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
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
              ),
            ),
    );
  }

  Widget _buildImageHeader(BuildContext context) {
    return Stack(
      children: [
        // Dark background for the bottom section
        Container(
          height: 450,
          width: double.infinity,
          color: const Color(0xFF322929),
        ),
        ClipPath(
          clipper: HeaderClipper(),
          child: Container(
            height: 338,
            width: double.infinity,
            color: const Color(0xFFF2F2F2),
            child: () {
              final files = _projectData?['project_files'] as List<dynamic>?;
              String? imageUrl;
              if (files != null && files.isNotEmpty) {
                imageUrl = files[0]?.toString();
              }

              if (imageUrl != null && imageUrl.isNotEmpty) {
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
                return Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/car_details1.png',
                    fit: BoxFit.cover,
                  ),
                );
              }
              return Image.asset(
                'assets/images/car_details1.png',
                fit: BoxFit.cover,
              );
            }(),
          ),
        ),
        // Top Navigation Buttons
        Positioned(
          top: 42,
          left: 15,
          right: 15,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCircleButton(
                Icons.arrow_back,
                onTap: () => Navigator.pop(context),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: _toggleFavorite,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: _isFavoriteLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.red,
                              ),
                            )
                          : Icon(
                              _isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.red,
                              size: 20,
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildCircleButton(
                    Icons.share_outlined,
                    onTap: () {
                      final shareUrl = _adsShareUrl ?? '';
                      if (shareUrl.isNotEmpty) {
                        Share.share(shareUrl);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'share_url_not_available'.t(
                                fallback: 'Share URL not available',
                              ),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        // Category Icons Section
        Positioned(
          bottom: 38,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildThumbIcon(
                'exterior'.t(fallback: 'Exterior'),
                'assets/images/exterior.png',
                isSelected: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GalleryPage(),
                    ),
                  );
                },
              ),
              _buildThumbIcon(
                'interior'.t(fallback: 'Interior'),
                'assets/images/interior.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GalleryPage(),
                    ),
                  );
                },
              ),
              _buildThumbIcon(
                'features'.t(fallback: 'Features'),
                'assets/images/features.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GalleryPage(),
                    ),
                  );
                },
              ),
              _buildThumbIcon(
                'highlights'.t(fallback: 'Highlights'),
                Icons.auto_awesome,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GalleryPage(),
                    ),
                  );
                },
              ),
              _buildThumbIcon(
                'tyres'.t(fallback: 'Tyres'),
                'assets/images/tyers.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GalleryPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCircleButton(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.black, size: 20),
      ),
    );
  }

  Widget _buildThumbIcon(
    String label,
    dynamic iconData, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white10,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: iconData is IconData
                    ? Container(
                        color: Colors.white,
                        child: Icon(iconData, color: Colors.orange, size: 30),
                      )
                    : Image.asset(
                        iconData,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const Icon(
                          Icons.directions_car,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade400,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarInfo() {
    final project = _projectData?['project'] ?? {};
    final fields = _projectData?['project_fields_data'] ?? {};
    final category = _projectData?['project_category'] ?? {};

    final title = project['project_title'] ?? 'No Title';

    final brand = category['category_subchild_name'] ?? '';
    final model = category['category_sub_subchild_name'] ?? '';
    String subtitle = '';
    if (brand.isNotEmpty && model.isNotEmpty) {
      subtitle = "$brand • $model";
    } else if (brand.isNotEmpty) {
      subtitle = brand;
    } else if (model.isNotEmpty) {
      subtitle = model;
    }
    if (subtitle.isEmpty) {
      subtitle = category['category_name'] ?? '';
    }

    final kmsVal = fields['kilo_drvn'];
    final kms = kmsVal != null ? "$kmsVal Kms" : 'N/A Kms';

    String transmission =
        fields['gearbox'] ?? fields['transmission_type'] ?? 'N/A';
    if (transmission == '22') {
      transmission = 'Automatic';
    } else if (transmission == '21') {
      transmission = 'Manual';
    }

    String fuel = fields['fuel_type'] ?? 'N/A';
    if (fuel == '45') {
      fuel = 'Petrol';
    } else if (fuel == '46') {
      fuel = 'Diesel';
    }

    final specsStr = "$kms  •  $transmission  •  $fuel";
    final priceVal = project['price'] ?? '0.00';
    final currency = (project['price_currency'] ?? '').toString().trim();
    final displayCurrency = currency.isNotEmpty ? currency : 'AED';
    double parsedPrice = double.tryParse(priceVal.toString()) ?? 0;
    final bool hasPrice = parsedPrice > 0;
    final String formattedPriceVal = _formatPrice(parsedPrice);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            specsStr,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          if (hasPrice)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: formattedPriceVal,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: displayCurrency,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'price_on_request'.t(fallback: 'Price on request'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSellerSection() {
    final owner = _projectData?['project_owner'] ?? {};
    final String sellerName = owner['member_name'] ?? 'Seller';
    final String registerDate = owner['member_register_date'] ?? '';

    String memberSince = 'member'.t(fallback: 'Member');
    if (registerDate.isNotEmpty) {
      try {
        final dateTime = DateTime.parse(registerDate);
        final months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        memberSince =
            "${'member_since'.t(fallback: 'Member since')} ${months[dateTime.month - 1].toLowerCase().t(fallback: months[dateTime.month - 1])} ${dateTime.year}";
      } catch (_) {
        memberSince =
            "${'member_since'.t(fallback: 'Member since')} $registerDate";
      }
    }

    String? picUrl = owner['member_pic'];
    if (picUrl != null) {
      if (picUrl.contains('localhost')) {
        picUrl = picUrl.replaceAll(
          'https://localhost/car-classified-static',
          'https://stranger-bristle-reference.ngrok-free.dev/car-classified-static',
        );
        picUrl = picUrl.replaceAll(
          'http://localhost/car-classified-static',
          'https://stranger-bristle-reference.ngrok-free.dev/car-classified-static',
        );
      }
    }
    final bool hasPic =
        picUrl != null &&
        picUrl.isNotEmpty &&
        !picUrl.contains('default-member-logo.png');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: hasPic
                ? NetworkImage(picUrl!) as ImageProvider
                : const AssetImage('assets/images/profile.png'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'posted_by'.t(fallback: 'Posted By') + ' $sellerName',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.black38,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  memberSince,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF2D2F3A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection() {
    final location = _projectData?['project_location'] ?? {};
    final locality = (location['location_locality'] ?? '').toString();
    final latStr = (location['location_lat'] ?? '').toString();
    final lonStr = (location['location_long'] ?? '').toString();

    final double? lat = double.tryParse(latStr);
    final double? lon = double.tryParse(lonStr);
    final bool hasCoordinates = lat != null && lon != null;

    return GestureDetector(
      onTap: () async {
        Uri? url;
        if (hasCoordinates) {
          url = Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=$lat,$lon',
          );
        } else if (locality.isNotEmpty) {
          url = Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(locality)}',
          );
        }

        if (url != null) {
          try {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } catch (e) {
            debugPrint('Could not launch map URL: $e');
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.all(15),
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: [
              Positioned.fill(
                child: hasCoordinates
                    ? LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final height = constraints.maxHeight;

                          const int zoom = 14;
                          // Calculate tile fractions
                          final double xFractional =
                              (lon + 180.0) / 360.0 * 16384.0; // 16384 is 2^14
                          final double latRad = lat * pi / 180.0;
                          final double yFractional =
                              (1.0 -
                                  log(tan(latRad) + 1.0 / cos(latRad)) / pi) /
                              2.0 *
                              16384.0;

                          final double centerX = xFractional * 256.0;
                          final double centerY = yFractional * 256.0;

                          final double minX = centerX - (width / 2.0);
                          final double maxX = centerX + (width / 2.0);
                          final double minY = centerY - (height / 2.0);
                          final double maxY = centerY + (height / 2.0);

                          final int minTileX = (minX / 256.0).floor();
                          final int maxTileX = (maxX / 256.0).floor();
                          final int minTileY = (minY / 256.0).floor();
                          final int maxTileY = (maxY / 256.0).floor();

                          final List<Widget> tileWidgets = [];

                          for (int tx = minTileX; tx <= maxTileX; tx++) {
                            for (int ty = minTileY; ty <= maxTileY; ty++) {
                              final String subdomain = [
                                'a',
                                'b',
                                'c',
                                'd',
                              ][(tx + ty).abs() % 4];
                              final String tileUrl =
                                  'https://$subdomain.basemaps.cartocdn.com/rastertiles/voyager/$zoom/$tx/$ty.png';

                              final double tileLeft =
                                  (tx * 256.0) - centerX + (width / 2.0);
                              final double tileTop =
                                  (ty * 256.0) - centerY + (height / 2.0);

                              tileWidgets.add(
                                Positioned(
                                  left: tileLeft,
                                  top: tileTop,
                                  width: 256.0,
                                  height: 256.0,
                                  child: Image.network(
                                    tileUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: const Color(0xFFF4F3F0),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }
                          }

                          return Stack(children: tileWidgets);
                        },
                      )
                    : Image.asset('assets/images/map.png', fit: BoxFit.cover),
              ),
              const Center(
                child: Icon(Icons.location_on, color: Colors.red, size: 40),
              ),
              if (locality.isNotEmpty)
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      locality,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdInfo() {
    final project = _projectData?['project'] ?? {};
    final adId = project['project_id'] ?? widget.adId;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${'ad_id'.t(fallback: 'AD ID')} $adId',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: _showReportBottomSheet,
                child: Text(
                  'report_this_ad'.t(fallback: 'REPORT THIS AD'),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedFeatures() {
    return _buildSectionContainer(
      title: 'highlighted_features'.t(fallback: 'Highlighted Features'),
      child: Column(
        children: [
          _buildFeatureGrid(),
          const SizedBox(height: 0),
          _buildOutlineButton(
            'see_all_features'.t(fallback: 'See all Features'),
            textColor: Colors.red,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      HighlightedFeaturesPage(carDetails: _carDetails),
                ),
              );
            },
          ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    final engine = _getAnyDetailValueName('engine_type');
    final regYr = _getAnyDetailValueName('reg_yr');
    final seats = _getAnyDetailValueName('seating_capacity');
    final kmsVal = _getAnyDetailValueName('kilo_drvn');
    final kms = kmsVal != '--' ? "$kmsVal Km" : '--';
    final ins = _getAnyDetailValueName('insurance');
    final color = _getAnyDetailValueName('color');

    final items = [
      {'engine'.t(fallback: 'Engine'): engine},
      {'registration_year'.t(fallback: 'Registration Year'): regYr},
      {'seat_capacity'.t(fallback: 'Seat Capacity'): seats},
      {'kms_driven'.t(fallback: 'Kms Driven'): kms},
      {'insurance'.t(fallback: 'Insurance'): ins},
      {'color'.t(fallback: 'Color'): color},
    ];

    List<Widget> rows = [];
    for (int i = 0; i < items.length; i += 2) {
      final item1 = items[i];
      final item2 = (i + 1 < items.length) ? items[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildFeatureItem(item1.keys.first, item1.values.first),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: item2 != null
                    ? _buildFeatureItem(item2.keys.first, item2.values.first)
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildFeatureItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D2F3A),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    final additional = _projectData?['project_additional'] ?? {};
    final String description =
        additional['project_description'] ?? 'No description provided.';

    return _buildSectionContainer(
      title: 'description'.t(fallback: 'Description'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 5),
          Text(
            description,
            maxLines: _isDescriptionExpanded ? null : 3,
            overflow: _isDescriptionExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (description.length > 100) ...[
            const SizedBox(height: 15),
            _buildOutlineButton(
              _isDescriptionExpanded
                  ? 'read_less'.t(fallback: 'Read Less')
                  : 'read_more'.t(fallback: 'Read More'),
              textColor: Colors.red,
              onTap: () {
                setState(() {
                  _isDescriptionExpanded = !_isDescriptionExpanded;
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeaturesAndSpecs() {
    return _buildSectionContainer(
      title: 'features_specifications'.t(fallback: 'Features & Specifications'),
      child: Column(
        children: [
          const SizedBox(height: 15),
          Row(
            children: [
              _buildTab(
                'features_title'.t(fallback: 'FEATURES'),
                _isFeaturesSelected,
                onTap: () {
                  setState(() => _isFeaturesSelected = true);
                },
              ),
              _buildTab(
                'specifications_title'.t(fallback: 'SPECIFICATIONS'),
                !_isFeaturesSelected,
                onTap: () {
                  setState(() => _isFeaturesSelected = false);
                },
              ),
            ],
          ),
          const SizedBox(height: 25),
          _isFeaturesSelected
              ? _buildFeaturesContent()
              : _buildSpecificationsContent(),
          const SizedBox(height: 20),
          _buildOutlineButton(
            'view_all_features'.t(fallback: 'View all features'),
            textColor: Colors.red,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      HighlightedFeaturesPage(carDetails: _carDetails),
                ),
              );
            },
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }

  Widget _buildFeaturesContent() {
    final List<String> comfort = [];
    final List<String> interior = [];
    final List<String> safety = [];
    final List<String> exterior = [];
    final List<String> entertainment = [];

    const interiorKeys = {
      'elec_multi_trip',
      'tachometer',
      'digital_clock',
      'lthr_wrppd_strng',
      'srt_stp_btn',
    };

    bool isFeatureTrue(dynamic value) {
      if (value == null) return false;
      final valStr = value.toString().toLowerCase().trim();
      return valStr == 'yes' || valStr == '1' || valStr == 'true';
    }

    if (_carDetails != null) {
      // Comfort & Interior
      final interiorComfortList = _carDetails!['interior_comfort'];
      if (interiorComfortList is List) {
        for (var item in interiorComfortList) {
          if (item is Map && isFeatureTrue(item['value'])) {
            final label = (item['label'] ?? '').toString();
            final key = (item['key'] ?? '').toString();
            if (label.isNotEmpty) {
              if (interiorKeys.contains(key)) {
                interior.add(label);
              } else {
                comfort.add(label);
              }
            }
          }
        }
      }

      // Safety
      final safetyList = _carDetails!['safety'];
      if (safetyList is List) {
        for (var item in safetyList) {
          if (item is Map && isFeatureTrue(item['value'])) {
            final label = (item['label'] ?? '').toString();
            if (label.isNotEmpty) {
              safety.add(label);
            }
          }
        }
      }

      // Exterior
      final exteriorList = _carDetails!['exterior'];
      if (exteriorList is List) {
        for (var item in exteriorList) {
          if (item is Map && isFeatureTrue(item['value'])) {
            final label = (item['label'] ?? '').toString();
            if (label.isNotEmpty) {
              exterior.add(label);
            }
          }
        }
      }

      // Entertainment
      final entertainmentList = _carDetails!['entertainment'];
      if (entertainmentList is List) {
        for (var item in entertainmentList) {
          if (item is Map && isFeatureTrue(item['value'])) {
            final label = (item['label'] ?? '').toString();
            if (label.isNotEmpty) {
              entertainment.add(label);
            }
          }
        }
      }
    }

    return Column(
      children: [
        if (comfort.isNotEmpty) ...[
          _buildFeatureSubSection(
            'comfort_convenience'.t(fallback: 'COMFORT & CONVENIENCE'),
            comfort,
          ),
          const SizedBox(height: 20),
        ],
        if (interior.isNotEmpty) ...[
          _buildFeatureSubSection(
            'interior_title'.t(fallback: 'INTERIOR'),
            interior,
          ),
          const SizedBox(height: 20),
        ],
        if (safety.isNotEmpty) ...[
          _buildFeatureSubSection('safety_title'.t(fallback: 'SAFETY'), safety),
          const SizedBox(height: 20),
        ],
        if (exterior.isNotEmpty) ...[
          _buildFeatureSubSection(
            'exterior_title'.t(fallback: 'EXTERIOR'),
            exterior,
          ),
          const SizedBox(height: 20),
        ],
        if (entertainment.isNotEmpty) ...[
          _buildFeatureSubSection(
            'entertainment_title'.t(fallback: 'ENTERTAINMENT'),
            entertainment,
          ),
        ],
        if (comfort.isEmpty &&
            interior.isEmpty &&
            safety.isEmpty &&
            exterior.isEmpty &&
            entertainment.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'no_features_specified'.t(fallback: 'No features specified'),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSpecificationsContent() {
    String val(String key) => _getAnyDetailValueName(key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSpecSection(
          'engine_transmission'.t(fallback: 'ENGINE & TRANSMISSION'),
          [
            {
              'engine_displacement'.t(fallback: 'Engine Displacement'): val(
                'displacement',
              ),
            },
            {
              'turbo_charger'.t(fallback: 'Turbo Charger'): val(
                'turbo_charger',
              ),
            },
            {'super_charge'.t(fallback: 'Super Charge'): val('super_charge')},
            {
              'no_of_cylinders'.t(fallback: 'No. of Cylinders'): val(
                'no_of_cynlinder',
              ),
            },
            {
              'valve_configuration'.t(fallback: 'Valve Configuration'): val(
                'valve_configuration',
              ),
            },
          ],
        ),
        const SizedBox(height: 20),
        _buildSpecSection(
          'fuel_performance'.t(fallback: 'FUEL & PERFORMANCE'),
          [
            {'fuel_type'.t(fallback: 'Fuel Type'): val('fuel_type')},
            {
              'fuel_tank_capacity'.t(fallback: 'Fuel Tank Capacity'): val(
                'fuel_tank_capacity',
              ),
            },
            {
              'emission_norm'.t(fallback: 'Emission Norm'): val(
                'emission_norm_compliance',
              ),
            },
            {'top_speed'.t(fallback: 'Top Speed'): val('top_speed')},
          ],
        ),
        const SizedBox(height: 20),
        _buildSpecSection(
          'suspension_steering_brakes'.t(
            fallback: 'SUSPENSION, STEERING & BRAKES',
          ),
          [
            {
              'front_suspension'.t(fallback: 'Front Suspension'): val(
                'front_suspension',
              ),
            },
            {
              'rear_suspension'.t(fallback: 'Rear Suspension'): val(
                'rear_suspension',
              ),
            },
            {
              'front_brake_type'.t(fallback: 'Front Brake Type'): val(
                'front_brake_typ',
              ),
            },
            {
              'rear_brake_type'.t(fallback: 'Rear Brake Type'): val(
                'rear_brake_typ',
              ),
            },
          ],
        ),
        const SizedBox(height: 20),
        _buildSpecSection(
          'dimensions_capacity'.t(fallback: 'DIMENSIONS & CAPACITY'),
          [
            {'length'.t(fallback: 'Length'): val('length')},
            {'width'.t(fallback: 'Width'): val('width')},
            {'height'.t(fallback: 'Height'): val('height')},
            {
              'seating_capacity'.t(fallback: 'Seating Capacity'): val(
                'seating_capacity',
              ),
            },
            {
              'ground_clearance'.t(fallback: 'Ground Clearance'): val(
                'ground_clearance_unladen',
              ),
            },
          ],
        ),
      ],
    );
  }

  Widget _buildSpecSection(String title, List<Map<String, String>> items) {
    List<Widget> rows = [];
    for (int i = 0; i < items.length; i += 2) {
      final item1 = items[i];
      final item2 = (i + 1 < items.length) ? items[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildSpecItem(item1.keys.first, item1.values.first),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: item2 != null
                    ? _buildSpecItem(item2.keys.first, item2.values.first)
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        ...rows,
      ],
    );
  }

  Widget _buildSpecItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildTab(String label, bool isActive, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: isActive ? Colors.red : Colors.grey.shade200,
                width: 2,
              ),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isActive ? Colors.black : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureSubSection(String title, List<String> features) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 10),
        ...features.map(
          (f) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                const SizedBox(width: 10),
                Text(
                  f,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendedSection() {
    if (_recommendedAds.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'recommended_used_cars'.t(fallback: 'Recommended used cars'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _recommendedAds.map((ad) {
                final String id = ad['project_id']?.toString() ?? '';
                final String title = ad['project_title']?.toString() ?? '';
                final String priceVal = ad['price']?.toString() ?? '0.00';
                final String currency =
                    ad['price_currency']?.toString() ?? 'AED';
                final String year = ad['reg_yr']?.toString() ?? '';
                final String brand =
                    (ad['category_subchild_name'] ?? ad['category_name'] ?? '')
                        .toString();
                final String model = (ad['category_sub_subchild_name'] ?? '')
                    .toString();
                final String variant =
                    (ad['category_sub_sub_subchild_name'] ?? '').toString();
                final String mileage = ad['kilo_drvn'] != null
                    ? '${ad['kilo_drvn'].toString()} km'
                    : '';

                String fuel = '';
                String transmission = '';
                if (ad['highlight_fields_data'] is List) {
                  for (var field in ad['highlight_fields_data']) {
                    if (field['name'] == 'Fuel Type') {
                      fuel = field['value']?.toString() ?? '';
                    } else if (field['name'] == 'Transmission Type') {
                      transmission = field['value']?.toString() ?? '';
                    }
                  }
                }

                final String? imageUrl =
                    (ad['images'] is List && (ad['images'] as List).isNotEmpty)
                    ? (ad['images'] as List).first?.toString()
                    : null;

                final bool isFavorite =
                    ad['is_favorite'] == true ||
                    ad['is_favorite'] == 1 ||
                    ad['is_favorite'] == '1';

                return RecommendedCarCard(
                  adId: id,
                  imageUrl: imageUrl,
                  year: year,
                  brand: brand,
                  model: model,
                  variant: title,
                  mileage: mileage,
                  fuel: fuel,
                  transmission: transmission,
                  price: priceVal,
                  currency: currency,
                  isFavorite: isFavorite,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const SizedBox(height: 0),
          child,
        ],
      ),
    );
  }

  Widget _buildOutlineButton(
    String text, {
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 45,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: textColor ?? const Color(0xFF2D2F3A),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCarImagesSection() {
    final List<dynamic>? files =
        _projectData?['project_files'] as List<dynamic>?;
    if (files == null || files.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildSectionContainer(
      title: 'images'.t(fallback: 'Images'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: files.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                String imageUrl = files[index]?.toString() ?? '';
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

                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 150,
                    color: Colors.grey.shade100,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 60);

    var firstControlPoint = Offset(size.width / 2, size.height);
    var firstEndPoint = Offset(size.width, size.height - 60);

    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
