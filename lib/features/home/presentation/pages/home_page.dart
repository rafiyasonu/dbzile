import 'package:flutter/material.dart';
import 'package:dbzile/features/home/presentation/widgets/home_widgets.dart';
import 'package:dbzile/features/postad/presentation/pages/post_ad_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeHeader(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const BannerCarousel(),

                  const SectionHeader(
                    title: 'Buy New Car',
                    badge: 'GET UP TO 30% OFF',
                  ),
                  SizedBox(
                    height: 160,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: const [
                        NewCarCard(
                          title: 'Top Selling\nCars',
                          subtitle: 'Lorem ipsum\ndolor sit',
                          image: 'assets/images/buy_car1.png',
                          bgColor: Color(0xFF1E2A44),
                        ),
                        NewCarCard(
                          title: 'Under\n₹10 Lakh',
                          subtitle: 'Budget friendly\npicks',
                          image: 'assets/images/buy_car2.png',
                          bgColor: Color(0xFF9E7724),
                        ),
                        NewCarCard(
                          title: 'Best\nFamily Cars',
                          subtitle: 'Safe - Spacial -\nReliable',
                          image: 'assets/images/buy_car3.png',
                          bgColor: Color(0xFF4A0E2A),
                        ),
                        SizedBox(width: 15),
                      ],
                    ),
                  ),

                  const SectionHeader(title: 'Best Deals for Used car'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      children: const [
                        Expanded(
                          child: UsedCarDealCard(
                            title: 'Budget\nused cars',
                            image: 'assets/images/used_car1.png',
                            bgColor: Color(0xFFC62828),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: UsedCarDealCard(
                            title: 'Mid Range\nused cars',
                            image: 'assets/images/used_car2.png',
                            bgColor: Color(0xFFC62828),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: UsedCarDealCard(
                            title: 'Premium\nused cars',
                            image: 'assets/images/used_car3.png',
                            bgColor: Color(0xFFC62828),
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
                    child: const ServiceBanner(
                      title: 'Sell Your car in Just 2 Minutes!',
                      subtitle: 'Get More Views, get Better Offers',
                      buttonText: 'Post your ad',
                      bgColor: Color(0xFF462615),
                      backgroundImage: 'assets/images/banner_background.png',
                      buttonTextColor: Colors.white,
                    ),
                  ),

                  const SectionHeader(title: 'Recommended used cars'),
                  SizedBox(
                    height: 290,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: const [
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

                  const SectionHeader(
                    title: 'Need help to finding the right car?',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      children: const [
                        HelpCard(
                          title: 'Ask on Chat',
                          image:
                              'assets/images/help1.png', // Assuming this is the chat/car expert image
                          bgColor: Color(0xFFEEF2FF),
                        ),
                        SizedBox(width: 15),
                        HelpCard(
                          title: 'Call car expert',
                          image: 'assets/images/help2.png',
                          bgColor: Color(0xFFEEF2FF),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                  const BusinessBanner(),

                  const SectionHeader(title: 'Recommended Accessories'),
                  SizedBox(
                    height: 210,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: const [
                        AccessoryCard(
                          title: 'Car Tyres',
                          price: '₹1200',
                          image: 'assets/images/accessories.png',
                        ),
                        AccessoryCard(
                          title: 'Batteries',
                          price: '₹1200',
                          image: 'assets/images/accessories1.png',
                        ),
                        SizedBox(width: 15),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(),
    );
  }
}
