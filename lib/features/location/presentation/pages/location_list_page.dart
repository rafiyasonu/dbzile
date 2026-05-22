import 'package:flutter/material.dart';
import 'package:dbzile/features/goal/presentation/pages/goal_selection_page.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/api_config.dart';

class LocationListPage extends StatefulWidget {
  const LocationListPage({super.key});

  @override
  State<LocationListPage> createState() => _LocationListPageState();
}

class _LocationListPageState extends State<LocationListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _allLocations = [];
  List<dynamic> _filteredLocations = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchLocations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchLocations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await AuthUser().callApi(
        method: 'GET',
        api: 'get_all_location',
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == "1") {
        final List<dynamic> data = response['data'] ?? [];
        setState(() {
          _allLocations = data;
          _filteredLocations = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response?['message'] ?? 'Failed to load locations from server.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'An error occurred while fetching locations: $e';
        _isLoading = false;
      });
    }
  }

  void _filterLocations(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredLocations = _allLocations;
      } else {
        _filteredLocations = _allLocations.where((location) {
          final stateName = (location['state_name'] ?? '')
              .toString()
              .toLowerCase();
          return stateName.contains(query.toLowerCase());
        }).toList();
      }
    });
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
            Column(
              children: [
                // Header (Like PostAdPage)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          // Back Button
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF0F0F0),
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
                          const Text(
                            'Select Location',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D2F3A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),
                ),

                // Sticky Premium Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F9F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey.shade200,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      onChanged: _filterLocations,
                      style: const TextStyle(
                        color: Color(0xFF2D2F3A),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search city or state...',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Colors.grey,
                          size: 24,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  _filterLocations('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Content Area
                Expanded(child: _buildContent()),
              ],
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

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
            ),
            SizedBox(height: 16),
            Text(
              'Fetching cities...',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 60,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF2D2F3A),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchLocations,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D2F3A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredLocations.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_rounded, color: Colors.grey, size: 60),
            SizedBox(height: 16),
            Text(
              'No matching locations found',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredLocations.length,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemBuilder: (context, index) {
        final location = _filteredLocations[index];
        final stateName = location['state_name'] ?? 'Unknown State';
        final countryCode = location['country_code'] ?? '';
        final thumbUrl = _resolveImageUrl(location['state_thumb_url']);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade100, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _selectLocation(location),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 10.0,
                  ),
                  child: Row(
                    children: [
                      // State Thumbnail Image or Fallback Icon
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 30,
                          height: 30,
                          color: Colors.deepOrangeAccent,
                          child: thumbUrl.isNotEmpty
                              ? Image.network(
                                  thumbUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.location_city_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    );
                                  },
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                        if (loadingProgress == null)
                                          return child;
                                        return const Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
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
                                  size: 26,
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Location Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stateName,
                              style: const TextStyle(
                                color: Color(0xFF2D2F3A),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Selection indicator icon
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.deepOrangeAccent,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
