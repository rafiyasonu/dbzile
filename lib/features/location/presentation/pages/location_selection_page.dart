import 'package:flutter/material.dart';
import 'package:dbzile/features/goal/presentation/pages/goal_selection_page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:dbzile/features/location/presentation/pages/location_list_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/api_config.dart';

class LocationSelectionPage extends StatefulWidget {
  const LocationSelectionPage({super.key});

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
              response?['message'] ?? 'Failed to load popular cities.';
          _isLoadingPopular = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _popularErrorMessage = 'Error: $e';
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

    final stateName = locationData['state_name'] ?? 'Unknown Location';

    double lat = 0.0;
    double lng = 0.0;
    try {
      List<Location> coords = await locationFromAddress(stateName);
      if (coords.isNotEmpty) {
        lat = coords.first.latitude;
        lng = coords.first.longitude;
      }
    } catch (e) {
      debugPrint("⚠️ Forward geocoding failed for $stateName: $e");
    }

    String memberId = "1";
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberDataStr = prefs.getString("member_data");
      if (memberDataStr != null) {
        final memberData = jsonDecode(memberDataStr);
        if (memberData is Map) {
          final id = memberData['id'] ?? memberData['member_id'];
          if (id != null) {
            memberId = id.toString();
          }
        }
      }
    } catch (e) {
      debugPrint("⚠️ Failed to load member_id: $e");
    }

    try {
      final response = await AuthUser().callApi(
        method: 'POST',
        api: 'save_location',
        extraQuery: {'member_id': memberId},
        data: {
          'locality': stateName,
          'lat': lat.toString(),
          'lng': lng.toString(),
          'city': stateName,
        },
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("selected_locality", stateName);
          await prefs.setString("selected_city", stateName);
          await prefs.setString("selected_lat", lat.toString());
          await prefs.setString("selected_lng", lng.toString());
        } catch (e) {
          debugPrint("⚠️ Cache save failed: $e");
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location saved successfully to $stateName!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
        );
      } else {
        final errorMsg =
            response?['message'] ?? 'Failed to save location to the backend.';
        if (!mounted) return;
        _showErrorSnackBar(errorMsg);
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('An error occurred while saving: $e');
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
      // 1. Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        _showErrorSnackBar(
          'Location services are disabled. Please enable them in settings.',
        );
        return;
      }

      // 2. Check and request permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!mounted) return;
          _showErrorSnackBar('Location permissions are denied.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        _showErrorSnackBar(
          'Location permissions are permanently denied. Please enable them in settings.',
        );
        return;
      }

      // 3. Fetch current location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 4. Reverse geocode to get locality and city details
      String localityName = "Unknown Locality";
      String cityName = "Unknown City";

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
              "Unknown Locality";
          cityName =
              placemark.locality ??
              placemark.subAdministrativeArea ??
              "Unknown City";
          if (localityName.trim().isEmpty) {
            localityName = placemark.name ?? "Unknown Locality";
          }
        }
      } catch (e) {
        debugPrint("⚠️ Reverse geocoding failed: $e");
      }

      // 5. Retrieve member_id from SharedPreferences
      String memberId = "1";
      try {
        final prefs = await SharedPreferences.getInstance();
        final memberDataStr = prefs.getString("member_data");
        if (memberDataStr != null) {
          final memberData = jsonDecode(memberDataStr);
          if (memberData is Map) {
            final id = memberData['id'] ?? memberData['member_id'];
            if (id != null) {
              memberId = id.toString();
            }
          }
        }
      } catch (e) {
        debugPrint("⚠️ Could not load member_id: $e");
      }

      // 6. Call the save_location API
      final response = await AuthUser().callApi(
        method: 'POST',
        api: 'save_location',
        extraQuery: {'member_id': memberId},
        data: {
          'locality': localityName,
          'lat': position.latitude.toString(),
          'lng': position.longitude.toString(),
          'city': cityName,
        },
        requireAuth: false, // In case signup flow does not have jwt token yet
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location saved successfully to $localityName!'),
            backgroundColor: Colors.green,
          ),
        );

        // Save the chosen location locally
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("selected_locality", localityName);
          await prefs.setString("selected_city", cityName);
          await prefs.setString("selected_lat", position.latitude.toString());
          await prefs.setString("selected_lng", position.longitude.toString());
        } catch (e) {
          debugPrint("⚠️ Failed to cache location locally: $e");
        }

        if (!mounted) return;

        // Navigate to the goal selection page
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
        );
      } else {
        final errorMsg =
            response?['message'] ?? 'Failed to save location to the backend.';
        _showErrorSnackBar(errorMsg);
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('An error occurred while fetching location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLocationLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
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
    return Scaffold(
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
                    // Skip Button
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const GoalSelectionPage(),
                          ),
                        );
                      },
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F7F7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              color: Color(0xFF2D2F3A),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                    const Text(
                      'Please select location',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),

                    const SizedBox(height: 15),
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
                              builder: (context) => const LocationListPage(),
                            ),
                          );
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search your city',
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          prefixIcon: Icon(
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
        const Text(
          'MATCHING CITIES',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 15),
        if (filteredCities.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'No cities found',
              style: TextStyle(color: Colors.grey, fontSize: 16),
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    Text(
                      'Find the perfect car right around the corner',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "For best experience, click "),
                          TextSpan(
                            text: "'always allow location'",
                            style: TextStyle(
                              color: Color(0xFF2D2F3A),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text: " on your device. Your data is safe with us",
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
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
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Use your current location',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(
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
        const Text(
          'POPULAR CITIES',
          style: TextStyle(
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: Text(
                'No popular cities are available',
                style: TextStyle(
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
    final stateName = location['state_name'] ?? 'Unknown State';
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
              name,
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
