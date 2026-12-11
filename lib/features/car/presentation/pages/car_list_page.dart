import 'dart:convert';

import 'package:dbzile/utils/auth_user.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'filter_page.dart';
import 'contact_seller_page.dart';
import 'car_details_page.dart';
import 'book_test_drive_page.dart';
import '../../../location/presentation/pages/location_selection_page.dart';
import '../../../profile/presentation/pages/wishlist.dart';
import 'search_page.dart';
import 'compare_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class CarListPage extends StatefulWidget {
  final String? categoryId;
  final Map<String, dynamic>? initialFilters;
  final bool isSelectionMode;
  const CarListPage({
    super.key,
    this.categoryId,
    this.initialFilters,
    this.isSelectionMode = false,
  });

  @override
  State<CarListPage> createState() => _CarListPageState();
}

class _CarListPageState extends State<CarListPage> {
  final List<Map<String, dynamic>> _selectedCars = [];
  List<Map<String, dynamic>> _carList = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();
  final AuthUser _authUser = AuthUser();
  String _currentSort = 'n2o'; // Default sort key
  Map<String, dynamic> _activeFilters = {};

  void _onFiltersChanged(Map<String, dynamic> filters) {
    setState(() {
      _activeFilters = filters;
      _currentPage = 1;
      _hasMore = true;
    });
    _fetchCarList();
  }

  void _onSortChanged(String newSortKey) {
    setState(() {
      _currentSort = newSortKey;
      _currentPage = 1;
      _hasMore = true;
    });
    _fetchCarList();
  }

