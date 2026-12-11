import 'package:flutter/material.dart';
import 'package:dbzile/features/profile/presentation/pages/my_ads_page.dart';
import 'package:dbzile/features/profile/presentation/pages/wishlist.dart';
import 'package:dbzile/features/profile/presentation/pages/leads_page.dart';
import 'package:dbzile/features/profile/presentation/pages/test_drive_page.dart';
import 'package:dbzile/features/notification/presentation/pages/notification_page.dart';
import 'package:dbzile/core/session/session.dart';
import 'package:dbzile/features/auth/presentation/pages/login_page.dart';
import 'package:dbzile/core/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

import 'package:dbzile/utils/translation_service.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthUser _authUser = AuthUser();
  Map<String, dynamic>? _memberData;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String _selectedLanguage = 'English';
  List<Map<String, String>> _availableLanguages = [];
  bool _isLoadingLanguages = false;
  bool _isApplyingLanguage = false;

  int _myAdsCount = 0;
  int _activeAdsCount = 0;
  int _leadsCount = 0;
  int _testDriveCount = 0;
  int _wishlistCount = 0;
  bool _fetchingOverviewCounts = true;

  String _getLanguageName(String code) {
    const Map<String, String> names = {
      'en': 'English',
      'ar': 'Arabic',
      'hi': 'Hindi',
      'es': 'Spanish',
      'fr': 'French',
    };
    return names[code.toLowerCase()] ?? code.toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _selectedLanguage = _getLanguageName(
      TranslationService().currentLanguageCode,
    );
    TranslationService().languageNotifier.addListener(_onLanguageChanged);
    _loadProfileData();
    _fetchOverviewCounts();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    TranslationService().languageNotifier.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    if (mounted) {
      setState(() {
        _selectedLanguage = _getLanguageName(
          TranslationService().currentLanguageCode,
        );
      });
    }
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("Could not launch $urlString: $e");
    }
  }

  Future<void> _loadProfileData() async {
    final data = await _authUser.getMemberData();
    if (mounted) {
      setState(() {
        _memberData = data;
        if (data != null) {
          _nameController.text = data['member_name']?.toString() ?? '';
          _emailController.text = data['member_email']?.toString() ?? '';
          _phoneController.text = data['member_mobile']?.toString() ?? '';
        }
      });
    }
  }

  Future<void> _fetchOverviewCounts() async {
    if (!_authUser.isLoggedIn) return;

    setState(() {
      _fetchingOverviewCounts = true;
    });

    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final results = await Future.wait([
        _authUser.callApi(
          method: 'GET',
          api: 'my_ads',
          extraQuery: {'member_id': memberId, 'page': '1'},
          requireAuth: true,
        ),
        _authUser.callApi(
          method: 'POST',
          api: 'get_lead_list',
          extraQuery: {'member_id': memberId, 'page': '1'},
          requireAuth: true,
        ),
        _authUser.callApi(
          method: 'GET',
          api: 'get_test_drive_list',
          extraQuery: {'member_id': memberId, 'page': '1'},
          requireAuth: true,
        ),
        _authUser.callApi(
          method: 'GET',
          api: 'my_favorites',
          extraQuery: {'member_id': memberId},
          requireAuth: true,
        ),
      ]);

      int myAds = 0;
      int activeAds = 0;
      int leads = 0;
      int testDrives = 0;
      int wishlist = 0;

      // Parse My Ads
      final adsRes = results[0];
      if (adsRes != null && adsRes['status'] == 1 && adsRes['data'] != null) {
        myAds =
            int.tryParse(adsRes['data']['total_ads']?.toString() ?? '0') ?? 0;
        final List<dynamic> adsList = adsRes['data']['all_projects'] ?? [];
        activeAds = adsList
            .where((ad) => ad['project_status']?.toString() == '1')
            .length;
      }

      // Parse Leads
      final leadsRes = results[1];
      if (leadsRes != null &&
          leadsRes['status'] == 1 &&
          leadsRes['data'] != null) {
        final List<dynamic> allLeads = leadsRes['data']['all_lead'] ?? [];
        leads = allLeads.length;
        final dynamic totalLeads =
            leadsRes['data']['total_leads'] ??
            leadsRes['data']['total_rows'] ??
            leadsRes['data']['total_records'];
        if (totalLeads != null) {
          leads = int.tryParse(totalLeads.toString()) ?? leads;
        } else {
          final totalPages =
              int.tryParse(leadsRes['data']['total_page']?.toString() ?? '1') ??
              1;
          if (totalPages > 1) {
            leads = allLeads.length * totalPages;
          }
        }
      }

      // Parse Test Drives
      final tdRes = results[2];
      if (tdRes != null &&
          tdRes['status']?.toString() == '1' &&
          tdRes['data'] != null) {
        final List<dynamic> allTd = tdRes['data']['all_test_drive'] ?? [];
        testDrives = allTd.length;
        final dynamic totalTd =
            tdRes['data']['total_test_drive'] ?? tdRes['data']['total_rows'];
        if (totalTd != null) {
          testDrives = int.tryParse(totalTd.toString()) ?? testDrives;
        } else {
          final totalPages =
              int.tryParse(tdRes['data']['total_page']?.toString() ?? '1') ?? 1;
          if (totalPages > 1) {
            testDrives = allTd.length * totalPages;
          }
        }
      }

      // Parse Wishlist
      final favRes = results[3];
      if (favRes != null && favRes['status'] == 1 && favRes['data'] != null) {
        wishlist =
            int.tryParse(favRes['data']['total_ads']?.toString() ?? '0') ?? 0;
      }

      if (mounted) {
        setState(() {
          _myAdsCount = myAds;
          _activeAdsCount = activeAds;
          _leadsCount = leads;
          _testDriveCount = testDrives;
          _wishlistCount = wishlist;
        });
      }
    } catch (e) {
      debugPrint("Error loading overview counts: $e");
    } finally {
      if (mounted) {
        setState(() {
          _fetchingOverviewCounts = false;
        });
      }
    }
  }

  Future<void> _pickAndCropImage(
    BuildContext context, {
    VoidCallback? onUploadSuccess,
  }) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final croppedFile = await ImageCropper().cropImage(
        sourcePath: image.path,
        compressFormat: ImageCompressFormat.png,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'crop_profile_picture'.t(
              fallback: 'Crop Profile Picture',
            ),
            toolbarColor: Colors.deepOrange,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'crop_profile_picture'.t(fallback: 'Crop Profile Picture'),
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (croppedFile == null) return;

      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Colors.orange),
        ),
      );

      final bytes = await File(croppedFile.path).readAsBytes();
      final base64String = base64Encode(bytes);

      final String pathLower = croppedFile.path.toLowerCase();
      String mimeType = 'image/png';
      if (pathLower.endsWith('.jpg') || pathLower.endsWith('.jpeg')) {
        mimeType = 'image/jpeg';
      }
      final String requestBase64 = 'data:$mimeType;base64,$base64String';

      final response = await _authUser.callApi(
        method: 'CUSTOM_POST',
        api: 'save_logo_member',
        extraQuery: {'member_id': _memberData?['member_id']?.toString() ?? '1'},
        data: {'member_logo': requestBase64},
        requireAuth: true,
      );

      if (!context.mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context); // Close loading dialog
      }

      if (response != null && response['status'].toString() == "1") {
        final newLogo = response['data']?['logo']?.toString();
        if (newLogo != null) {
          final prefs = await SharedPreferences.getInstance();
          final String? currentDataStr = prefs.getString("member_data");
          if (currentDataStr != null) {
            final Map<String, dynamic> currentData = jsonDecode(currentDataStr);
            currentData['logo'] = newLogo;
            await prefs.setString("member_data", jsonEncode(currentData));
          }
          await _loadProfileData();
          if (onUploadSuccess != null) {
            onUploadSuccess();
          }
          if (!context.mounted) return;
          _showTopToast(
            context,
            'profile_picture_updated'.t(
              fallback: 'Profile picture updated successfully!',
            ),
          );
        }
      } else {
        if (!context.mounted) return;
        _showTopToast(
          context,
          response?['message'] ??
              'failed_to_upload_profile_picture'.t(
                fallback: 'Failed to upload profile picture',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      _showTopToast(
        context,
        '${'error_updating_profile_picture'.t(fallback: 'Error updating profile picture:')} $e',
        isError: true,
      );
    }
  }

  Future<void> _saveProfileInfo(BuildContext context) async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty) {
      _showTopToast(
        context,
        'name_empty_error'.t(fallback: 'Name cannot be empty'),
        isError: true,
      );
      return;
    }
    if (phone.isEmpty) {
      _showTopToast(
        context,
        'mobile_empty_error'.t(fallback: 'Mobile number cannot be empty'),
        isError: true,
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: Colors.orange)),
    );

    try {
      final response = await _authUser.callApi(
        method: 'CUSTOM_POST',
        api: 'save_name_phone',
        extraQuery: {'member_id': _memberData?['member_id']?.toString() ?? '1'},
        data: {'name': name, 'phone': phone},
        requireAuth: true,
      );

      if (!context.mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context); // Close loading dialog
      }

      if (response != null && response['status'].toString() == "1") {
        final prefs = await SharedPreferences.getInstance();
        final String? currentDataStr = prefs.getString("member_data");
        if (currentDataStr != null) {
          final Map<String, dynamic> currentData = jsonDecode(currentDataStr);
          currentData['member_name'] = name;
          currentData['member_mobile'] = phone;
          await prefs.setString("member_data", jsonEncode(currentData));
        }
        await _loadProfileData();
        if (!context.mounted) return;
        if (Navigator.canPop(context)) {
          Navigator.pop(context); // Close bottom sheet
        }
        _showTopToast(
          context,
          'profile_updated_successfully'.t(
            fallback: 'Profile updated successfully!',
          ),
        );
      } else {
        if (!context.mounted) return;
        _showTopToast(
          context,
          response?['message'] ??
              'failed_to_update_profile'.t(
                fallback: 'Failed to update profile',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      _showTopToast(
        context,
        '${'error_updating_profile'.t(fallback: 'Error updating profile:')} $e',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF771217),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FB),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 25),
                      _buildSectionTitle('Quick Overview'),
                      const SizedBox(height: 15),
                      _buildQuickOverviewGrid(context),
                      const SizedBox(height: 0),
                      _buildSectionTitle('Account'),
                      const SizedBox(height: 10),
                      _buildListSection([
                        // {'icon': Icons.history, 'title': 'My Activity'},
                        // {
                        //   'icon': Icons.layers_outlined,
                        //   'title': 'Plans',
                        //   'onTap': () {
                        //     Navigator.push(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (context) => const PlansPage(),
                        //       ),
                        //     );
                        //   },
                        // },
                        {
                          'icon': Icons.notifications_none,
                          'title': 'Notification',
                          'onTap': () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationPage(),
                              ),
                            );
                          },
                        },
                        {
                          'icon': Icons.language_outlined,
                          'title': 'Language',
                          'subtitle': _selectedLanguage,
                          'onTap': () {
                            _showLanguageBottomSheet(context);
                          },
                        },
                      ]),
                      const SizedBox(height: 25),
                      _buildSectionTitle('More'),
                      const SizedBox(height: 10),
                      _buildListSection([
                        {
                          'icon': Icons.business_outlined,
                          'title': 'Become our Partner',
                          'onTap': () => _launchURL(
                            'https://car.bestclassifiedscript.com/partner',
                          ),
                        },
                        {
                          'icon': Icons.info_outline,
                          'title': 'About Us',
                          'onTap': () => _launchURL(
                            'https://car.bestclassifiedscript.com/about-us',
                          ),
                        },
                        {
                          'icon': Icons.shield_outlined,
                          'title': 'Privacy & Security',
                          'onTap': () => _launchURL(
                            'https://car.bestclassifiedscript.com/privacy-policy',
                          ),
                        },
                        {
                          'icon': Icons.help_outline,
                          'title': 'Help & Support',
                          'onTap': () => _launchURL(
                            'https://car.bestclassifiedscript.com/help',
                          ),
                        },
                      ]),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final name = _memberData?['member_name']?.toString() ?? 'John Doe';
    final mobileCode = _memberData?['member_mobile_code']?.toString() ?? '';
    final mobile = _memberData?['member_mobile']?.toString() ?? '9812345698';
    final email =
        _memberData?['member_email']?.toString() ?? 'info@example.com';
    String? logoUrl = _memberData?['logo']?.toString();
    if (logoUrl != null && logoUrl.isNotEmpty) {
      if (logoUrl.contains('localhost')) {
        final String siteBase = ApiConfig.baseUrl.replaceAll('/app/', '/');
        if (logoUrl.startsWith('https://localhost/car-classified-static/')) {
          logoUrl = logoUrl.replaceAll(
            'https://localhost/car-classified-static/',
            siteBase,
          );
        } else if (logoUrl.startsWith(
          'http://localhost/car-classified-static/',
        )) {
          logoUrl = logoUrl.replaceAll(
            'http://localhost/car-classified-static/',
            siteBase,
          );
        } else {
          final uri = Uri.parse(ApiConfig.baseUrl);
          logoUrl = logoUrl.replaceAll('localhost', uri.host);
        }
      }
    }

    final ImageProvider profileImage = (logoUrl != null && logoUrl.isNotEmpty)
        ? NetworkImage(logoUrl)
        : const AssetImage('assets/images/profile.png') as ImageProvider;

    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 5, 15, 30),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  const Text(
                    'Dc',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _handleLogout(context),
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.white, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      'log_out'.t(fallback: 'LOGOUT'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  image: DecorationImage(
                    image: profileImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone,
                          color: Colors.white70,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          mobileCode.isNotEmpty
                              ? '$mobileCode $mobile'
                              : mobile,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.email_outlined,
                          color: Colors.white70,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _showEditProfileBottomSheet(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirm = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => const SizedBox(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(
            opacity: animation,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: Colors.white,
              titlePadding: EdgeInsets.zero,
              contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4B2B).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Color(0xFFFF4B2B),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'global_logout'.t(fallback: 'Log Out?'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'global_logout_confirm_desc'.t(
                      fallback:
                          'Are you sure you want to log out of your account?',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'cancel'.t(fallback: 'Cancel'),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4B2B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'global_logout'.t(fallback: 'Log Out'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirm == true) {
      await userSession.clear();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  Widget _buildSectionTitle(String title) {
    final key = title.toLowerCase().replaceAll(' ', '_');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Text(
        key.t(fallback: title),
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildQuickOverviewGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.2,
        children: [
          _buildOverviewCard(
            Icons.list_alt_outlined,
            'my_ads'.t(fallback: 'My Ads'),
            _myAdsCount.toString(),
            _fetchingOverviewCounts
                ? 'active'.t(fallback: 'Active')
                : '${'active'.t(fallback: 'Active')} $_activeAdsCount',
            isLoading: _fetchingOverviewCounts,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyAdsPage()),
              );
              _fetchOverviewCounts();
            },
          ),
          _buildOverviewCard(
            Icons.people_outline,
            'leads'.t(fallback: 'Leads'),
            _leadsCount.toString(),
            'total_leads'.t(fallback: 'Total Leads'),
            isLoading: _fetchingOverviewCounts,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LeadsPage()),
              );
              _fetchOverviewCounts();
            },
          ),
          _buildOverviewCard(
            Icons.visibility_outlined,
            'test_drive'.t(fallback: 'Test Drive'),
            _testDriveCount.toString(),
            'requests'.t(fallback: 'Requests'),
            isLoading: _fetchingOverviewCounts,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TestDrivePage()),
              );
              _fetchOverviewCounts();
            },
          ),
          _buildOverviewCard(
            Icons.favorite_border,
            'wishlist'.t(fallback: 'Wishlist'),
            _wishlistCount.toString(),
            'cars'.t(fallback: 'Cars'),
            isLoading: _fetchingOverviewCounts,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WishlistPage()),
              );
              _fetchOverviewCounts();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    IconData icon,
    String title,
    String count,
    String subtitle, {
    bool isLoading = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: const Color(0xFF2D2F3A)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title.toLowerCase().replaceAll(' ', '_').t(fallback: title),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  isLoading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.0),
                          child: SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFFF5252),
                              ),
                            ),
                          ),
                        )
                      : Text(
                          count,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2D2F3A),
                          ),
                        ),
                  Text(
                    _resolveOverviewSubtitle(subtitle),
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.grey.shade400,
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

  Widget _buildListSection(List<Map<String, dynamic>> items) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              GestureDetector(
                onTap: item['onTap'] as VoidCallback?,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 15,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 22,
                        color: const Color(0xFF2D2F3A),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _resolveListTitleKey(
                                item['title'] as String,
                              ).t(fallback: item['title'] as String),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2D2F3A),
                              ),
                            ),
                            if (item['subtitle'] != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                item['title'] == 'Language'
                                    ? item['subtitle'] as String
                                    : (item['subtitle'] as String)
                                          .toLowerCase()
                                          .replaceAll(' ', '_')
                                          .t(
                                            fallback:
                                                item['subtitle'] as String,
                                          ),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade400,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
              if (index < items.length - 1)
                Divider(height: 1, color: Colors.grey.shade100, indent: 50),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showEditProfileBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          String? logoUrl = _memberData?['logo']?.toString();
          if (logoUrl != null && logoUrl.isNotEmpty) {
            if (logoUrl.contains('localhost')) {
              final String siteBase = ApiConfig.baseUrl.replaceAll(
                '/app/',
                '/',
              );
              if (logoUrl.startsWith(
                'https://localhost/car-classified-static/',
              )) {
                logoUrl = logoUrl.replaceAll(
                  'https://localhost/car-classified-static/',
                  siteBase,
                );
              } else if (logoUrl.startsWith(
                'http://localhost/car-classified-static/',
              )) {
                logoUrl = logoUrl.replaceAll(
                  'http://localhost/car-classified-static/',
                  siteBase,
                );
              } else {
                final uri = Uri.parse(ApiConfig.baseUrl);
                logoUrl = logoUrl.replaceAll('localhost', uri.host);
              }
            }
          }

          final ImageProvider profileImage =
              (logoUrl != null && logoUrl.isNotEmpty)
              ? NetworkImage(logoUrl)
              : const AssetImage('assets/images/profile.png') as ImageProvider;

          return Container(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 15),
                        Text(
                          'edit_profile'.t(fallback: 'Edit Profile'),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2D2F3A),
                          ),
                        ),
                        const SizedBox(height: 25),
                        GestureDetector(
                          onTap: () => _pickAndCropImage(
                            context,
                            onUploadSuccess: () {
                              setSheetState(() {});
                            },
                          ),
                          child: Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                    width: 3,
                                  ),
                                  image: DecorationImage(
                                    image: profileImage,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF5252),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        _buildEditField('Full Name', _nameController),
                        const SizedBox(height: 15),
                        _buildEditField(
                          'Email ID',
                          _emailController,
                          enabled: false,
                        ),
                        const SizedBox(height: 15),
                        _buildEditField('Mobile Number', _phoneController),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () => _saveProfileInfo(context),
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF5252), Color(0xFFFF6B00)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'save_changes'.t(fallback: 'Save Changes'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _fetchLanguages(StateSetter setSheetState) async {
    setSheetState(() {
      _isLoadingLanguages = true;
    });
    try {
      final response = await _authUser.callApi(
        method: 'GET',
        api: 'get_all_language',
        extraQuery: {'member_id': _memberData?['member_id']?.toString() ?? '1'},
        requireAuth: false,
      );
      if (response != null && response['status'].toString() == "1") {
        final List<dynamic> data = response['data'] ?? [];
        final List<Map<String, String>> loadedLangs = [];
        const Map<String, Map<String, String>> mapping = {
          'en': {'name': 'English', 'native': 'English'},
          'ar': {'name': 'Arabic', 'native': 'العربية'},
          'hi': {'name': 'Hindi', 'native': 'हिन्दी'},
          'es': {'name': 'Spanish', 'native': 'Español'},
          'fr': {'name': 'French', 'native': 'Français'},
        };
        for (var code in data) {
          final codeStr = code.toString().toLowerCase();
          if (mapping.containsKey(codeStr)) {
            loadedLangs.add({
              'code': codeStr,
              'name': mapping[codeStr]!['name']!,
              'native': mapping[codeStr]!['native']!,
            });
          } else {
            loadedLangs.add({
              'code': codeStr,
              'name': codeStr.toUpperCase(),
              'native': codeStr.toUpperCase(),
            });
          }
        }
        setSheetState(() {
          _availableLanguages = loadedLangs;
          _isLoadingLanguages = false;
        });
      } else {
        setSheetState(() {
          _isLoadingLanguages = false;
        });
      }
    } catch (e) {
      setSheetState(() {
        _isLoadingLanguages = false;
      });
    }
  }

  void _showLanguageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          if (_availableLanguages.isEmpty && !_isLoadingLanguages) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _fetchLanguages(setSheetState);
            });
          }

          return Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'select_lang'.t(fallback: 'Select Language'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
                const SizedBox(height: 20),
                Flexible(
                  child: _isLoadingLanguages
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.0),
                            child: CircularProgressIndicator(
                              color: Color(0xFFFF5252),
                            ),
                          ),
                        )
                      : _availableLanguages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 30.0),
                            child: Text(
                              'no_languages_available'.t(
                                fallback: 'No languages available',
                              ),
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: _availableLanguages.length,
                          separatorBuilder: (context, index) =>
                              Divider(height: 1, color: Colors.grey.shade100),
                          itemBuilder: (context, index) {
                            final lang = _availableLanguages[index];
                            final isSelected =
                                _selectedLanguage.toLowerCase() ==
                                lang['name']!.toLowerCase();
                            return InkWell(
                              onTap: () {
                                setSheetState(() {
                                  _selectedLanguage = lang['name']!;
                                });
                                setState(() {});
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lang['name']!,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? const Color(0xFFFF5252)
                                                : const Color(0xFF2D2F3A),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          lang['native']!,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade400,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: Color(0xFFFF5252),
                                        size: 22,
                                      )
                                    else
                                      Icon(
                                        Icons.circle_outlined,
                                        color: Colors.grey.shade300,
                                        size: 22,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _isApplyingLanguage
                      ? null
                      : () async {
                          setSheetState(() {
                            _isApplyingLanguage = true;
                          });

                          final selectedLangMap = _availableLanguages
                              .firstWhere(
                                (l) => l['name'] == _selectedLanguage,
                                orElse: () => {'code': 'en'},
                              );
                          final code = selectedLangMap['code']!;

                          try {
                            await TranslationService().changeLanguage(code);
                          } catch (e) {
                            debugPrint("Error changing language: $e");
                          }

                          if (context.mounted) {
                            setSheetState(() {
                              _isApplyingLanguage = false;
                            });
                            Navigator.pop(context); // Close bottom sheet
                            _showTopToast(
                              this.context,
                              '${'language_updated_to'.t(fallback: 'Language updated to')} $_selectedLanguage!',
                            );
                          }
                        },
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF5252), Color(0xFFFF6B00)],
                      ),
                    ),
                    child: Center(
                      child: _isApplyingLanguage
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'apply_language'.t(fallback: 'Apply Language'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showTopToast(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;
    late OverlayEntry overlayEntry;
    final animController = AnimationController(
      vsync: Navigator.of(context),
      duration: const Duration(milliseconds: 400),
    );
    final slideAnim =
        Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(
          CurvedAnimation(parent: animController, curve: Curves.easeOutCubic),
        );

    overlayEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(context).padding.top + 40,
        left: 15,
        right: 15,
        child: SlideTransition(
          position: slideAnim,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: isError
                    ? const Color(0xFFD32F2F)
                    : const Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    isError ? Icons.error_outline : Icons.check_circle_outline,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    animController.forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
      animController.reverse().then((_) {
        overlayEntry.remove();
        animController.dispose();
      });
    });
  }

  Widget _buildEditField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    final String resolvedKey = label == 'Full Name'
        ? 'name'
        : label == 'Email ID'
        ? 'email_addr'
        : label == 'Mobile Number'
        ? 'mobile'
        : label.toLowerCase().replaceAll(' ', '_');
    final String translatedLabel = resolvedKey.t(fallback: label);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          translatedLabel,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: enabled ? const Color(0xFFF8F9FB) : const Color(0xFFEFEFEF),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: enabled ? const Color(0xFF2D2F3A) : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  String _resolveOverviewSubtitle(String sub) {
    if (sub.startsWith('Active ')) {
      return '${'active'.t(fallback: 'Active')} ${sub.replaceAll('Active ', '')}';
    } else if (sub.startsWith('New ')) {
      return '${'new'.t(fallback: 'New')} ${sub.replaceAll('New ', '')}';
    } else if (sub == 'This Month') {
      return 'this_month'.t(fallback: 'This Month');
    } else if (sub == 'Cars') {
      return 'cars'.t(fallback: 'Cars');
    }
    return sub.toLowerCase().replaceAll(' ', '_').t(fallback: sub);
  }

  String _resolveListTitleKey(String title) {
    switch (title) {
      case 'My Activity':
        return 'my_activity';
      case 'Plans':
        return 'plans';
      case 'Notification':
        return 'notification';
      case 'Language':
        return 'select_lang';
      case 'Become our Partner':
        return 'become_our_partner';
      case 'About Us':
        return 'about_us';
      case 'Privacy & Security':
        return 'privacy_security';
      case 'Help & Support':
        return 'help_support';
      default:
        return title.toLowerCase().replaceAll(' ', '_');
    }
  }
}
