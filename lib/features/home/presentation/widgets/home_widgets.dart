import 'package:dbzile/features/notification/presentation/pages/notification_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/utils/auth_user.dart';
import '../../../car/presentation/pages/car_list_page.dart';
import '../../../postad/presentation/pages/post_ad_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../chat/presentation/pages/chat_list_page.dart';
import '../../../car/presentation/pages/car_details_page.dart';
import '../../../car/presentation/pages/compare_selection_page.dart';
import '../../../car/presentation/pages/search_page.dart';
import '../../../profile/presentation/pages/wishlist.dart';
import '../../../location/presentation/pages/location_selection_page.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../../core/session/session.dart';
import 'package:dbzile/core/api_config.dart';
import 'package:dbzile/utils/translation_service.dart';

String? resolveImageUrl(String? url) {
  if (url == null) return null;
  if (url.contains('localhost')) {
    final baseUri = Uri.parse(ApiConfig.baseUrl);
    final urlUri = Uri.parse(url);
    final resolvedUri = urlUri.replace(
      scheme: baseUri.scheme,
      host: baseUri.host,
      port: baseUri.hasPort ? baseUri.port : null,
    );
    return resolvedUri.toString();
  }
  return url;
}

class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  String _selectedLocation = 'Kolkata';
  List<dynamic> _categories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _fetchCategories();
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

  Future<void> _fetchCategories() async {
    try {
      final response = await AuthUser().callApi(
        method: 'GET',
        api: 'get_all_category',
        requireAuth: false,
      );
      if (response != null &&
          response['status'] == 1 &&
          response['data'] is List) {
        if (mounted) {
          setState(() {
            _categories = response['data'];
            _isLoadingCategories = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingCategories = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 45, 15, 20),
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
                    Container(
                      padding: const EdgeInsets.all(8),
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
                        Icons.location_on,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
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
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationPage(),
                    ),
                  );
                },
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none,
                        color: Colors.black,
                        size: 22,
                      ),
                    ),
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Container(
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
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
                MaterialPageRoute(builder: (context) => const SearchPage()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.white70, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    'search_cars'.t(fallback: 'Search cars'),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildCategoryItem(
                  context,
                  icon: Icons.grid_view,
                  label: 'All',
                  isSelected: true,
                ),
                _buildCategoryItem(
                  context,
                  imagePath: 'assets/images/home_category1.png',
                  label: 'New Car',
                ),
                _buildCategoryItem(
                  context,
                  imagePath: 'assets/images/home_category2.png',
                  label: 'Used Car',
                ),
                _buildCategoryItem(
                  context,
                  imagePath: 'assets/images/home_category3.png',
                  label: 'Heavy',
                ),
                _buildCategoryItem(
                  context,
                  imagePath: 'assets/images/home_category4.png',
                  label: 'Accessories',
                ),
                _buildCategoryItem(
                  context,
                  imagePath: 'assets/images/home_category1.png',
                  label: 'Rent a Car',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _getCategoryIdByLabel(String label) {
    String key = '';
    switch (label) {
      case 'New Car':
        key = 'new-car';
        break;
      case 'Used Car':
        key = 'used-car';
        break;
      case 'Heavy':
      case 'Heavy Vehicles':
        key = 'heavy-vehicles';
        break;
      case 'Accessories':
      case 'Car Accessories':
        key = 'car-accessories';
        break;
      case 'Rent a Car':
      case 'Rent A Car':
      case 'rent-a-car':
        key = 'rent-a-car';
        break;
      default:
        return null;
    }
    for (var category in _categories) {
      if (category['category_key'] == key) {
        return category['category_id']?.toString();
      }
    }
    return null;
  }

  Widget _buildCategoryItem(
    BuildContext context, {
    String? imagePath,
    IconData? icon,
    required String label,
    bool isSelected = false,
  }) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () {
        final categoryId = _getCategoryIdByLabel(label);
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                CarListPage(categoryId: categoryId),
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
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Colors.white, Color(0xFFFFE5D9)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
                color: isSelected ? null : Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: icon != null
                    ? Icon(
                        icon,
                        color: isSelected
                            ? const Color(0xFF771217)
                            : Colors.white,
                        size: 28,
                      )
                    : Image.asset(
                        imagePath!,
                        width: 35,
                        height: 35,
                        fit: BoxFit.contain,
                      ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 66,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 20,
                    child: Text(
                      label
                          .toLowerCase()
                          .replaceAll(' ', '_')
                          .t(fallback: label),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Container(
                      margin: const EdgeInsets.only(top: 5),
                      height: 3,
                      width: 24,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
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

class BannerCarousel extends StatefulWidget {
  final List<dynamic>? banners;
  const BannerCarousel({super.key, this.banners});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  int _currentPage = 0;
  final List<String> _localBanners = [
    'assets/images/home_banner.png',
    'assets/images/banner_background.png',
    'assets/images/banner_background1.png',
  ];

  @override
  Widget build(BuildContext context) {
    final hasBanners = widget.banners != null && widget.banners!.isNotEmpty;
    final int count = hasBanners
        ? widget.banners!.length
        : _localBanners.length;

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: count,
            itemBuilder: (context, index) {
              if (hasBanners) {
                final banner = widget.banners![index];
                final String? imageUrl = banner['image_url'];
                final String? resolvedUrl = resolveImageUrl(imageUrl);
                final Map<String, dynamic>? filter = banner['filter'] != null
                    ? Map<String, dynamic>.from(banner['filter'])
                    : null;
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            CarListPage(initialFilters: filter),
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
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: resolvedUrl != null && resolvedUrl.isNotEmpty
                          ? Image.network(
                              resolvedUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                    'assets/images/home_banner.png',
                                    fit: BoxFit.cover,
                                  ),
                            )
                          : Image.asset(
                              'assets/images/home_banner.png',
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                );
              } else {
                return _buildBanner(context, _localBanners[index]);
              }
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            count,
            (index) => Container(
              width: _currentPage == index ? 15 : 8,
              height: _currentPage == index ? 6 : 8,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? const Color(0xFFE53935)
                    : Colors.grey.shade300,
                borderRadius: _currentPage == index
                    ? BorderRadius.circular(4)
                    : null,
                shape: _currentPage == index
                    ? BoxShape.rectangle
                    : BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBanner(BuildContext context, String image) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CarDetailsPage()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.asset(image, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? badge;

  const SectionHeader({super.key, required this.title, this.badge});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 25, 15, 15),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.t(fallback: title),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D2F3A),
              ),
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF4B2B), Color(0xFFFF8008)],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge!.t(fallback: badge),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class NewCarCard extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final String? image;
  final String? imageUrl;
  final Color bgColor;
  final Color textColor;
  final Map<String, dynamic>? filter;

  const NewCarCard({
    super.key,
    this.title,
    this.subtitle,
    this.image,
    this.imageUrl,
    this.bgColor = const Color(0xFF1E2A44),
    this.textColor = Colors.white,
    this.filter,
  });

  Widget _buildFallbackContent() {
    return Stack(
      children: [
        // Background Decorative Shapes
        Positioned(
          top: -15,
          right: -15,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color:
                  (textColor == Colors.black
                          ? Colors.blue.shade50
                          : Colors.white)
                      .withOpacity(0.15),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: 35,
          left: -10,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color:
                  (textColor == Colors.black
                          ? Colors.blue.shade50
                          : Colors.white)
                      .withOpacity(0.1),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
              const SizedBox(height: 4),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: textColor.withOpacity(0.7),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        if (image != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Image.asset(image!, height: 76, fit: BoxFit.contain),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveImageUrl(imageUrl);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                CarListPage(initialFilters: filter),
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
      },
      child: Container(
        width: 102,
        margin: const EdgeInsets.only(left: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: resolvedUrl != null && resolvedUrl.isNotEmpty
              ? Image.network(
                  resolvedUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildFallbackContent(),
                )
              : _buildFallbackContent(),
        ),
      ),
    );
  }
}

class UsedCarDealCard extends StatelessWidget {
  final String? title;
  final String? image;
  final String? imageUrl;
  final Color bgColor;
  final Alignment imageAlignment;
  final Map<String, dynamic>? filter;

  const UsedCarDealCard({
    super.key,
    this.title,
    this.image,
    this.imageUrl,
    this.bgColor = const Color(0xFFC62828),
    this.imageAlignment = Alignment.bottomRight,
    this.filter,
  });

  Widget _buildFallbackContent() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          const SizedBox(height: 10),
          if (image != null)
            Expanded(
              child: Align(
                alignment: imageAlignment,
                child: Image.asset(image!, height: 45, fit: BoxFit.contain),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveImageUrl(imageUrl);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                CarListPage(initialFilters: filter),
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
      },
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          gradient: resolvedUrl != null && resolvedUrl.isNotEmpty
              ? null
              : LinearGradient(
                  colors: [const Color(0xFF991C22), const Color(0xFFFF2E39)],
                  stops: const [0, 1],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          borderRadius: BorderRadius.circular(15),
          color: bgColor,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: resolvedUrl != null && resolvedUrl.isNotEmpty
              ? Image.network(
                  resolvedUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildFallbackContent(),
                )
              : _buildFallbackContent(),
        ),
      ),
    );
  }
}

class RecommendedCarCard extends StatefulWidget {
  final String? image;
  final String? imageUrl;
  final String year;
  final String brand;
  final String model;
  final String variant;
  final String mileage;
  final String fuel;
  final String transmission;
  final String price;
  final String? currency;
  final String? adId;
  final bool isFavorite;
  final Function(String, bool)? onFavoriteToggled;

  const RecommendedCarCard({
    super.key,
    this.image,
    this.imageUrl,
    required this.year,
    required this.brand,
    required this.model,
    required this.variant,
    required this.mileage,
    required this.fuel,
    required this.transmission,
    required this.price,
    this.currency,
    this.adId,
    this.isFavorite = false,
    this.onFavoriteToggled,
  });

  @override
  State<RecommendedCarCard> createState() => _RecommendedCarCardState();
}

class _RecommendedCarCardState extends State<RecommendedCarCard> {
  final AuthUser _authUser = AuthUser();
  bool _isFavorite = false;
  bool _isFavoriteLoading = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  @override
  void didUpdateWidget(RecommendedCarCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFavorite != oldWidget.isFavorite) {
      _isFavorite = widget.isFavorite;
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
        "project_id": widget.adId.toString(),
        "cmd": _isFavorite ? "remove" : "add",
        "action_type": "favorite",
      };

      Map<String, dynamic> extraQuery = {};
      if (memberId.isNotEmpty) {
        extraQuery['member_id'] = memberId;
      }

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

        if (widget.onFavoriteToggled != null && widget.adId != null) {
          widget.onFavoriteToggled!(widget.adId!, newFavoriteState);
        }

        if (mounted) {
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
        }
      } else {
        final errorMsg =
            response?['message'] ??
            'failed_to_update_favorite'.t(
              fallback: 'Failed to update favorite',
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'network_error'.t(fallback: 'Network error:') + ' $e',
            ),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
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
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              child: Text('login'.t(fallback: 'Login')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveImageUrl(widget.imageUrl);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CarDetailsPage(adId: widget.adId ?? '616'),
          ),
        );
      },
      child: Container(
        width: 230,
        margin: const EdgeInsets.only(left: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 8),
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
                  child: resolvedUrl != null && resolvedUrl.isNotEmpty
                      ? Image.network(
                          resolvedUrl,
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(
                                widget.image ??
                                    'assets/images/recommended_car1.png',
                                height: 140,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                        )
                      : Image.asset(
                          widget.image ?? 'assets/images/recommended_car1.png',
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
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
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFFF5252),
                                ),
                              ),
                            )
                          : Icon(
                              _isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: const Color(0xFFFF5252),
                              size: 18,
                            ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.variant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (widget.fuel.isNotEmpty) ...[
                        _buildTag(widget.fuel),
                        const SizedBox(width: 6),
                      ],
                      if (widget.transmission.isNotEmpty)
                        Flexible(child: _buildTag(widget.transmission)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (widget.mileage.isNotEmpty) ...[
                        _buildTag(widget.mileage),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: RichText(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D2F3A),
                            ),
                            children: [
                              TextSpan(text: widget.price),
                              if (widget.currency != null &&
                                  widget.currency!.isNotEmpty) ...[
                                const TextSpan(text: ' '),
                                TextSpan(
                                  text: widget.currency,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class ServiceBanner extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String buttonText;
  final String? image;
  final Color bgColor;
  final Color? buttonColor;
  final Color? buttonTextColor;
  final String? backgroundImage;

  const ServiceBanner({
    super.key,
    required this.title,
    this.subtitle,
    required this.buttonText,
    this.image,
    required this.bgColor,
    this.buttonColor,
    this.buttonTextColor,
    this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        image: backgroundImage != null
            ? DecorationImage(
                image: AssetImage(backgroundImage!),
                fit: BoxFit.fill,
                colorFilter: ColorFilter.mode(
                  bgColor.withOpacity(0.7),
                  BlendMode.darken,
                ),
              )
            : null,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 30, 0),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    width:
                        MediaQuery.of(context).size.width *
                        (image != null ? 0.55 : 0.85),
                    child: Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: buttonColor == null
                        ? const LinearGradient(
                            colors: [Color(0xFFFF4B2B), Color(0xFFFF8008)],
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                          )
                        : null,
                    color: buttonColor,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    buttonText,
                    style: TextStyle(
                      color: buttonTextColor ?? Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (image != null)
            Positioned(
              right: 0,
              bottom: 0,
              top: 0,
              child: Image.asset(
                image!,
                fit: BoxFit.contain,
                width: MediaQuery.of(context).size.width * 0.45,
              ),
            ),
        ],
      ),
    );
  }
}

class HelpCard extends StatelessWidget {
  final String title;
  final String image;
  final Color bgColor;
  final VoidCallback? onTap;

  const HelpCard({
    super.key,
    required this.title,
    required this.image,
    required this.bgColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(15),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Image.asset(image, height: 68, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccessoryCard extends StatelessWidget {
  final String title;
  final String price;
  final String? image;
  final String? imageUrl;
  final Map<String, dynamic>? filter;

  const AccessoryCard({
    super.key,
    required this.title,
    required this.price,
    this.image,
    this.imageUrl,
    this.filter,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveImageUrl(imageUrl);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                CarListPage(initialFilters: filter),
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
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(left: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              child: resolvedUrl != null && resolvedUrl.isNotEmpty
                  ? Image.network(
                      resolvedUrl,
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        image ?? 'assets/images/accessories.png',
                        height: 100,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      image ?? 'assets/images/accessories.png',
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE53935),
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

class CompareCarsBanner extends StatelessWidget {
  const CompareCarsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      height: 180,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB8851E), Color(0xFFD49E35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -5,
            bottom: 0,
            top: 20,
            child: Image.asset(
              'assets/images/banner_car.png',
              fit: BoxFit.contain,
              width: MediaQuery.of(context).size.width * 0.52,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'compare_cars'.t(fallback: 'Compare Cars'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 170,
                  child: Text(
                    'compare_features_price_find_the_best_one'.t(
                      fallback: 'Compare features, price & find the best one',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CompareSelectionPage(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'compare_now'.t(fallback: 'Compare Now'),
                      style: const TextStyle(
                        color: Color(0xFFFF3D00),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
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

class BusinessBanner extends StatelessWidget {
  const BusinessBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF111111), Color(0xFF333333)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/banner_background1.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              ),
            ),
            // Black Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.95),
                      Colors.black.withOpacity(0.8),
                      Colors.black.withOpacity(0.2),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.4, 0.7, 1.0],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'built_for_business'.t(fallback: 'Built for Business'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    'built_to_last'.t(fallback: 'Built to Last.'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.deepOrangeAccent,
                      letterSpacing: -0.5,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'compare_features_price'.t(
                      fallback: 'Compare features, price',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CarListPage(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'explore_now'.t(fallback: 'Explore Now'),
                        style: const TextStyle(
                          color: Color(0xFF2D2F3A),
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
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

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 65,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_filled, 'Home', isSelected: true),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChatListPage(),
                        ),
                      );
                    },
                    child: _buildNavItem(Icons.chat_bubble_outline, 'Chat'),
                  ),
                  const SizedBox(width: 60), // Space for center button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const WishlistPage(),
                        ),
                      );
                    },
                    child: _buildNavItem(Icons.favorite_border, 'Wishlist'),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfilePage(),
                        ),
                      );
                    },
                    child: _buildNavItem(Icons.person_outline, 'Account'),
                  ),
                ],
              ),
              Positioned(
                top: -20,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      final isLoggedIn =
                          userSession.authToken != null &&
                          userSession.authToken!.isNotEmpty;
                      if (isLoggedIn) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PostAdPage(),
                          ),
                        );
                      } else {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          builder: (context) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                28,
                                24,
                                36,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 24),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF3F0),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.lock_outline,
                                      color: Color(0xFFFF4B2B),
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'login_required'.t(
                                      fallback: 'Login Required',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF2D2F3A),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'you_need_to_be_logged_in_to_post_an_ad'.t(
                                      fallback:
                                          'You need to be logged in to post an Ad.',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginPage(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF4B2B),
                                            Color(0xFFFF8008),
                                          ],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'login_now'.t(fallback: 'Login Now'),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Text(
                                      'maybe_later'.t(fallback: 'Maybe Later'),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }
                    },
                    child: Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF4B2B), Color(0xFFFF8008)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF4B2B).withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 30,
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

  Widget _buildNavItem(IconData icon, String label, {bool isSelected = false}) {
    return SizedBox(
      width: 60,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF3D3935) : Colors.grey.shade600,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label.toLowerCase().t(fallback: label),
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF3D3935)
                  : Colors.grey.shade600,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
