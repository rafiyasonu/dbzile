import 'package:dbzile/utils/auth_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dbzile/features/goal/presentation/pages/goal_selection_page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/features/location/presentation/pages/location_list_page.dart';
import 'package:dbzile/core/api_config.dart';
import 'package:dbzile/utils/translation_service.dart';

class LocationSelectionPage extends StatefulWidget {
  final bool fromOtp;
  final bool fromSettings;
  const LocationSelectionPage({
    super.key,
    this.fromOtp = false,
    this.fromSettings = false,
  });

  @override
  State<LocationSelectionPage> createState() => _LocationSelectionPageState();
}

class _LocationSelectionPageState extends State<LocationSelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  final String _searchQuery = "";
  bool _isLocationLoading = false;

  List<dynamic> _popularLocations = [];
  bool _isLoadingPopular = true;
  bool _isSaving = false;
  String _popularErrorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchPopularLocations();
  }

  Future<void> _fetchPopularLocations() async {
    setState(() {
      _isLoadingPopular = true;
      _popularErrorMessage = '';
    });

    try {
      final response = await AuthUser().callApi(
        method: 'GET',
        api: 'get_all_location',
        extraQuery: {'is_popular': '1'},
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        final List<dynamic> data = response['data'] ?? [];
        setState(() {
          _popularLocations = data;
          _isLoadingPopular = false;
        });
      } else {
        setState(() {
          _popularErrorMessage =
              response?['message'] ??
              'failed_to_load_popular_cities'.t(
                fallback: 'Failed to load popular cities.',
              );
          _isLoadingPopular = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _popularErrorMessage = '${'error'.t(fallback: 'Error')}: $e';
        _isLoadingPopular = false;
      });
    }
  }

  String _resolveImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.contains('localhost')) {
      try {
        final baseUri = Uri.parse(ApiConfig.baseUrl);
        final rawUri = Uri.parse(url);
        return rawUri
            .replace(
              scheme: baseUri.scheme,
              host: baseUri.host,
              port:
                  (baseUri.port == 80 ||
                      baseUri.port == 443 ||
                      baseUri.port == 0)
                  ? null
                  : baseUri.port,
            )
            .toString();
      } catch (e) {
        debugPrint("⚠️ URL parsing error for $url: $e");
      }
    }
    return url;
  }

  Future<void> _selectLocation(Map<String, dynamic> locationData) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final stateName =
        locationData['state_name'] ??
        'unknown_location'.t(fallback: 'Unknown Location');
    final stateKey = locationData['state_key'] ?? '';

    try {
      // Save only city locally to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("selected_city", stateName);
      await prefs.setString("selected_state_key", stateKey);
      await prefs.remove("selected_locality");
      await prefs.remove("selected_lat");
      await prefs.remove("selected_lng");

      debugPrint("📍 Saved location locally to SharedPreferences:");
      debugPrint("   city: $stateName");
      debugPrint("   stateKey: $stateKey");
      debugPrint("   (locality, latitude, and longitude cleared/not saved)");

      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text(
      //       '${'location_set_to'.t(fallback: 'Location set to')} $stateName!',
      //     ),
      //     backgroundColor: Colors.green,
      //     behavior: SnackBarBehavior.floating,
      //     shape: RoundedRectangleBorder(
      //       borderRadius: BorderRadius.circular(10),
      //     ),
      //   ),
      // );

      if (widget.fromSettings) {
        Navigator.pop(context);
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar(
        '${'failed_to_save_location'.t(fallback: 'Failed to save location:')} $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  final List<String> _allCities = [
    'Delhi NCR',
    'Bangalore',
    'Mumbai',
    'Hyderabad',
    'Ahmedabad',
    'Chennai',
    'Pune',
    'New Delhi',
    'Gurgaon',
    'Kolkata',
    'Ranchi',
    'Bhubaneswar',
    'Jaipur',
    'Lucknow',
    'Chandigarh',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocationAndSave() async {
    if (_isLocationLoading) return;

    setState(() {
      _isLocationLoading = true;
    });

    try {
      // 1. Check and request permissions first
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!mounted) return;
          _showErrorSnackBar(
            'location_permissions_denied'.t(
              fallback: 'Location permissions are denied.',
            ),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        _showErrorSnackBar(
          'location_permissions_permanently_denied'.t(
            fallback:
                'Location permissions are permanently denied. Please enable them in settings.',
          ),
        );
        return;
      }

      // 2. Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Open location settings
        await Geolocator.openLocationSettings();

        // Wait and poll every second to check if the user has enabled it
        int attempts = 0;
        while (!serviceEnabled && attempts < 6) {
          await Future.delayed(const Duration(seconds: 1));
          if (!mounted) return;
          serviceEnabled = await Geolocator.isLocationServiceEnabled();
          attempts++;
        }

        if (!serviceEnabled) {
          if (!mounted) return;
          _showErrorSnackBar(
            'location_services_must_be_enabled'.t(
              fallback: 'Location services must be enabled to proceed.',
            ),
          );
          return;
        }
      }

      // 3. Fetch current location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 4. Reverse geocode to get locality and city details
      String localityName = 'unknown_locality'.t(fallback: 'Unknown Locality');
      String cityName = 'unknown_city'.t(fallback: 'Unknown City');

      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          localityName =
              placemark.subLocality ??
              placemark.locality ??
              placemark.name ??
              'unknown_locality'.t(fallback: 'Unknown Locality');
          cityName =
              placemark.locality ??
              placemark.subAdministrativeArea ??
              'unknown_city'.t(fallback: 'Unknown City');
          if (localityName.trim().isEmpty) {
            localityName =
                placemark.name ??
                'unknown_locality'.t(fallback: 'Unknown Locality');
          }
        }
      } catch (e) {
        debugPrint("⚠️ Reverse geocoding failed: $e");
      }

      // 5. Save location locally to SharedPreferences only
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("selected_locality", localityName);
      await prefs.setString("selected_city", cityName);
      await prefs.setString("selected_lat", position.latitude.toString());
      await prefs.setString("selected_lng", position.longitude.toString());

      debugPrint("📍 Saved current location locally to SharedPreferences:");
      debugPrint("   locality: $localityName");
      debugPrint("   city: $cityName");
      debugPrint("   latitude: ${position.latitude}");
      debugPrint("   longitude: ${position.longitude}");

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${'location_set_to'.t(fallback: 'Location set to')} $localityName!',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      if (!mounted) return;

      if (widget.fromSettings) {
        Navigator.pop(context);
      } else {
        // Navigate to the goal selection page
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar(
        'location_services_must_be_enabled'.t(
          fallback: 'Location services must be enabled to proceed',
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLocationLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.fromOtp,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (widget.fromOtp) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        'please_select_location'.t(
                          fallback: 'Please select location',
                        ),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D2F3A),
                        ),
                      ),

                      const SizedBox(height: 20),
                      // Search Bar
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9F9F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          readOnly: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LocationListPage(
                                  fromSettings: widget.fromSettings,
                                ),
                              ),
                            ).then((value) {
                              if (value == true && widget.fromSettings) {
                                if (mounted) {
                                  Navigator.pop(context);
                                }
                              }
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'search_your_city'.t(
                              fallback: 'Search your city',
                            ),
                            hintStyle: const TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.grey,
                              size: 26,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (_searchQuery.length >= 2)
                        _buildSearchResults()
                      else
                        _buildMainContent(),
                    ],
                  ),
                ),
              ),
              if (_isSaving)
                Container(
                  color: Colors.black.withAlpha(76),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFFF4B2B),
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

  Widget _buildSearchResults() {
    final filteredCities = _allCities
        .where(
          (city) => city.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'matching_cities'.t(fallback: 'MATCHING CITIES'),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 15),
        if (filteredCities.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'no_cities_found'.t(fallback: 'No cities found'),
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredCities.length,
            itemBuilder: (context, index) {
              return _buildOtherCity(context, filteredCities[index]);
            },
          ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildMainContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Promotional Location Card
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE1EFFF)),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      'assets/images/location.png',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Image.asset(
                      'assets/images/location_car.png',
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    Text(
                      'find_perfect_car_desc'.t(
                        fallback:
                            'Find the perfect car right around the corner',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'for_best_experience_click'.t(
                              fallback: 'For best experience, click ',
                            ),
                          ),
                          TextSpan(
                            text: 'always_allow_location'.t(
                              fallback: "'always allow location'",
                            ),
                            style: const TextStyle(
                              color: Color(0xFF2D2F3A),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text: 'on_your_device_safe_data'.t(
                              fallback:
                                  ' on your device. Your data is safe with us',
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: _getCurrentLocationAndSave,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF4B2B), Color(0xFFFF8008)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(15),
                      bottomRight: Radius.circular(15),
                    ),
                  ),
                  child: _isLocationLoading
                      ? const Center(
                          child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'use_current_location'.t(
                                fallback: 'Use your current location',
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),
        Text(
          'popular_cities'.t(fallback: 'POPULAR CITIES'),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 15),

        // Popular Cities Grid
        if (_isLoadingPopular)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
              ),
            ),
          )
        else if (_popularErrorMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: Text(
                _popularErrorMessage,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          )
        else if (_popularLocations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: Text(
                'no_popular_cities_available'.t(
                  fallback: 'No popular cities are available',
                ),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: _popularLocations.length,
            itemBuilder: (context, index) {
              return _buildCityItem(context, _popularLocations[index]);
            },
          ),

        const SizedBox(height: 0),
      ],
    );
  }

  Widget _buildCityItem(BuildContext context, Map<String, dynamic> location) {
    final stateName =
        location['state_name'] ?? 'unknown_state'.t(fallback: 'Unknown State');
    final thumbUrl = _resolveImageUrl(location['state_thumb_url']);

    return GestureDetector(
      onTap: () => _selectLocation(location),
      child: Column(
        children: [
          Container(
            height: 70,
            width: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: thumbUrl.isNotEmpty
                  ? Image.network(
                      thumbUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.location_city_rounded,
                          color: Colors.grey,
                          size: 30,
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFFF4B2B),
                              ),
                            ),
                          ),
                        );
                      },
                    )
                  : const Icon(
                      Icons.location_city_rounded,
                      color: Colors.grey,
                      size: 30,
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            stateName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D2F3A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtherCity(BuildContext context, String name) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: Colors.black54,
              size: 24,
            ),
            const SizedBox(width: 15),
            Text(
              name.toLowerCase().replaceAll(' ', '_').t(fallback: name),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D2F3A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
