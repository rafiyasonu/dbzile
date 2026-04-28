import 'package:flutter/material.dart';
import 'filter_page.dart';
import 'contact_seller_page.dart';
import 'car_details_page.dart';
import 'book_test_drive_page.dart';
import '../../../location/presentation/pages/location_selection_page.dart';
import '../../../profile/presentation/pages/wishlist.dart';
import 'search_page.dart';
import 'compare_page.dart';

class CarListPage extends StatefulWidget {
  const CarListPage({super.key});

  @override
  State<CarListPage> createState() => _CarListPageState();
}

class _CarListPageState extends State<CarListPage> {
  final List<String> _selectedCars = [];

  void _toggleCompare(String carTitle, bool isSelected) {
    setState(() {
      if (isSelected) {
        if (!_selectedCars.contains(carTitle)) {
          _selectedCars.add(carTitle);
        }
      } else {
        _selectedCars.remove(carTitle);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ListHeader(),
                const FilterBar(),
                const SizedBox(height: 0),
                CarListCard(
                  title: '2017 Tata Tiago 1.2 Revotron',
                  kms: '11,000 Kms',
                  transmission: 'Manual',
                  fuelType: 'Petrol',
                  price: '₹3.55 Lakh',
                  image: 'assets/images/recommended_car1.png',
                  location: 'Gurgaon',
                  isSelected: _selectedCars.contains('2017 Tata Tiago 1.2 Revotron (1)'), // Unique ID logic if needed, using names for now
                  onCompareChanged: (selected) => _toggleCompare('2017 Tata Tiago 1.2 Revotron', selected),
                ),
                CarListCard(
                  title: '2017 Tata Tiago 1.2 Revotron',
                  kms: '11,000 Kms',
                  transmission: 'Manual',
                  fuelType: 'Petrol',
                  price: '₹3.55 Lakh',
                  image: 'assets/images/list_car1.png',
                  location: 'Gurgaon',
                  isSelected: _selectedCars.contains('2017 Tata Tiago 1.2 Revotron (2)'),
                  onCompareChanged: (selected) => _toggleCompare('2017 Tata Tiago 1.2 Revotron (2)', selected),
                ),
                const BrandSection(),
                CarListCard(
                  title: '2017 Tata Tiago 1.2 Revotron',
                  kms: '11,000 Kms',
                  transmission: 'Manual',
                  fuelType: 'Petrol',
                  price: '₹3.55 Lakh',
                  image: 'assets/images/recommended_car1.png',
                  location: 'Gurgaon',
                  isSelected: _selectedCars.contains('2017 Tata Tiago 1.2 Revotron (3)'),
                  onCompareChanged: (selected) => _toggleCompare('2017 Tata Tiago 1.2 Revotron (3)', selected),
                ),
                const SizedBox(height: 120), // Space for bottom bar
              ],
            ),
          ),
          if (_selectedCars.isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildCompareBottomBar(),
            ),
        ],
      ),
    );
  }

  Widget _buildCompareBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _selectedCars.map((car) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _toggleCompare(car, false),
                      child: const Icon(Icons.close, size: 14, color: Color(0xFF2D2F3A)),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      car.split(' (')[0], // Remove unique ID for display
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ComparePage()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: const Text(
                'Compare Now',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class ListHeader extends StatelessWidget {
  const ListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 45, 15, 25),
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
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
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
                    MaterialPageRoute(builder: (context) => const LocationSelectionPage()),
                  );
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
                      child: const Icon(Icons.location_on, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Kolkata',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.white),
                  ],
                ),
              ),
              Stack(
                children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WishlistPage()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite_border, color: Colors.black, size: 22),
                ),
              ),
                ],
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
                children: const [
                  Icon(Icons.search, color: Colors.white70, size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Search cars',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
      child: Row(
        children: [
          _buildFilterChip(
            context,
            'Filter',
            Icons.tune,
            hasIcon: true,
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const FilterPage(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    const begin = Offset(0.0, 1.0); // Slide from bottom
                    const end = Offset.zero;
                    const curve = Curves.easeOutCubic;
                    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                    return SlideTransition(position: animation.drive(tween), child: child);
                  },
                  transitionDuration: const Duration(milliseconds: 400),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            context,
            'Sort',
            Icons.sort,
            hasIcon: true,
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const SortBottomSheet(),
              );
            },
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            context,
            'Budget',
            Icons.keyboard_arrow_down,
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const FilterPage(initialCategoryIndex: 0),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    const begin = Offset(0.0, 1.0);
                    const end = Offset.zero;
                    const curve = Curves.easeOutCubic;
                    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                    return SlideTransition(position: animation.drive(tween), child: child);
                  },
                  transitionDuration: const Duration(milliseconds: 400),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            context,
            'Brand & Model',
            Icons.keyboard_arrow_down,
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const FilterPage(initialCategoryIndex: 1),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    const begin = Offset(0.0, 1.0);
                    const end = Offset.zero;
                    const curve = Curves.easeOutCubic;
                    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                    return SlideTransition(position: animation.drive(tween), child: child);
                  },
                  transitionDuration: const Duration(milliseconds: 400),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, IconData icon, {bool hasIcon = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            if (hasIcon && (label == 'Filter' || label == 'Sort'))
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF4B2B),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 14),
              ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D2F3A),
              ),
            ),
            if (!hasIcon || (label != 'Filter' && label != 'Sort'))
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(icon, color: Colors.grey.shade400, size: 18),
              ),
          ],
        ),
      ),
    );
  }
}

