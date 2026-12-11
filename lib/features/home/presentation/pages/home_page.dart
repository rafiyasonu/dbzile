import 'package:flutter/material.dart';
import 'package:dbzile/features/home/presentation/widgets/home_widgets.dart';
import 'package:dbzile/features/postad/presentation/pages/post_ad_page.dart';
import 'package:dbzile/features/home/presentation/pages/car_expert_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/utils/translation_service.dart';
import 'package:dbzile/features/chat/presentation/pages/chat_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> _homeData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
  }

  Future<void> _fetchHomeData() async {
    try {
      final auth = AuthUser();
      final memberData = await auth.getMemberData();
      final memberId = memberData?['member_id']?.toString();
      
      Map<String, dynamic> extraQuery = {};
      if (memberId != null) {
        extraQuery['member_id'] = memberId;
      }

      final response = await auth.callApi(
        method: 'GET',
        api: 'home/',
        extraQuery: extraQuery,
        requireAuth: auth.isLoggedIn,
      );
      final responseStr = "Response: $response";
      final pattern = RegExp('.{1,800}');
      pattern.allMatches(responseStr).forEach((match) => print(match.group(0)));
      if (response != null &&
          response['status'] == 1 &&
          response['data'] != null) {
        if (mounted) {
          setState(() {
            _homeData = response['data'];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasBanners =
        _homeData['banner'] != null && (_homeData['banner'] as List).isNotEmpty;
    final hasNewCars =
        _homeData['buy_new_car'] != null &&
        (_homeData['buy_new_car'] as List).isNotEmpty;
    final hasBestDeals =
        _homeData['best_deals'] != null &&
        (_homeData['best_deals'] as List).isNotEmpty;
    final hasRecommended =
        _homeData['recommended_ads'] != null &&
        (_homeData['recommended_ads'] as List).isNotEmpty;
    final hasAccessories =
        _homeData['accessories'] != null &&
        (_homeData['accessories'] as List).isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchHomeData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    BannerCarousel(
                      banners: hasBanners ? _homeData['banner'] : null,
                    ),

                    SectionHeader(
                      title: 'buy_new_car'.t(fallback: 'Buy New Car'),
                      badge: 'get_up_to_30_off'.t(
                        fallback: 'GET UP TO 30% OFF',
                      ),
                    ),
                    SizedBox(
                      height: 160,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: hasNewCars
                            ? [
                                ...(_homeData['buy_new_car'] as List)
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                      final int index = entry.key;
                                      final item = entry.value;

                                      String? title;
                                      String? subtitle;
                                      String? fallbackAsset;
                                      Color bgColor = const Color(0xFF1E2A44);

                                      if (index == 0) {
                                        title = 'top_selling_cars'.t(
                                          fallback: 'Top Selling\nCars',
                                        );
                                        subtitle = 'lorem_ipsum_dolor_sit'.t(
                                          fallback: 'Lorem ipsum\ndolor sit',
                                        );
                                        fallbackAsset =
                                            'assets/images/buy_car1.png';
                                        bgColor = const Color(0xFF1E2A44);
                                      } else if (index == 1) {
                                        title = 'under_10_lakh'.t(
                                          fallback: 'Under\n₹10 Lakh',
                                        );
                                        subtitle = 'budget_friendly_picks'.t(
                                          fallback: 'Budget friendly\npicks',
                                        );
                                        fallbackAsset =
                                            'assets/images/buy_car2.png';
                                        bgColor = const Color(0xFF9E7724);
                                      } else {
                                        title = 'best_family_cars'.t(
                                          fallback: 'Best\nFamily Cars',
                                        );
                                        subtitle = 'safe_spacial_reliable'.t(
                                          fallback:
                                              'Safe - Spacial -\nReliable',
                                        );
                                        fallbackAsset =
                                            'assets/images/buy_car3.png';
                                        bgColor = const Color(0xFF4A0E2A);
                                      }

                                      return NewCarCard(
                                        title: title,
                                        subtitle: subtitle,
                                        image: fallbackAsset,
                                        bgColor: bgColor,
                                        imageUrl: item['image_url'],
                                        filter: item['filter'] != null
                                            ? Map<String, dynamic>.from(
                                                item['filter'],
                                              )
                                            : null,
                                      );
                                    })
                                    .toList(),
                                const SizedBox(width: 15),
                              ]
                            : [
                                NewCarCard(
                                  title: 'top_selling_cars'.t(
                                    fallback: 'Top Selling\nCars',
                                  ),
                                  subtitle: 'lorem_ipsum_dolor_sit'.t(
                                    fallback: 'Lorem ipsum\ndolor sit',
                                  ),
                                  image: 'assets/images/buy_car1.png',
                                  bgColor: const Color(0xFF1E2A44),
                                ),
                                NewCarCard(
                                  title: 'under_10_lakh'.t(
                                    fallback: 'Under\n₹10 Lakh',
                                  ),
                                  subtitle: 'budget_friendly_picks'.t(
                                    fallback: 'Budget friendly\npicks',
                                  ),
                                  image: 'assets/images/buy_car2.png',
                                  bgColor: const Color(0xFF9E7724),
                                ),
                                NewCarCard(
                                  title: 'best_family_cars'.t(
                                    fallback: 'Best\nFamily Cars',
                                  ),
                                  subtitle: 'safe_spacial_reliable'.t(
                                    fallback: 'Safe - Spacial -\nReliable',
                                  ),
                                  image: 'assets/images/buy_car3.png',
                                  bgColor: const Color(0xFF4A0E2A),
                                ),
                                const SizedBox(width: 15),
                              ],
                      ),
                    ),
                    SectionHeader(
                      title: 'best_deals_for_used_car'.t(
                        fallback: 'Best Deals for Used car',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        children: hasBestDeals
                            ? (_homeData['best_deals'] as List)
                                  .asMap()
                                  .entries
                                  .map<Widget>((entry) {
                                    final int index = entry.key;
                                    final item = entry.value;

                                    String? title;
                                    String? fallbackAsset;
                                    Color bgColor = const Color(0xFFC62828);
                                    Alignment imageAlignment =
                                        Alignment.bottomRight;

                                    if (index == 0) {
                                      title = 'budget_used_cars'.t(
                                        fallback: 'Budget\nused cars',
                                      );
                                      fallbackAsset =
                                          'assets/images/used_car1.png';
                                    } else if (index == 1) {
                                      title = 'mid_range_used_cars'.t(
                                        fallback: 'Mid Range\nused cars',
                                      );
                                      fallbackAsset =
                                          'assets/images/used_car2.png';
                                    } else {
                                      title = 'premium_used_cars'.t(
                                        fallback: 'Premium\nused cars',
                                      );
                                      fallbackAsset =
                                          'assets/images/used_car3.png';
                                      imageAlignment = Alignment.bottomLeft;
                                    }

                                    return Expanded(
                                      child: UsedCarDealCard(
                                        title: title,
                                        image: fallbackAsset,
                                        imageAlignment: imageAlignment,
                                        bgColor: bgColor,
                                        imageUrl: item['image_url'],
                                        filter: item['filter'] != null
                                            ? Map<String, dynamic>.from(
                                                item['filter'],
                                              )
                                            : null,
                                      ),
                                    );
                                  })
                                  .toList()
                                  .fold<List<Widget>>([], (list, element) {
                                    if (list.isNotEmpty)
                                      list.add(const SizedBox(width: 10));
                                    list.add(element);
                                    return list;
                                  })
                            : [
                                Expanded(
                                  child: UsedCarDealCard(
                                    title: 'budget_used_cars'.t(
                                      fallback: 'Budget\nused cars',
                                    ),
                                    image: 'assets/images/used_car1.png',
                                    bgColor: const Color(0xFFC62828),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: UsedCarDealCard(
                                    title: 'mid_range_used_cars'.t(
                                      fallback: 'Mid Range\nused cars',
                                    ),
                                    image: 'assets/images/used_car2.png',
                                    bgColor: const Color(0xFFC62828),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: UsedCarDealCard(
                                    title: 'premium_used_cars'.t(
                                      fallback: 'Premium\nused cars',
                                    ),
                                    image: 'assets/images/used_car3.png',
                                    bgColor: const Color(0xFFC62828),
                                    imageAlignment: Alignment.bottomLeft,
                                  ),
                                ),
                              ],
                      ),
                    ),

                    const SizedBox(height: 28),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PostAdPage(),
                          ),
                        );
                      },
                      child: ServiceBanner(
                        title: 'sell_your_car_in_just_2_minutes'.t(
                          fallback: 'Sell Your car in Just 2 Minutes!',
                        ),
                        subtitle: 'get_more_views_get_better_offers'.t(
                          fallback: 'Get More Views, get Better Offers',
                        ),
                        buttonText: 'post_your_ad'.t(fallback: 'Post your ad'),
                        bgColor: const Color(0xFF462615),
                        backgroundImage: 'assets/images/banner_background.png',
                        buttonTextColor: Colors.white,
                      ),
                    ),

                    SectionHeader(
                      title: 'recommended_used_cars'.t(
                        fallback: 'Recommended used cars',
                      ),
                    ),
                    SizedBox(
                      height: 290,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: hasRecommended
                            ? [
                                ...(_homeData['recommended_ads'] as List).map((
                                  ad,
                                ) {
                                  final String id =
                                      ad['project_id']?.toString() ?? '';
                                  final String title =
                                      ad['project_title']?.toString() ?? '';
                                  final String priceVal =
                                      ad['price']?.toString() ?? '0.00';
                                  final String currency =
                                      ad['price_currency']?.toString() ?? 'AED';
                                  final String formattedPrice =
                                      currency.isNotEmpty
                                      ? '$currency $priceVal'
                                      : priceVal;
                                  final String year =
                                      ad['reg_yr']?.toString() ?? '';
                                  final String brand =
                                      (ad['category_subchild_name'] ??
                                              ad['category_name'] ??
                                              '')
                                          .toString();
                                  final String model =
                                      (ad['category_sub_subchild_name'] ?? '')
                                          .toString();
                                  final String variant =
                                      (ad['category_sub_sub_subchild_name'] ??
                                              '')
                                          .toString();
                                  final String mileage = ad['kilo_drvn'] != null
                                      ? '${ad['kilo_drvn'].toString()} km'
                                      : '';

                                  String fuel = '';
                                  String transmission = '';
                                  if (ad['highlight_fields_data'] is List) {
                                    for (var field
                                        in ad['highlight_fields_data']) {
                                      if (field['name'] == 'Fuel Type') {
                                        fuel = field['value']?.toString() ?? '';
                                      } else if (field['name'] ==
                                          'Transmission Type') {
                                        transmission =
                                            field['value']?.toString() ?? '';
                                      }
                                    }
                                  }

                                  final String? imageUrl =
                                      (ad['images'] is List &&
                                          (ad['images'] as List).isNotEmpty)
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
                                const SizedBox(width: 15),
                              ]
                            : const [
                                RecommendedCarCard(
                                  image: 'assets/images/recommended_car1.png',
                                  year: '2014',
                                  brand: 'Renault',
                                  model: 'Duster',
                                  variant: 'RXL PETROL',
                                  mileage: '45,000 km',
                                  fuel: 'Petrol',
                                  transmission: 'Manual',
                                  price: 'Rs12.09',
                                ),
                                RecommendedCarCard(
                                  image: 'assets/images/recommended_car2.png',
                                  year: '2014',
                                  brand: 'Renault',
                                  model: 'Duster',
                                  variant: 'RXL PETROL',
                                  mileage: '45,000 km',
                                  fuel: 'Petrol',
                                  transmission: 'Manual',
                                  price: 'Rs12.09',
                                ),
                                SizedBox(width: 15),
                              ],
                      ),
                    ),

                    const SizedBox(height: 28),
                    const CompareCarsBanner(),

                    SectionHeader(
                      title: 'need_help_to_finding_the_right_car'.t(
                        fallback: 'Need help to finding the right car?',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        children: [
                          HelpCard(
                            title: 'ask_on_chat'.t(fallback: 'Ask on Chat'),
                            image: 'assets/images/help1.png',
                            bgColor: const Color(0xFFEEF2FF),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ChatListPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 15),
                          HelpCard(
                            title: 'call_car_expert'.t(
                              fallback: 'Call car expert',
                            ),
                            image: 'assets/images/help2.png',
                            bgColor: const Color(0xFFEEF2FF),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CarExpertPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),
                    const BusinessBanner(),

                    SectionHeader(
                      title: 'recommended_accessories'.t(
                        fallback: 'Recommended Accessories',
                      ),
                    ),
                    SizedBox(
                      height: 210,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: hasAccessories
                            ? [
                                ...(_homeData['accessories'] as List).map((
                                  accessory,
                                ) {
                                  final String title =
                                      (accessory['category_sub_subchild_name'] ??
                                              '')
                                          .toString();
                                  final String priceVal =
                                      (accessory['starting_price'] ?? '0.00')
                                          .toString();
                                  final String formattedPrice = '₹$priceVal';
                                  final String? imageUrl =
                                      accessory['icon_url'];
                                  final filter = {
                                    'category_id': accessory['category_id']
                                        ?.toString(),
                                    'category_subchild_id':
                                        accessory['category_subchild_id']
                                            ?.toString(),
                                    'category_sub_subchild_id':
                                        accessory['category_sub_subchild_id']
                                            ?.toString(),
                                  };
                                  return AccessoryCard(
                                    title: title,
                                    price: formattedPrice,
                                    imageUrl: imageUrl,
                                    filter: filter,
                                  );
                                }).toList(),
                                const SizedBox(width: 15),
                              ]
                            : [
                                AccessoryCard(
                                  title: 'car_tyres'.t(fallback: 'Car Tyres'),
                                  price: '₹1200',
                                  image: 'assets/images/accessories.png',
                                ),
                                AccessoryCard(
                                  title: 'batteries'.t(fallback: 'Batteries'),
                                  price: '₹1200',
                                  image: 'assets/images/accessories1.png',
                                ),
                                const SizedBox(width: 15),
                              ],
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(),
    );
  }
}
