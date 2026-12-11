import 'package:flutter/material.dart';
import 'contact_seller_page.dart';
import 'book_test_drive_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _sectionKeys = List.generate(5, (_) => GlobalKey());
  bool _isScrollingManually = false;

  final List<Map<String, dynamic>> _tabs = [
    {'label': 'Exterior', 'icon': 'assets/images/exterior.png'},
    {'label': 'Interior', 'icon': 'assets/images/interior.png'},
    {'label': 'Features', 'icon': 'assets/images/features.png'},
    {'label': 'Highlights', 'icon': Icons.auto_awesome},
    {'label': 'Tyres', 'icon': 'assets/images/tyers.png'},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isScrollingManually) return;

    double threshold = 300;
    int newIndex = _selectedIndex;

    for (int i = 0; i < _sectionKeys.length; i++) {
      final context = _sectionKeys[i].currentContext;
      if (context != null) {
        final renderBox = context.findRenderObject() as RenderBox;
        final position = renderBox.localToGlobal(Offset.zero).dy;

        if (position < threshold) {
          newIndex = i;
        } else {
          break;
        }
      }
    }

    // Special case: if we are at the bottom of the scroll view, highlight the last section
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      newIndex = _sectionKeys.length - 1;
    }

    if (newIndex != _selectedIndex) {
      setState(() {
        _selectedIndex = newIndex;
      });
    }
  }

  void _scrollToSection(int index) async {
    final context = _sectionKeys[index].currentContext;
    if (context != null) {
      setState(() {
        _isScrollingManually = true;
        _selectedIndex = index;
      });
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      setState(() {
        _isScrollingManually = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF322929),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 10),
            _buildTabs(),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Exterior Section
                      Container(
                        key: _sectionKeys[0],
                        child: _buildSectionTitle('Exterior'),
                      ),
                      const SizedBox(height: 10),
                      _buildImageCard('assets/images/car_details1.png'),
                      const SizedBox(height: 12),
                      _buildImageCard('assets/images/car_details1.png'),
                      const SizedBox(height: 20),

                      // Interior Section
                      Container(
                        key: _sectionKeys[1],
                        child: _buildSectionTitle('Interior'),
                      ),
                      const SizedBox(height: 10),
                      _buildImageCard('assets/images/interior.png'),
                      const SizedBox(height: 12),
                      _buildImageCard('assets/images/interior.png'),
                      const SizedBox(height: 20),

                      // Features Section
                      Container(
                        key: _sectionKeys[2],
                        child: _buildSectionTitle('Features'),
                      ),
                      const SizedBox(height: 10),
                      _buildImageCard('assets/images/features.png'),
                      const SizedBox(height: 12),
                      _buildImageCard('assets/images/features.png'),
                      const SizedBox(height: 20),

                      // Highlights Section
                      Container(
                        key: _sectionKeys[3],
                        child: _buildSectionTitle('Highlights'),
                      ),
                      const SizedBox(height: 10),
                      _buildImageCard('assets/images/car_details1.png'),
                      const SizedBox(height: 20),

                      // Tyres Section
                      Container(
                        key: _sectionKeys[4],
                        child: _buildSectionTitle('Tyres'),
                      ),
                      const SizedBox(height: 10),
                      _buildImageCard('assets/images/tyers.png'),
                      const SizedBox(height: 12),
                      _buildImageCard('assets/images/tyers.png'),
                      const SizedBox(
                        height: 30,
                      ), // Increased padding to allow scrolling to top
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      // bottomNavigationBar: _buildBottomSection(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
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
            'gallery'.t(fallback: 'Gallery'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_tabs.length, (index) {
          final tab = _tabs[index];
          return GestureDetector(
            onTap: () => _scrollToSection(index),
            child: _buildThumbIcon(
              tab['label'],
              tab['icon'],
              isSelected: _selectedIndex == index,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildThumbIcon(
    String label,
    dynamic iconData, {
    bool isSelected = false,
  }) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 2,
            ),
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white10,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: iconData is IconData
                  ? Container(
                      color: Colors.white,
                      child: Icon(iconData, color: Colors.deepOrange, size: 30),
                    )
                  : Image.asset(iconData, fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label.toLowerCase().t(fallback: label),
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toLowerCase().t(fallback: title),
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    );
  }

  Widget _buildImageCard(String assetPath) {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white54,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(assetPath, fit: BoxFit.cover),
      ),
    );
  }

  // Widget _buildBottomSection() {
  //   return Container(
  //     padding: const EdgeInsets.fromLTRB(15, 15, 15, 2),
  //     decoration: const BoxDecoration(
  //       color: Colors.white,
  //     ),
  //     child: SafeArea(
  //       top: false,
  //       child: Row(
  //         children: [
  //           Expanded(
  //             child: GestureDetector(
  //               onTap: () {
  //                 Navigator.push(
  //                   context,
  //                   MaterialPageRoute(
  //                     builder: (context) => const ContactSellerPage(),
  //                   ),
  //                 );
  //               },
  //               child: Container(
  //                 height: 50,
  //                 decoration: BoxDecoration(
  //                   borderRadius: BorderRadius.circular(30),
  //                   gradient: const LinearGradient(
  //                     colors: [
  //                       Color(0xFFFF3B3B),
  //                       Color(0xFFFF6B00),
  //                     ],
  //                     begin: Alignment.centerLeft,
  //                     end: Alignment.centerRight,
  //                   ),
  //                 ),
  //                 child: const Center(
  //                   child: Text(
  //                     'Contact Now',
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 15,
  //                       fontWeight: FontWeight.w700,
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: GestureDetector(
  //               onTap: () {
  //                 Navigator.push(
  //                   context,
  //                   MaterialPageRoute(builder: (context) => const BookTestDrivePage()),
  //                 );
  //               },
  //               child: Container(
  //                 height: 50,
  //                 decoration: BoxDecoration(
  //                   borderRadius: BorderRadius.circular(30),
  //                   gradient: const LinearGradient(
  //                     colors: [
  //                       Color(0xFF991C22),
  //                       Color(0xFFFF2E39),
  //                     ],
  //                     begin: Alignment.centerLeft,
  //                     end: Alignment.centerRight,
  //                   ),
  //                 ),
  //                 child: const Center(
  //                   child: Text(
  //                     'Free Test Drive',
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 15,
  //                       fontWeight: FontWeight.w700,
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