class CarListCard extends StatefulWidget {
  final String title;
  final String kms;
  final String transmission;
  final String fuelType;
  final String price;
  final String image;
  final String location;
  final bool isSelected;
  final ValueChanged<bool> onCompareChanged;

  const CarListCard({
    super.key,
    required this.title,
    required this.kms,
    required this.transmission,
    required this.fuelType,
    required this.price,
    required this.image,
    required this.location,
    required this.isSelected,
    required this.onCompareChanged,
  });

  @override
  State<CarListCard> createState() => _CarListCardState();
}

class _CarListCardState extends State<CarListCard> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const CarDetailsPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeOutCubic;
              var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(position: animation.drive(tween), child: child);
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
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
                  child: Image.asset(
                    widget.image,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_border, color: Colors.red, size: 20),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(10),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: Colors.grey, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          widget.location,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${widget.kms} • ${widget.transmission} • ${widget.fuelType}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.price,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF2F2F2)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Colors.grey, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        widget.location,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          widget.onCompareChanged(!widget.isSelected);
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: widget.isSelected ? Colors.red : Colors.transparent,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: widget.isSelected ? Colors.red : Colors.grey.shade300,
                                  width: 1.5,
                                ),
                              ),
                              child: widget.isSelected
                                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                                  : null,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Compare',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF2D2F3A),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ContactSellerPage()),
                            );
                          },
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'Contact Now',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const BookTestDrivePage()),
                            );
                          },
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              color: const Color(0xFFB3261E),
                            ),
                            child: const Center(
                              child: Text(
                                'Free Test Drive',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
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
}

class BrandSection extends StatelessWidget {
  const BrandSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF991C22),
            const Color(0xFFFF2E39),
          ],
          stops: const [0, 1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(15),
            child: Text(
              'Filter by Brands',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 15, bottom: 20),
            child: Row(
              children: [
                _buildBrandCard('assets/images/Maruti Suzuki.png'),
                _buildBrandCard('assets/images/hyundai.png'),
                _buildBrandCard('assets/images/tata.png'),
                _buildBrandCard('assets/images/honda.png'),
              ],
            ),
          ),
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
      ),
      padding: const EdgeInsets.all(10),
      child: Image.asset(image, fit: BoxFit.contain),
    );
  }
}

class SortBottomSheet extends StatefulWidget {
  const SortBottomSheet({super.key});

  @override
  State<SortBottomSheet> createState() => _SortBottomSheetState();
}

class _SortBottomSheetState extends State<SortBottomSheet> {
  String _selectedOption = 'Best Match';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(0, 20, 0, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Sort By',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D2F3A),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildSortOption('Best Match'),
          _buildDivider(),
          _buildSortOption('Recently Added'),
          _buildDivider(),
          _buildSectionHeader('PRICE'),
          _buildSortOption('Low to High'),
          _buildSortOption('High to Low'),
          _buildDivider(),
          _buildSectionHeader('KMS DRIVEN'),
          _buildSortOption('Low to High', keyPrefix: 'kms_'),
          _buildSortOption('High to Low', keyPrefix: 'kms_'),
          _buildDivider(),
          _buildSectionHeader('CARS AGE'),
          _buildSortOption('New to Old'),
          _buildSortOption('Old to New'),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade400,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Divider(height: 1, color: Colors.grey.shade200),
    );
  }

  Widget _buildSortOption(String label, {String? keyPrefix}) {
    String uniqueLabel = keyPrefix != null ? '$keyPrefix$label' : label;
    bool isSelected = _selectedOption == uniqueLabel;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedOption = uniqueLabel;
        });
        Future.delayed(const Duration(milliseconds: 200), () {
          Navigator.pop(context);
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? const Color(0xFF2D2F3A) : const Color(0xFF2D2F3A).withValues(alpha: 0.7),
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.red : Colors.grey.shade200,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