  @override
  void initState() {
    super.initState();
    if (widget.categoryId != null) {
      _activeFilters['category_id'] = widget.categoryId;
    }
    if (widget.initialFilters != null) {
      _activeFilters.addAll(widget.initialFilters!);
    }
    _fetchCarList();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMoreCars();
      }
    }
  }

  Future<void> _fetchCarList({bool isLoadMore = false}) async {
    if (isLoadMore) {
      setState(() {
        _isLoadingMore = true;
      });
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // Build extra query parameters
      Map<String, dynamic> extraQuery = {
        "page": _currentPage.toString(),
        "sort": _currentSort,
        ..._activeFilters,
      };

      // Add member_id if user is logged in
      if (_authUser.isLoggedIn) {
        final memberData = await _authUser.getMemberData();
        if (memberData != null && memberData['member_id'] != null) {
          extraQuery["member_id"] = memberData['member_id'].toString();
          print("✅ Member ID added to query: ${memberData['member_id']}");
        }
      }

      final response = await _authUser.callApi(
        method: "GET",
        api: "get_ads_list/",
        extraQuery: extraQuery,
        requireAuth: false,
      );

      final responseStr = "CarList Response: $response";
      final pattern = RegExp('.{1,800}');
      pattern.allMatches(responseStr).forEach((match) => print(match.group(0)));

      if (response != null && response['status'] == 1) {
        final data = response['data'];
        final List<dynamic> projects = data['all_projects'] ?? [];
        _totalPages = data['total_page'] ?? 1;

        List<Map<String, dynamic>> newCars = [];
        for (var project in projects) {
          newCars.add(_parseCarData(project));
        }

        setState(() {
          if (isLoadMore) {
            _carList.addAll(newCars);
          } else {
            _carList = newCars;
          }
          _isLoading = false;
          _isLoadingMore = false;
          _hasMore = _currentPage < _totalPages;
        });
      } else {
        setState(() {
          _errorMessage =
              response?['message'] ??
              'failed_to_load_car_list'.t(fallback: 'Failed to load car list');
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'network_error'.t(fallback: 'Network error:') + ' $e';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMoreCars() async {
    if (_currentPage < _totalPages) {
      _currentPage++;
      await _fetchCarList(isLoadMore: true);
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

    if (kms.isEmpty &&
        project['kilo_drvn'] != null &&
        project['kilo_drvn'].toString().isNotEmpty) {
      kms = project['kilo_drvn'].toString();
      final doubleVal = double.tryParse(kms);
      if (doubleVal != null) {
        kms = "${_formatPrice(doubleVal)} km";
      }
    }
    if (transmission.isEmpty &&
        project['transmission_type'] != null &&
        project['transmission_type'].toString().isNotEmpty) {
      final transVal = project['transmission_type'].toString();
      if (transVal == '22') {
        transmission = 'Manual';
      } else if (transVal == '23') {
        transmission = 'Automatic';
      } else {
        transmission = transVal;
      }
    }
    if (fuelType.isEmpty &&
        project['fuel_type'] != null &&
        project['fuel_type'].toString().isNotEmpty) {
      final fuelVal = project['fuel_type'].toString();
      if (fuelVal == '45') {
        fuelType = 'Petrol';
      } else if (fuelVal == '46') {
        fuelType = 'Diesel';
      } else if (fuelVal == '47') {
        fuelType = 'CNG';
      } else if (fuelVal == '48') {
        fuelType = 'Electric';
      } else if (fuelVal == '49') {
        fuelType = 'Hybrid';
      } else {
        fuelType = fuelVal;
      }
    }
    if (modelYear.isEmpty &&
        project['reg_yr'] != null &&
        project['reg_yr'].toString().isNotEmpty) {
      modelYear = project['reg_yr'].toString();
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

    // Extract is_favorite from the API response
    bool isFavorite = false;
    if (project['is_favorite'] != null) {
      isFavorite =
          project['is_favorite'] == true || project['is_favorite'] == 1;
    }

    print("🔖 Car ${project['project_id']} - is_favorite: $isFavorite");

    return {
      'id': project['project_id'] ?? '',
      'title': title,
      'kms': kms.isNotEmpty ? kms : 'N/A',
      'transmission': transmission.isNotEmpty ? transmission : 'N/A',
      'fuelType': fuelType.isNotEmpty ? fuelType : 'N/A',
      'price': price.isNotEmpty ? price : 'Price on request',
      'priceValue': double.tryParse(project['price'].toString()) ?? 0,
      'currency': project['price_currency'] ?? 'AED',
      'imageUrl': imageUrl,
      'location': location.isNotEmpty ? location : 'Location not specified',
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

  void _toggleCompare(Map<String, dynamic> car, bool isSelected) {
    setState(() {
      if (isSelected) {
        if (!_selectedCars.any((c) => c['id'] == car['id'])) {
          _selectedCars.add(car);
        }
      } else {
        _selectedCars.removeWhere((c) => c['id'] == car['id']);
      }
    });
  }

  // Method to update favorite status in the list
  void updateFavoriteStatus(String carId, bool newFavoriteStatus) {
    setState(() {
      final index = _carList.indexWhere((car) => car['id'] == carId);
      if (index != -1) {
        _carList[index]['is_favorite'] = newFavoriteStatus;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Stack(
        children: [
          Column(
            children: [
              const ListHeader(),
              FilterBar(
                currentSort: _currentSort,
                onSortChanged: _onSortChanged,
                onFiltersChanged: _onFiltersChanged,
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _currentPage = 1;
                    _hasMore = true;
                    await _fetchCarList();
                  },
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      if (_isLoading && _carList.isEmpty)
                        const SliverFillRemaining(
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.orange,
                            ),
                          ),
                        ),

                      if (_errorMessage != null && _carList.isEmpty)
                        SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () {
                                    _currentPage = 1;
                                    _fetchCarList();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF3B3B),
                                  ),
                                  child: Text('retry'.t(fallback: 'Retry')),
                                ),
                              ],
                            ),
                          ),
                        ),

                      if (!_isLoading &&
                          _carList.isEmpty &&
                          _errorMessage == null)
                        SliverFillRemaining(
                          child: Center(
                            child: Text(
                              'no_ads_available'.t(
                                fallback: 'No Ads available',
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),

                      if (_carList.isNotEmpty)
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index < _carList.length) {
                                final car = _carList[index];
                                return CarListCard(
                                  key: ValueKey(car['id']),
                                  carData: car,
                                  isSelectionMode: widget.isSelectionMode,
                                  isSelected: _selectedCars.any(
                                    (c) => c['id'] == car['id'],
                                  ),
                                  onCompareChanged: (selected) =>
                                      _toggleCompare(car, selected),
                                  onFavoriteToggled: (carId, newStatus) {
                                    updateFavoriteStatus(carId, newStatus);
                                  },
                                );
                              } else if (_isLoadingMore) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.orange,
                                    ),
                                  ),
                                );
                              } else if (!_hasMore && _carList.isNotEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'no_more_cars_to_load'.t(
                                        fallback: 'No more cars to load',
                                      ),
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                            childCount:
                                _carList.length +
                                (_isLoadingMore ||
                                        (!_hasMore && _carList.isNotEmpty)
                                    ? 1
                                    : 0),
                          ),
                        ),

                      const SliverToBoxAdapter(child: SizedBox(height: 50)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_selectedCars.isNotEmpty)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 2,
              left: 0,
              right: 0,
              child: Center(child: _buildCompareBottomBar()),
            ),
        ],
      ),
    );
  }

  Widget _buildCompareBottomBar() {
    return GestureDetector(
      onTap: () {
        if (_selectedCars.length != 2) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                'please_select_2_cars_to_compare'.t(
                  fallback: 'Please select 2 cars to compare',
                ),
              ),
            ),
          );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ComparePage(car1: _selectedCars[0], car2: _selectedCars[1]),
          ),
        );
      },
      child: Container(
        height: 62,
        width: 240,
        decoration: BoxDecoration(
          color: const Color(0xFFFF5D00),
          borderRadius: BorderRadius.circular(38),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.only(left: 24, right: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'view_compare'.t(fallback: 'View Compare'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.15,
                    ),
                  ),
                  const SizedBox(height: 0),
                  Text(
                    _selectedCars.length == 1
                        ? '1_car'.t(fallback: '1 Car')
                        : '${_selectedCars.length} ${'cars'.t(fallback: 'Cars')}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomPaint(
                  size: const Size(20, 20),
                  painter: ChevronRightPainter(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CompareIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    // Center capsule
    final centerRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: 7,
        height: 15,
      ),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(centerRect, paint);

    // Left arc: starts at top-left, curves inwards towards center, ends at bottom-left
    final leftPath = Path()
      ..moveTo(size.width / 2 - 9, size.height / 2 - 7)
      ..quadraticBezierTo(
        size.width / 2 - 5,
        size.height / 2,
        size.width / 2 - 9,
        size.height / 2 + 7,
      );
    canvas.drawPath(leftPath, paint);

    // Right arc: starts at top-right, curves inwards towards center, ends at bottom-right
    final rightPath = Path()
      ..moveTo(size.width / 2 + 9, size.height / 2 - 7)
      ..quadraticBezierTo(
        size.width / 2 + 5,
        size.height / 2,
        size.width / 2 + 9,
        size.height / 2 + 7,
      );
    canvas.drawPath(rightPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ChevronRightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.38, size.height * 0.28)
      ..lineTo(size.width * 0.62, size.height * 0.5)
      ..lineTo(size.width * 0.38, size.height * 0.72);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CarListCard extends StatefulWidget {
  final Map<String, dynamic> carData;
  final bool isSelected;
  final bool isSelectionMode;
  final ValueChanged<bool> onCompareChanged;
  final Function(String, bool) onFavoriteToggled;

  const CarListCard({
    super.key,
    required this.carData,
    required this.isSelected,
    this.isSelectionMode = false,
    required this.onCompareChanged,
    required this.onFavoriteToggled,
  });

  @override
  State<CarListCard> createState() => _CarListCardState();
}

class _CarListCardState extends State<CarListCard> {
  late bool _isFavorite;
  bool _isFavoriteLoading = false;
  final AuthUser _authUser = AuthUser();
  String? _loggedInMemberId;

  String _extractPriceValue(String price) {
    final parts = price.split(' ');
    if (parts.isEmpty) return price;
    return parts.sublist(0, parts.length - 1).join(' ');
  }

  String _extractCurrency(String price) {
    final parts = price.split(' ');
    if (parts.isEmpty) return '';
    return parts.last;
  }

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.carData['is_favorite'] ?? false;
    _loadLoggedInMemberId();
    print(
      "❤️ Car ${widget.carData['id']} - Initial favorite state: $_isFavorite",
    );
  }

  Future<void> _loadLoggedInMemberId() async {
    if (_authUser.isLoggedIn) {
      final memberData = await _authUser.getMemberData();
      if (mounted) {
        setState(() {
          _loggedInMemberId = memberData?['member_id']?.toString();
        });
      }
    }
  }

  @override
  void didUpdateWidget(CarListCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.carData['is_favorite'] != oldWidget.carData['is_favorite']) {
      _isFavorite = widget.carData['is_favorite'] ?? false;
      print(
        "🔄 Car ${widget.carData['id']} - Favorite state updated: $_isFavorite",
      );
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
      // Get member_id for the request
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '';

      // Prepare the request data exactly like Postman
      final requestData = {
        "project_id": widget.carData['id'].toString(),
        "cmd": _isFavorite ? "remove" : "add",
        "action_type": "favorite",
      };

      // Add member_id to query parameters if available
      Map<String, dynamic> extraQuery = {};
      if (memberId.isNotEmpty) {
        extraQuery['member_id'] = memberId;
      }

      print(
        "📤 Toggling favorite - Project ID: ${widget.carData['id']}, CMD: ${requestData['cmd']}",
      );
      print("📤 Request Data: $requestData");
      print("📤 Member ID: $memberId");

      final response = await _authUser.callApi(
        method: "POST",
        api: "add_remove_fav_search/",
        data: requestData,
        extraQuery: extraQuery, // Add member_id to query params
        requireAuth: true,
      );

      print("📥 Response: $response");

      if (response != null && response['status'] == 1) {
        final newFavoriteState = !_isFavorite;

        setState(() {
          _isFavorite = newFavoriteState;
        });

        // Notify parent widget to update the list
        widget.onFavoriteToggled(widget.carData['id'], newFavoriteState);

        // Show success message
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

        print("✅ Favorite toggled successfully - New state: $_isFavorite");
      } else {
        // Handle error
        final errorMsg =
            response?['message'] ??
            'failed_to_update_favorite'.t(
              fallback: 'Failed to update favorite',
            );
        print("❌ Failed to toggle favorite: $errorMsg");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("❌ Network error: $e");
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
                // Navigate to login page
                // Navigator.pushNamed(context, '/login');
              },
              child: Text('login'.t(fallback: 'Login')),
            ),
          ],
        );
      },
    );
  }

  void _showReportBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReportBottomSheet(
        carId: widget.carData['id'].toString(),
        carTitle: widget.carData['title'],
        memberId: widget.carData['memberId'] ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isOwner =
        _loggedInMemberId != null &&
        widget.carData['memberId'] != null &&
        _loggedInMemberId == widget.carData['memberId'].toString();

    return GestureDetector(
      onTap: () {
        if (widget.isSelectionMode) {
          Navigator.pop(context, widget.carData);
        } else {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  CarDetailsPage(adId: widget.carData['id'].toString()),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    const begin = Offset(1.0, 0.0);
                    const end = Offset.zero;
                    const curve = Curves.easeOutCubic;
                    var tween = Tween(
                      begin: begin,
                      end: end,
                    ).chain(CurveTween(curve: curve));
                    return SlideTransition(
                      position: animation.drive(tween),
                      child: child,
                    );
                  },
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  child:
                      widget.carData['imageUrl'] != null &&
                          widget.carData['imageUrl'].isNotEmpty
                      ? Image.network(
                          widget.carData['imageUrl'],
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 180,
                              width: double.infinity,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.directions_car,
                                size: 50,
                                color: Colors.grey,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 180,
                              width: double.infinity,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.orange,
                                ),
                              ),
                            );
                          },
                        )
                      : Container(
                          height: 180,
                          width: double.infinity,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.directions_car,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: _toggleFavorite,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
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
                ),
                // Report Icon - Added here
                Positioned(
                  bottom: 80,
                  right: 12,
                  child: GestureDetector(
                    onTap: _showReportBottomSheet,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.bug_report,
                        color: Colors.red,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                if (widget.carData['isFeatured'] == true)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3B3B),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'featured'.t(fallback: 'Featured'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                // Positioned(
                //   bottom: 0,
                //   left: 0,
                //   child: Container(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: 12,
                //       vertical: 6,
                //     ),
                //     decoration: const BoxDecoration(
                //       color: Colors.white,
                //       borderRadius: BorderRadius.only(
                //         topRight: Radius.circular(10),
                //       ),
                //     ),
                //     child: Row(
                //       children: [
                //         const Icon(
                //           Icons.location_on_outlined,
                //           color: Colors.grey,
                //           size: 14,
                //         ),
                //         const SizedBox(width: 4),
                //         SizedBox(
                //           width: MediaQuery.of(context).size.width - 100,
                //           child: Text(
                //             widget.carData['location'],
                //             style: const TextStyle(
                //               fontSize: 11,
                //               color: Colors.grey,
                //               fontWeight: FontWeight.w700,
                //             ),
                //             overflow: TextOverflow.ellipsis,
                //             maxLines: 1,
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.carData['title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${widget.carData['kms']} • ${widget.carData['transmission']} • ${widget.carData['fuelType']}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _extractPriceValue(widget.carData['price']),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D2F3A),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _extractCurrency(widget.carData['price']),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF2F2F2)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.grey,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.carData['location'],
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          widget.onCompareChanged(!widget.isSelected);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0F0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: const BoxDecoration(
                                  color: Colors.deepOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Icon(
                                    widget.isSelected ? Icons.check : Icons.add,
                                    color: Colors.white,
                                    size: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'compare'.t(fallback: 'Compare'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF333333),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isOwner) ...[
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ContactSellerPage(
                                    projectId: widget.carData['id'].toString(),
                                    carTitle:
                                        widget.carData['title']?.toString() ??
                                        '',
                                    carSubtitle:
                                        widget.carData['location']
                                            ?.toString() ??
                                        '',
                                    carSpecs:
                                        '${widget.carData['kms'] ?? ''} • ${widget.carData['transmission'] ?? ''} • ${widget.carData['fuelType'] ?? ''}',
                                    carPrice:
                                        '${_extractPriceValue(widget.carData['price'])} ${_extractCurrency(widget.carData['price'])}',
                                    imageUrl: widget.carData['imageUrl']
                                        ?.toString(),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF3B3B),
                                    Color(0xFFFF6B00),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'contact_now'.t(fallback: 'Contact Now'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookTestDrivePage(
                                    projectId: widget.carData['id'].toString(),
                                    carTitle:
                                        widget.carData['title']?.toString() ??
                                        '',
                                    carSpecs:
                                        '${widget.carData['kms'] ?? ''} • ${widget.carData['transmission'] ?? ''} • ${widget.carData['fuelType'] ?? ''}',
                                    carPrice:
                                        '${_extractPriceValue(widget.carData['price'])} ${_extractCurrency(widget.carData['price'])}',
                                    imageUrl: widget.carData['imageUrl']
                                        ?.toString(),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                color: const Color(0xFFB3261E),
                              ),
                              child: Center(
                                child: Text(
                                  'free_test_drive'.t(
                                    fallback: 'Free Test Drive',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Report Bottom Sheet Widget
class ReportBottomSheet extends StatefulWidget {
  final String carId;
  final String carTitle;
  final String memberId;

  const ReportBottomSheet({
    super.key,
    required this.carId,
    required this.carTitle,
    required this.memberId,
  });

  @override
  State<ReportBottomSheet> createState() => _ReportBottomSheetState();
}

class _ReportBottomSheetState extends State<ReportBottomSheet> {
  final List<String> _reportReasons = [
    "Non Original Content",
    "Inappropriate Content",
    "Trademark Violation",
    "Copyrights Violation",
    "Fraud",
    "Miscategorized",
    "Repetitive Listing",
    "Other",
  ];

  String? _selectedReason;

  final TextEditingController _descriptionController = TextEditingController();

  bool _isSubmitting = false;

  final AuthUser _authUser = AuthUser();

  final GlobalKey _reasonFieldKey = GlobalKey();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'please_select_a_reason'.t(fallback: 'Please select a reason'),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'please_provide_a_description'.t(
              fallback: 'Please provide a description',
            ),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final memberData = await _authUser.getMemberData();

      final memberId = memberData?['member_id']?.toString() ?? '';

      final requestData = {
        "project_id": widget.carId,
        "reason": _selectedReason,
        "additional_information": _descriptionController.text.trim(),
        "cmd": "add",
      };

      Map<String, dynamic> extraQuery = {};

      if (memberId.isNotEmpty) {
        extraQuery['member_id'] = memberId;
      }

      print("📤 Submitting report - Car ID: ${widget.carId}");
      print("📤 Request Data: $requestData");

      final response = await _authUser.callApi(
        method: "CUSTOM_POST",
        api: "report_project",
        data: requestData,
        extraQuery: extraQuery,
        requireAuth: false,
      );

      if (response != null && response['status'] == 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'report_submitted_successfully'.t(
                  fallback: 'Report submitted successfully',
                ),
              ),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pop(context);
        }
      } else {
        final errorMsg =
            response?['message'] ??
            'failed_to_submit_report'.t(fallback: 'Failed to submit report');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      print("❌ Report submission error: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'network_error'.t(fallback: 'Network error:') + ' $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              /// Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Row(
                  children: [
                    const Icon(
                      Icons.bug_report_rounded,
                      color: Colors.red,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'report_listing'.t(fallback: 'Report Listing'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                  ],
                ),
              ),

              /// Car Info Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.carTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D2F3A),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${'id'.t(fallback: 'ID')}: ${widget.carId}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              /// Reason Dropdown
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'reason_for_reporting'.t(
                        fallback: 'Reason for reporting',
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),

                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: () async {
                        final RenderBox? renderBox =
                            _reasonFieldKey.currentContext?.findRenderObject()
                                as RenderBox?;
                        if (renderBox == null) return;

                        final Offset offset = renderBox.localToGlobal(
                          Offset.zero,
                        );
                        final double fieldBottom =
                            offset.dy + renderBox.size.height;
                        final double fieldLeft = offset.dx;
                        final double fieldWidth = renderBox.size.width;

                        final String? selected = await showMenu<String>(
                          context: context,
                          color: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          position: RelativeRect.fromLTRB(
                            fieldLeft,
                            fieldBottom,
                            fieldLeft + fieldWidth,
                            fieldBottom + 200,
                          ),
                          constraints: BoxConstraints(
                            minWidth: fieldWidth,
                            maxWidth: fieldWidth,
                            maxHeight: 200,
                          ),
                          items: _reportReasons.map((reason) {
                            return PopupMenuItem<String>(
                              value: reason,
                              height: 48,
                              child: Text(
                                reason
                                    .toLowerCase()
                                    .replaceAll(' ', '_')
                                    .t(fallback: reason),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2D2F3A),
                                ),
                              ),
                            );
                          }).toList(),
                        );

                        if (selected != null) {
                          setState(() {
                            _selectedReason = selected;
                          });
                        }
                      },
                      child: Container(
                        key: _reasonFieldKey,
                        height: 50,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _selectedReason != null
                                    ? _selectedReason!
                                          .toLowerCase()
                                          .replaceAll(' ', '_')
                                          .t(fallback: _selectedReason!)
                                    : 'select_a_reason'.t(
                                        fallback: 'Select a reason',
                                      ),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _selectedReason != null
                                      ? const Color(0xFF2D2F3A)
                                      : Colors.grey,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.black87,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              /// Description Field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'description'.t(fallback: 'Description'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextFormField(
                        controller: _descriptionController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'provide_concern_details'.t(
                            fallback:
                                'Please provide detailed information about your concern...',
                          ),
                          hintStyle: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              /// Submit Button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                child: GestureDetector(
                  onTap: _isSubmitting ? null : _submitReport,
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: _isSubmitting
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                      color: _isSubmitting ? Colors.grey : null,
                    ),
                    child: Center(
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'submit_report'.t(fallback: 'Submit Report'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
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
    );
  }
}

class ListHeader extends StatefulWidget {
  const ListHeader({super.key});

  @override
  State<ListHeader> createState() => _ListHeaderState();
}

class _ListHeaderState extends State<ListHeader> {
  String _selectedLocation = 'Kolkata';

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final city = prefs.getString("selected_city");
    final locality = prefs.getString("selected_locality");
    if (mounted) {
      setState(() {
        _selectedLocation = city ?? locality ?? 'Kolkata';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 45, 15, 25),
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/images/top_bar.png'),
          fit: BoxFit.cover,
        ),
        gradient: const LinearGradient(
          colors: [Color(0xFF771217), Color(0xFF2B2A33)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(15),
          bottomRight: Radius.circular(15),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const LocationSelectionPage(fromSettings: true),
                        ),
                      ).then((_) {
                        _loadLocation();
                      });
                    },
                    child: Row(
                      children: [
                        Text(
                          _selectedLocation,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SearchPage(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.search,
                        color: Colors.white70,
                        size: 24,
                      ),
                    ),
                  ),
                  // const SizedBox(width: 12),
                  // GestureDetector(
                  //   onTap: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (context) => const WishlistPage(),
                  //       ),
                  //     );
                  //   },
                  //   child: Container(
                  //     padding: const EdgeInsets.all(7),
                  //     decoration: const BoxDecoration(
                  //       color: Colors.white,
                  //       shape: BoxShape.circle,
                  //     ),
                  //     child: const Icon(
                  //       Icons.favorite_border,
                  //       color: Colors.black,
                  //       size: 20,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FilterBar extends StatelessWidget {
  final String currentSort;
  final ValueChanged<String> onSortChanged;
  final ValueChanged<Map<String, dynamic>> onFiltersChanged;

  const FilterBar({
    super.key,
    required this.currentSort,
    required this.onSortChanged,
    required this.onFiltersChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FB),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        child: Row(
          children: [
            _buildFilterChip(
              context,
              'filter'.t(fallback: 'Filter'),
              Icons.tune,
              hasIcon: true,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const FilterPage(),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          const begin = Offset(0.0, 1.0);
                          const end = Offset.zero;
                          const curve = Curves.easeOutCubic;
                          var tween = Tween(
                            begin: begin,
                            end: end,
                          ).chain(CurveTween(curve: curve));
                          return SlideTransition(
                            position: animation.drive(tween),
                            child: child,
                          );
                        },
                    transitionDuration: const Duration(milliseconds: 400),
                  ),
                );
                if (result is Map<String, dynamic>) {
                  onFiltersChanged(result);
                }
              },
            ),
            const SizedBox(width: 10),
            _buildFilterChip(
              context,
              'sort'.t(fallback: 'Sort'),
              Icons.sort,
              hasIcon: true,
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => SortBottomSheet(
                    currentSort: currentSort,
                    onSortSelected: onSortChanged,
                  ),
                );
              },
            ),
            const SizedBox(width: 10),
            _buildFilterChip(
              context,
              'budget'.t(fallback: 'Budget'),
              Icons.keyboard_arrow_down,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const FilterPage(initialCategoryIndex: 0),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          const begin = Offset(0.0, 1.0);
                          const end = Offset.zero;
                          const curve = Curves.easeOutCubic;
                          var tween = Tween(
                            begin: begin,
                            end: end,
                          ).chain(CurveTween(curve: curve));
                          return SlideTransition(
                            position: animation.drive(tween),
                            child: child,
                          );
                        },
                    transitionDuration: const Duration(milliseconds: 400),
                  ),
                );
                if (result is Map<String, dynamic>) {
                  onFiltersChanged(result);
                }
              },
            ),
            const SizedBox(width: 10),
            _buildFilterChip(
              context,
              'brand_model'.t(fallback: 'Brand & Model'),
              Icons.keyboard_arrow_down,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const FilterPage(initialCategoryIndex: 1),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          const begin = Offset(0.0, 1.0);
                          const end = Offset.zero;
                          const curve = Curves.easeOutCubic;
                          var tween = Tween(
                            begin: begin,
                            end: end,
                          ).chain(CurveTween(curve: curve));
                          return SlideTransition(
                            position: animation.drive(tween),
                            child: child,
                          );
                        },
                    transitionDuration: const Duration(milliseconds: 400),
                  ),
                );
                if (result is Map<String, dynamic>) {
                  onFiltersChanged(result);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    IconData icon, {
    bool hasIcon = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            if (hasIcon &&
                (label == 'filter'.t(fallback: 'Filter') ||
                    label == 'sort'.t(fallback: 'Sort')))
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF4B2B),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 14),
              ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D2F3A),
              ),
            ),
            if (!hasIcon ||
                (label != 'filter'.t(fallback: 'Filter') &&
                    label != 'sort'.t(fallback: 'Sort')))
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(icon, color: Colors.grey.shade400, size: 18),
              ),
          ],
        ),
      ),
    );
  }
}

