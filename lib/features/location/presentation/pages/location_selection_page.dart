import 'package:flutter/material.dart';
import 'package:dbzile/features/goal/presentation/pages/goal_selection_page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:dbzile/utils/auth_user.dart';

class LocationSelectionPage extends StatefulWidget {
  const LocationSelectionPage({super.key});

  @override
  State<LocationSelectionPage> createState() => _LocationSelectionPageState();
}

class _LocationSelectionPageState extends State<LocationSelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool _isLocationLoading = false;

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
        _showErrorSnackBar('Location services are disabled. Please enable them in settings.');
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
        _showErrorSnackBar('Location permissions are permanently denied. Please enable them in settings.');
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
          localityName = placemark.subLocality ?? placemark.locality ?? placemark.name ?? "Unknown Locality";
          cityName = placemark.locality ?? placemark.subAdministrativeArea ?? "Unknown City";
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
        extraQuery: {
          'member_id': memberId,
        },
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
        final errorMsg = response?['message'] ?? 'Failed to save location to the backend.';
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
        child: SingleChildScrollView(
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
                      MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
                    );
                  },
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search your city',
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      prefixIcon: Icon(Icons.search, color: Colors.grey, size: 26,),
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
      ),
    );
  }

  Widget _buildSearchResults() {
    final filteredCities = _allCities
        .where((city) => city.toLowerCase().contains(_searchQuery.toLowerCase()))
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
                          TextSpan(text: " on your device. Your data is safe with us"),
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
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
                            Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),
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
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 0,
          crossAxisSpacing: 10,
          childAspectRatio: 0.85,
          children: [
            _buildCityItem(context, 'Delhi NCR', 'assets/images/delhi_ncr.png'),
            _buildCityItem(context, 'Bangalore', 'assets/images/banglore.png'),
            _buildCityItem(context, 'Mumbai', 'assets/images/mumbai.png'),
            _buildCityItem(context, 'Hyderabad', 'assets/images/hyderabad.png'),
            _buildCityItem(context, 'Ahmedabad', 'assets/images/ahmedabad.png'),
            _buildCityItem(context, 'Chennai', 'assets/images/chennei.png'),
            _buildCityItem(context, 'Pune', 'assets/images/pune.png'),
            _buildCityItem(context, 'New Delhi', 'assets/images/new_delhi.png'),
            _buildCityItem(context, 'Gurgaon', 'assets/images/gurgaon.png'),
          ],
        ),

        const SizedBox(height: 10),
        const Text(
          'OTHER CITIES',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 15),

        // Other Cities List
        _buildOtherCity(context, 'Kolkata'),
        _buildOtherCity(context, 'Ranchi'),
        _buildOtherCity(context, 'Hyderabad'),
        _buildOtherCity(context, 'Bhubaneswar'),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildCityItem(BuildContext context, String name, String image) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GoalSelectionPage()),
        );
      },
      child: Column(
        children: [
          Container(
            height: 70,
            width: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: AssetImage(image),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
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
            const Icon(Icons.location_on_outlined, color: Colors.black54, size: 24),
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
