import 'package:dbzile/core/api_config.dart';
import 'package:dbzile/features/car/presentation/pages/car_details_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:flutter/material.dart';
import 'package:dbzile/utils/translation_service.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final AuthUser _authUser = AuthUser();
  List<dynamic> _wishlistItems = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchWishlist();
  }

  Future<void> _fetchWishlist() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get member data to retrieve member_id
      final memberData = await _authUser.getMemberData();
      final memberId =
          memberData?['member_id'] ?? '1'; // Fallback to 1 if not found

      // Make API call using your AuthUser class
      final response = await _authUser.callApi(
        method: "GET",
        api: "my_favorites",
        extraQuery: {"member_id": memberId.toString()},
        requireAuth: true,
      );

      if (response['status'] == 1 && response['data'] != null) {
        setState(() {
          _wishlistItems = response['data']['all_projects'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response['message'] ??
              'failed_to_load_wishlist'.t(fallback: 'Failed to load wishlist');
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            '${'error_loading_wishlist'.t(fallback: 'Error loading wishlist:')} $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFromWishlist(String projectId) async {
    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id'] ?? '1';

      // You'll need to implement the remove API endpoint
      // This is a placeholder - adjust according to your actual API
      final response = await _authUser.callApi(
        method: "POST",
        api: "car-classified-static/app/remove_favorite",
        data: {"member_id": memberId.toString(), "project_id": projectId},
        requireAuth: true,
      );

      if (response['status'] == 1) {
        // Remove from local list
        setState(() {
          _wishlistItems.removeWhere((item) => item['project_id'] == projectId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'removed_from_wishlist'.t(fallback: 'Removed from wishlist'),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message'] ??
                  'failed_to_remove'.t(fallback: 'Failed to remove'),
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${'error_removing_item'.t(fallback: 'Error removing item:')} $e',
          ),
        ),
      );
    }
  }

  String _resolveImageUrl(String? url) {
    if (url == null) return '';
    if (url.contains('localhost')) {
      final String siteBase = ApiConfig.baseUrl.replaceAll('/app/', '/');
      if (url.startsWith('https://localhost/car-classified-static/')) {
        return url.replaceAll(
          'https://localhost/car-classified-static/',
          siteBase,
        );
      } else if (url.startsWith('http://localhost/car-classified-static/')) {
        return url.replaceAll(
          'http://localhost/car-classified-static/',
          siteBase,
        );
      } else {
        final uri = Uri.parse(ApiConfig.baseUrl);
        return url.replaceAll('localhost', uri.host);
      }
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.orange),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchWishlist,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D2F3A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('retry'.t(fallback: 'Retry')),
            ),
          ],
        ),
      );
    }

    if (_wishlistItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'wishlist_empty'.t(fallback: 'Your wishlist is empty'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'wishlist_empty_desc'.t(
                fallback: 'Add items to your wishlist to see them here',
              ),
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          const SizedBox(height: 20),
          ..._wishlistItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: _buildWishlistItem(item),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 240, 240, 240),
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
          Text(
            'wishlist'.t(fallback: 'Wishlist'),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const Spacer(),
          if (_wishlistItems.isNotEmpty)
            Text(
              '${_wishlistItems.length} ${'items'.t(fallback: 'items')}',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWishlistItem(dynamic item) {
    // Extract image URL
    final String? projectImage = item['project_image']?.toString();
    final String? imageUrl = (projectImage != null && projectImage.isNotEmpty)
        ? _resolveImageUrl(projectImage)
        : (item['project_file'] != null
              ? "${ApiConfig.baseUrl.replaceAll('/app/', '/')}userupload/projects-files/${item['project_file']}"
              : null);

    // Extract car details from title and other fields
    final String title =
        item['project_title'] ?? 'unknown_car'.t(fallback: 'Unknown Car');
    final String category =
        item['category_name'] ?? 'used_car'.t(fallback: 'Used Car');
    final String location =
        item['state_name'] ??
        'unknown_location'.t(fallback: 'Unknown Location');
    final String postedAgo =
        item['posted_ago'] ?? 'recently'.t(fallback: 'Recently');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CarDetailsPage(adId: item['project_id'].toString()),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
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
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 140,
                              width: double.infinity,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.image_not_supported,
                                size: 40,
                                color: Colors.grey,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 140,
                              width: double.infinity,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                        )
                      : Container(
                          height: 140,
                          width: double.infinity,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.directions_car,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () =>
                        _removeFromWishlist(item['project_id'].toString()),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: Color(0xFFFF5252),
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$category • $location • $postedAgo',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
