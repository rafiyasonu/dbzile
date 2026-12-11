import 'dart:convert';
import 'package:dbzile/core/api_config.dart';

import 'package:dbzile/features/home/presentation/pages/home_page.dart';
import 'package:dbzile/features/postad/presentation/pages/post_ad_page.dart';
import 'package:dbzile/features/profile/presentation/pages/plans_page.dart';
import 'package:dbzile/features/profile/presentation/pages/profile_page.dart';
import 'package:dbzile/features/profile/presentation/pages/featured_packages_page.dart';
import 'package:dbzile/features/postad/presentation/pages/sell_car_details_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/features/car/presentation/pages/car_details_page.dart';
import 'package:flutter/material.dart';
import 'package:dbzile/utils/translation_service.dart';

class MyAdsPage extends StatefulWidget {
  final bool fromAdSuccess;
  const MyAdsPage({super.key, this.fromAdSuccess = false});

  @override
  State<MyAdsPage> createState() => _MyAdsPageState();
}

class _MyAdsPageState extends State<MyAdsPage> {
  final AuthUser _authUser = AuthUser();

  List<dynamic> allAds = [];
  List<dynamic> filteredAds = [];
  String selectedTab = 'All';
  bool isLoading = true;
  String? errorMessage;

  int totalAds = 0;
  int currentPage = 1;
  int totalPage = 1;
  bool isLoadingMore = false;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadAds();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !isLoadingMore &&
        currentPage < totalPage) {
      _loadMoreAds();
    }
  }

  Future<void> _loadAds({bool reset = true}) async {
    if (reset) {
      setState(() {
        isLoading = true;
        errorMessage = null;
        allAds = [];
        currentPage = 1;
      });
    }

    try {
      // Check if user is logged in
      if (!_authUser.isLoggedIn) {
        setState(() {
          errorMessage = 'please_login_view_ads'.t(
            fallback: 'Please login to view your ads',
          );
          isLoading = false;
        });
        return;
      }

      // Get member data
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      // Call API using AuthUser's callApi method
      final response = await _authUser.callApi(
        method: 'GET',
        api: 'my_ads',
        extraQuery: {'member_id': memberId, 'page': currentPage.toString()},
        requireAuth: true,
      );

      if (response['status'] == 1) {
        final data = response['data'];
        final List<dynamic> newAds = data['all_projects'] ?? [];

        setState(() {
          if (reset) {
            allAds = newAds;
          } else {
            allAds.addAll(newAds);
          }
          totalAds = data['total_ads'] ?? 0;
          totalPage = data['total_page'] ?? 1;
          _applyFilter();
          isLoading = false;
          isLoadingMore = false;
        });
      } else {
        setState(() {
          errorMessage =
              response['message'] ??
              'failed_to_load_ads'.t(fallback: 'Failed to load ads');
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = '${'error'.t(fallback: 'Error')}: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _loadMoreAds() async {
    if (currentPage >= totalPage) return;

    setState(() {
      isLoadingMore = true;
      currentPage++;
    });

    await _loadAds(reset: false);
  }

  Future<void> _deleteAd(BuildContext context, dynamic ad) async {
    final projectId = ad['project_id']?.toString() ?? '';
    if (projectId.isEmpty) return;

    // Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'delete_ad'.t(fallback: 'Delete Ad'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'delete_ad_confirm_desc'.t(
            fallback:
                'Are you sure you want to delete this ad? This action cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'cancel'.t(fallback: 'Cancel'),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'delete'.t(fallback: 'Delete'),
              style: const TextStyle(
                color: Color(0xFFFF5252),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final response = await _authUser.callApi(
        method: 'GET',
        api: 'remove_ads',
        extraQuery: {
          'member_id': memberId,
          'originatesoft_lang': 'en',
          'project_id': projectId,
        },
        requireAuth: true,
      );

      if (!context.mounted) return;

      if (response != null && response['status'] == 1) {
        // Remove from local list immediately
        setState(() {
          allAds.removeWhere((a) => a['project_id']?.toString() == projectId);
          totalAds = (totalAds - 1).clamp(0, totalAds);
          _applyFilter();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ad_deleted_successfully'.t(fallback: 'Ad deleted successfully'),
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final msg =
            response?['message']?.toString() ??
            'failed_to_delete_ad'.t(fallback: 'Failed to delete ad');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${'error'.t(fallback: 'Error')}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _applyFilter() {
    if (selectedTab == 'All') {
      filteredAds = List.from(allAds);
    } else {
      filteredAds = allAds.where((ad) {
        final status = _getAdStatusText(ad['project_status']);
        return status == selectedTab;
      }).toList();
    }
    setState(() {});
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

  void _onTabSelected(String tab) {
    setState(() {
      selectedTab = tab;
      _applyFilter();
    });
  }

  String _getAdStatusText(String? statusCode) {
    switch (statusCode) {
      case '1':
        return 'Active';
      case '2':
        return 'Sold';
      case '3':
        return 'Expired';
      default:
        return 'Pending';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFF4CAF50);
      case 'Pending':
        return const Color(0xFFBC9C31);
      case 'Expired':
        return const Color(0xFFFF5252);
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day} ${_getMonthAbbr(date.month)} ${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  String _getMonthAbbr(int month) {
    const months = [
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
    return months[month - 1];
  }

  int _getTabCount(String status) {
    if (status == 'All') return allAds.length;
    return allAds
        .where((ad) => _getAdStatusText(ad['project_status']) == status)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.fromAdSuccess,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFBFBFB),
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildFilterTabs(),
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.orange),
                      )
                    : errorMessage != null
                    ? _buildErrorWidget()
                    : RefreshIndicator(
                        onRefresh: () => _loadAds(),
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              _buildBoostBanner(context),
                              if (filteredAds.isEmpty && !isLoading)
                                _buildEmptyState(),
                              ...filteredAds.map(
                                (ad) => _buildAdCard(context, ad),
                              ),
                              if (isLoadingMore)
                                const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.orange,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
              ),
              _buildPostAdButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.all(50),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'no_ads_found'.t(fallback: 'No Ads Found'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            selectedTab == 'All'
                ? 'no_ads_posted_yet'.t(
                    fallback: "You haven't posted any ads yet",
                  )
                : "${'no'.t(fallback: 'No')} ${selectedTab.toLowerCase().t(fallback: selectedTab)} ${'ads_found_lower'.t(fallback: 'ads found')}",
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            errorMessage ??
                'something_went_wrong'.t(fallback: 'Something went wrong'),
            style: const TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _loadAds(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5252),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text('retry'.t(fallback: 'Retry')),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (widget.fromAdSuccess) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                  (route) => false,
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              }
            },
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
            'my_ads'.t(fallback: 'My Ads'),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFF5252).withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              '${'total'.t(fallback: 'Total')}: $totalAds',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFF5252),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = [
      'All',
      'Active (${_getTabCount('Active')})',
      'Pending (${_getTabCount('Pending')})',
      'Expired (${_getTabCount('Expired')})',
    ];

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final tabKey = index == 0 ? 'All' : tabs[index].split(' ')[0];
          final isSelected = selectedTab == tabKey;
          return GestureDetector(
            onTap: () => _onTabSelected(tabKey),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFF5252) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.grey.shade200,
                ),
              ),
              child: Center(
                child: Text(
                  index == 0
                      ? 'all'.t(fallback: 'All')
                      : '${tabKey.toLowerCase().t(fallback: tabKey)} (${_getTabCount(tabKey)})',
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF2D2F3A),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBoostBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFACF),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'boost_banner_title'.t(
                    fallback: 'Boost your ad, get more buyers!',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'boost_banner_desc'.t(
                    fallback: 'Boosted ads get up to 5x more views.',
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PlansPage()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF5252), Color(0xFFFF6B00)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'boost_ads'.t(fallback: 'Boost ads'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdCard(BuildContext context, dynamic ad) {
    final status = _getAdStatusText(ad['project_status']);
    final statusColor = _getStatusColor(status);
    final isExpired = status == 'Expired';
    final postedDate = ad['project_posted_date'];
    final expiredDate = ad['project_expired_date'];

    String headerText = '';
    if (isExpired) {
      headerText = 'ad_expired_header'.t(fallback: 'Your ad has been expired');
    } else if (status == 'Pending') {
      headerText = 'ad_pending_header'.t(fallback: 'Your ad is pending review');
    } else {
      headerText =
          '${'from'.t(fallback: 'FROM')}: ${_formatDate(postedDate)} ${'to'.t(fallback: 'TO')} ${_formatDate(expiredDate)}';
    }

    // Parse listing fields for car details
    String carDetails = '';
    try {
      final listingFields = jsonDecode(ad['listing_fields'] ?? '[]');
      final km = listingFields.firstWhere(
        (f) => f['component_key'] == 'kilometers-driven',
        orElse: () => null,
      );
      final fuel = listingFields.firstWhere(
        (f) => f['component_key'] == 'fuel-type',
        orElse: () => null,
      );
      final trans = listingFields.firstWhere(
        (f) => f['component_key'] == 'transmission-type',
        orElse: () => null,
      );

      List<String> details = [];
      if (km != null &&
          km['component_value'] != null &&
          km['component_value'].toString().isNotEmpty) {
        details.add('${km['component_value']} ${'kms'.t(fallback: 'Kms')}');
      }
      if (trans != null &&
          trans['component_value'] != null &&
          trans['component_value'].toString().isNotEmpty) {
        details.add(trans['component_value'].toString());
      }
      if (fuel != null &&
          fuel['component_value'] != null &&
          fuel['component_value'].toString().isNotEmpty) {
        details.add(fuel['component_value'].toString());
      }

      carDetails = details.join(' • ');
    } catch (e) {
      carDetails = '';
    }

    // Get image URL
    String imageUrl = _resolveImageUrl(ad['project_image']);
    bool hasValidImage =
        imageUrl.isNotEmpty &&
        !imageUrl.contains('/default/noimage.jpg') &&
        !imageUrl.contains('noimage');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CarDetailsPage(adId: ad['project_id'].toString()),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(15, 0, 15, 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      headerText,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      if (ad['is_featured'] == 1 ||
                          ad['is_featured'] == '1') ...[
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD700),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFF2D2F3A),
                                size: 12,
                              ),
                              // const SizedBox(width: 2),
                              // Text(
                              //   'featured'.t(fallback: 'Featured'),
                              //   style: const TextStyle(
                              //     color: Color(0xFF2D2F3A),
                              //     fontSize: 10,
                              //     fontWeight: FontWeight.w900,
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status.toLowerCase().t(fallback: status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: hasValidImage
                            ? Image.network(
                                imageUrl,
                                width: 100,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 100,
                                    height: 80,
                                    color: Colors.grey.shade200,
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.grey,
                                      size: 40,
                                    ),
                                  );
                                },
                              )
                            : Container(
                                width: 100,
                                height: 80,
                                color: Colors.grey.shade200,
                                child: const Icon(
                                  Icons.directions_car,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ad['project_title'] ?? 'No Title',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            if (carDetails.isNotEmpty)
                              Text(
                                carDetails,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.visibility_outlined,
                                  size: 15,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  ad['no_of_views']?.toString() ?? '0',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Icon(
                                  Icons.message_outlined,
                                  size: 15,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${ad['no_of_contact'] ?? 0} ${'inquiries'.t(fallback: 'inquiries')}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      // Edit button (circular icon with soft background)
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SellCarDetailsPage(
                                adId: ad['project_id'].toString(),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFF3F4F6), // Soft premium grey
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Color(0xFF4B5563), // Slate grey icon
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Delete button (circular icon with soft red background)
                      GestureDetector(
                        onTap: () => _deleteAd(context, ad),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFFEE2E2), // Soft premium red
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFEF4444), // Vibrant red icon
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final bool isFeatured =
                                ad['is_featured'] == 1 ||
                                ad['is_featured'] == '1';
                            return GestureDetector(
                              onTap: isFeatured
                                  ? null
                                  : () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              FeaturedPackagesPage(
                                                projectId: ad['project_id']
                                                    .toString(),
                                                projectImage:
                                                    ad['project_image'],
                                              ),
                                        ),
                                      );
                                    },
                              child: Container(
                                height: 42,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  color: isFeatured
                                      ? Colors.grey.shade300
                                      : null,
                                  gradient: isFeatured
                                      ? null
                                      : const LinearGradient(
                                          colors: [
                                            Color(0xFFFF5252),
                                            Color(0xFFFF7A00),
                                          ],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                  boxShadow: isFeatured
                                      ? null
                                      : [
                                          BoxShadow(
                                            color: const Color(
                                              0xFFFF5252,
                                            ).withOpacity(0.2),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        color: isFeatured
                                            ? Colors.grey.shade600
                                            : Colors.white,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'make_featured'.t(
                                          fallback: 'Make Featured',
                                        ),
                                        style: TextStyle(
                                          color: isFeatured
                                              ? Colors.grey.shade600
                                              : Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // ── Mark as Sold (commented out) ─────────────────────────
                  // if (isExpired)
                  //   Expanded(
                  //     child: GestureDetector(
                  //       onTap: () {
                  //         print('Relist ad: ${ad['project_id']}');
                  //       },
                  //       child: Container(
                  //         height: 42,
                  //         decoration: BoxDecoration(
                  //           borderRadius: BorderRadius.circular(25),
                  //           border: Border.all(
                  //             color: const Color(0xFFFF5252),
                  //           ),
                  //         ),
                  //         child: const Center(
                  //           child: Text(
                  //             'Relist Now',
                  //             style: TextStyle(
                  //               color: Color(0xFFFF5252),
                  //               fontSize: 12,
                  //               fontWeight: FontWeight.w900,
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   )
                  // else if (status == 'Active')
                  //   Expanded(
                  //     child: GestureDetector(
                  //       onTap: () {
                  //         print('Mark as sold: ${ad['project_id']}');
                  //       },
                  //       child: Container(
                  //         height: 42,
                  //         decoration: BoxDecoration(
                  //           borderRadius: BorderRadius.circular(25),
                  //           border: Border.all(
                  //             color: const Color(0xFFFF5252),
                  //           ),
                  //         ),
                  //         child: const Center(
                  //           child: Text(
                  //             'Mark as Sold',
                  //             style: TextStyle(
                  //               color: Color(0xFFFF5252),
                  //               fontSize: 12,
                  //               fontWeight: FontWeight.w900,
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostAdButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
      color: Colors.white,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PostAdPage()),
          );
        },
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [Color(0xFFFF5252), Color(0xFFFF6B00)],
            ),
          ),
          child: Center(
            child: Text(
              'post_new_ad'.t(fallback: 'Post New Ad'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