class SortBottomSheet extends StatefulWidget {
  final String currentSort;
  final ValueChanged<String> onSortSelected;

  const SortBottomSheet({
    super.key,
    required this.currentSort,
    required this.onSortSelected,
  });

  @override
  State<SortBottomSheet> createState() => _SortBottomSheetState();
}

class _SortBottomSheetState extends State<SortBottomSheet> {
  late String _selectedOption;

  @override
  void initState() {
    super.initState();
    if (widget.currentSort == 'p_l2h') {
      _selectedOption = 'low_to_high'.t(fallback: 'Low to High');
    } else if (widget.currentSort == 'p_h2l') {
      _selectedOption = 'high_to_low'.t(fallback: 'High to Low');
    } else if (widget.currentSort == 'km_l2h') {
      _selectedOption = 'kms_low_to_high'.t(fallback: 'kms_Low to High');
    } else if (widget.currentSort == 'km_h2l') {
      _selectedOption = 'kms_high_to_low'.t(fallback: 'kms_High to Low');
    } else if (widget.currentSort == 'yr_n2o') {
      _selectedOption = 'new_to_old'.t(fallback: 'New to Old');
    } else if (widget.currentSort == 'yr_o2n') {
      _selectedOption = 'old_to_new'.t(fallback: 'Old to New');
    } else if (widget.currentSort == 'n2o') {
      _selectedOption = 'recently_added'.t(fallback: 'Recently Added');
    } else {
      _selectedOption = 'best_match'.t(fallback: 'Best Match');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(0, 20, 0, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'sort_by'.t(fallback: 'Sort By'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D2F3A),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildSortOption(
            'best_match'.t(fallback: 'Best Match'),
            sortKey: 'o2n',
          ),
          _buildDivider(),
          _buildSortOption(
            'recently_added'.t(fallback: 'Recently Added'),
            sortKey: 'n2o',
          ),
          _buildDivider(),
          _buildSectionHeader('price_title'.t(fallback: 'PRICE')),
          _buildSortOption(
            'low_to_high'.t(fallback: 'Low to High'),
            sortKey: 'p_l2h',
          ),
          _buildSortOption(
            'high_to_low'.t(fallback: 'High to Low'),
            sortKey: 'p_h2l',
          ),
          _buildDivider(),
          _buildSectionHeader('kms_driven_title'.t(fallback: 'KMS DRIVEN')),
          _buildSortOption(
            'low_to_high'.t(fallback: 'Low to High'),
            keyPrefix: 'kms_',
            sortKey: 'km_l2h',
          ),
          _buildSortOption(
            'high_to_low'.t(fallback: 'High to Low'),
            keyPrefix: 'kms_',
            sortKey: 'km_h2l',
          ),
          _buildDivider(),
          _buildSectionHeader('cars_age_title'.t(fallback: 'CARS AGE')),
          _buildSortOption(
            'new_to_old'.t(fallback: 'New to Old'),
            sortKey: 'yr_n2o',
          ),
          _buildSortOption(
            'old_to_new'.t(fallback: 'Old to New'),
            sortKey: 'yr_o2n',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade400,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Divider(height: 1, color: Colors.grey.shade200),
    );
  }

  Widget _buildSortOption(
    String label, {
    String? keyPrefix,
    required String sortKey,
  }) {
    String uniqueLabel = keyPrefix != null ? '$keyPrefix$label' : label;
    bool isSelected = _selectedOption == uniqueLabel;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedOption = uniqueLabel;
        });
        widget.onSortSelected(sortKey);
        Future.delayed(const Duration(milliseconds: 200), () {
          Navigator.pop(context);
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected
                    ? const Color(0xFF2D2F3A)
                    : const Color(0xFF2D2F3A).withValues(alpha: 0.7),
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.red : Colors.grey.shade200,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
