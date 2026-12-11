import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'car_list_page.dart';
import 'car_details_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final AuthUser _authUser = AuthUser();
  Timer? _debounce;
  List<dynamic> _suggestions = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (query.trim().isNotEmpty) {
        _fetchSuggestions(query.trim());
      } else {
        setState(() {
          _suggestions = [];
        });
      }
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _authUser.callApi(
        method: 'GET',
        api: 'search_suggestions/',
        data: {'term': query},
        requireAuth: false,
      );

      if (response != null &&
          response['status'] == 1 &&
          response['data'] != null &&
          response['data']['suggestions'] != null) {
        if (mounted) {
          setState(() {
            _suggestions = response['data']['suggestions'];
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching suggestions: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleSuggestionTap(Map<String, dynamic> suggestion) {
    final String type = suggestion['type']?.toString() ?? '';
    final filter = suggestion['filter'] != null
        ? Map<String, dynamic>.from(suggestion['filter'])
        : null;

    if (type == 'ads' && filter != null && filter['id'] != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CarDetailsPage(adId: filter['id'].toString()),
        ),
      );
    } else if (filter != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CarListPage(initialFilters: filter),
        ),
      );
    }
  }

  IconData _getSuggestionIcon(String type) {
    switch (type) {
      case 'ads':
        return Icons.directions_car_outlined;
      case 'brand':
        return Icons.branding_watermark_outlined;
      case 'model':
        return Icons.model_training_outlined;
      case 'category':
        return Icons.category_outlined;
      default:
        return Icons.search_rounded;
    }
  }

  String _getSuggestionSubtitle(String type) {
    switch (type) {
      case 'ads':
        return 'ad_listing'.t(fallback: 'Ad listing');
      case 'brand':
        return 'brand'.t(fallback: 'Brand');
      case 'model':
        return 'model'.t(fallback: 'Model');
      case 'category':
        return 'category'.t(fallback: 'Category');
      default:
        return 'search_term'.t(fallback: 'Search term');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _searchController.text.trim().isEmpty
                ? _buildDefaultContent()
                : _buildSuggestionsContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('trending_now'.t(fallback: 'Trending Now')),
          const SizedBox(height: 10),
          _buildTrendingChips(),
          const SizedBox(height: 30),
          _buildSectionHeader('popular_brands'.t(fallback: 'Popular Brands')),
          const SizedBox(height: 10),
          _buildPopularBrands(),
          const SizedBox(height: 30),
          _buildSectionHeader('price_range'.t(fallback: 'Price Range')),
          const SizedBox(height: 10),
          _buildPriceChips(),
        ],
      ),
    );
  }

  Widget _buildSuggestionsContent() {
    if (_isLoading && _suggestions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFF4B2B),
        ),
      );
    }

    if (_suggestions.isEmpty) {
      return Center(
        child: Text(
          'no_suggestions_found'.t(fallback: 'No suggestions found'),
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      itemCount: _suggestions.length,
      itemBuilder: (context, index) {
        final item = Map<String, dynamic>.from(_suggestions[index]);
        final name = item['name']?.toString() ?? '';
        final type = item['type']?.toString() ?? '';

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF2F2F2)),
          ),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getSuggestionIcon(type),
                color: const Color(0xFFFF4B2B),
                size: 20,
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D2F3A),
              ),
            ),
            subtitle: Text(
              _getSuggestionSubtitle(type),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey,
            ),
            onTap: () => _handleSuggestionTap(item),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(15, topPadding + 10, 15, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: EdgeInsets.zero,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'search_cars_hint'.t(fallback: 'Search cars..'),
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 24),
                prefixIconConstraints: const BoxConstraints(minWidth: 40),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _suggestions = [];
                          });
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D2F3A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: Color(0xFF2D2F3A),
        ),
      ),
    );
  }

  Widget _buildTrendingChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _searchController.text = 'Range Rover';
              _fetchSuggestions('Range Rover');
            },
            child: _buildChip('Range Rover', hasIcon: true),
          ),
          GestureDetector(
            onTap: () {
              _searchController.text = 'Ford Ranger';
              _fetchSuggestions('Ford Ranger');
            },
            child: _buildChip('Ford Ranger', hasIcon: true),
          ),
          GestureDetector(
            onTap: () {
              _searchController.text = 'Volkswagen';
              _fetchSuggestions('Volkswagen');
            },
            child: _buildChip('Volkswagen', hasIcon: true),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularBrands() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _searchController.text = 'Maruti';
              _fetchSuggestions('Maruti');
            },
            child: _buildBrandCard('assets/images/Maruti Suzuki.png'),
          ),
          GestureDetector(
            onTap: () {
              _searchController.text = 'Hyundai';
              _fetchSuggestions('Hyundai');
            },
            child: _buildBrandCard('assets/images/hyundai.png'),
          ),
          GestureDetector(
            onTap: () {
              _searchController.text = 'Tata';
              _fetchSuggestions('Tata');
            },
            child: _buildBrandCard('assets/images/tata.png'),
          ),
          GestureDetector(
            onTap: () {
              _searchController.text = 'Honda';
              _fetchSuggestions('Honda');
            },
            child: _buildBrandCard('assets/images/honda.png'),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CarListPage(
                    initialFilters: {'max': '200000', 'category_id': '17'},
                  ),
                ),
              );
            },
            child: _buildChip('cars_under_2_lakhs'.t(fallback: 'Cars under 2 lakhs')),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CarListPage(
                    initialFilters: {'max': '300000', 'category_id': '17'},
                  ),
                ),
              );
            },
            child: _buildChip('cars_under_3_lakhs'.t(fallback: 'Cars under 3 lakhs')),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CarListPage(
                    initialFilters: {'max': '500000', 'category_id': '17'},
                  ),
                ),
              );
            },
            child: _buildChip('cars_under_5_lakhs'.t(fallback: 'Cars under 5 lakhs')),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, {bool hasIcon = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFF2F2F2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (hasIcon) ...[
            const SizedBox(width: 8),
            const Icon(Icons.trending_up, color: Colors.grey, size: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildBrandCard(String image) {
    return Container(
      width: 100,
      height: 70,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Image.asset(image, fit: BoxFit.contain),
    );
  }
}
