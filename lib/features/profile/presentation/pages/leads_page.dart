import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/api_config.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dbzile/utils/translation_service.dart';

class LeadsPage extends StatefulWidget {
  final String? projectId;
  const LeadsPage({super.key, this.projectId});

  @override
  State<LeadsPage> createState() => _LeadsPageState();
}

class _LeadsPageState extends State<LeadsPage> {
  final AuthUser _authUser = AuthUser();
  List<dynamic> _leads = [];
  bool _isLoading = true;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchLeads();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _currentPage < _totalPages) {
      _fetchMoreLeads();
    }
  }

  Future<void> _fetchLeads() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final response = await _authUser.callApi(
        method: 'POST',
        api: 'get_lead_list',
        extraQuery: {
          'member_id': memberId,
          if (widget.projectId != null) 'project_id': widget.projectId!,
          'page': '1',
        },
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        final data = response['data'];
        if (mounted) {
          setState(() {
            _leads = data['all_lead'] ?? [];
            _currentPage =
                int.tryParse(data['current_page']?.toString() ?? '1') ?? 1;
            _totalPages =
                int.tryParse(data['total_page']?.toString() ?? '1') ?? 1;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching leads: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchMoreLeads() async {
    if (!mounted) return;
    setState(() {
      _isLoadingMore = true;
    });

    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';
      final nextPage = _currentPage + 1;

      final response = await _authUser.callApi(
        method: 'POST',
        api: 'get_lead_list',
        extraQuery: {
          'member_id': memberId,
          if (widget.projectId != null) 'project_id': widget.projectId!,
          'page': nextPage.toString(),
        },
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        final data = response['data'];
        if (mounted) {
          setState(() {
            final newLeads = data['all_lead'] ?? [];
            _leads.addAll(newLeads);
            _currentPage = nextPage;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching more leads: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 15.0,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF2D2F3A),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    'leads'.t(fallback: 'Leads'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Leads List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.orange),
                    )
                  : _leads.isEmpty
                  ? Center(
                      child: Text(
                        'no_leads_found'.t(fallback: 'No leads found'),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      itemCount: _leads.length + (_isLoadingMore ? 1 : 0),
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        if (index == _leads.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.orange,
                              ),
                            ),
                          );
                        }

                        final lead = _leads[index];
                        String imageUrl =
                            lead['project_image']?.toString() ?? '';
                        if (imageUrl.contains('localhost')) {
                          final String siteBase = ApiConfig.baseUrl.replaceAll(
                            '/app/',
                            '/',
                          );
                          if (imageUrl.startsWith(
                            'https://localhost/car-classified-static/',
                          )) {
                            imageUrl = imageUrl.replaceAll(
                              'https://localhost/car-classified-static/',
                              siteBase,
                            );
                          } else if (imageUrl.startsWith(
                            'http://localhost/car-classified-static/',
                          )) {
                            imageUrl = imageUrl.replaceAll(
                              'http://localhost/car-classified-static/',
                              siteBase,
                            );
                          } else {
                            final uri = Uri.parse(ApiConfig.baseUrl);
                            imageUrl = imageUrl.replaceAll(
                              'localhost',
                              uri.host,
                            );
                          }
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Car Image Container
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 80,
                                      height: 60,
                                      color: const Color(0xFFF7F7F7),
                                      child: imageUrl.isNotEmpty
                                          ? Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => const Icon(
                                                    Icons.directions_car,
                                                    color: Colors.grey,
                                                  ),
                                            )
                                          : const Icon(
                                              Icons.directions_car_rounded,
                                              color: Colors.grey,
                                              size: 30,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Title & time
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lead['project_title']?.toString() ??
                                              'no_title'.t(
                                                fallback: 'No Title',
                                              ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF2D2F3A),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          lead['posted_time']?.toString() ??
                                              lead['created_date']
                                                  ?.toString() ??
                                              '',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(
                                height: 1,
                                color: Color(0xFFF2F2F2),
                              ),
                              const SizedBox(height: 12),
                              // Buyer Info
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline,
                                    size: 14,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    lead['name']?.toString() ?? '',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D2F3A),
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () async {
                                      final phone =
                                          lead['phone']?.toString() ?? '';
                                      if (phone.isNotEmpty) {
                                        final Uri launchUri = Uri(
                                          scheme: 'tel',
                                          path: phone,
                                        );
                                        try {
                                          await launchUrl(launchUri);
                                        } catch (e) {
                                          debugPrint('Error launching tel: $e');
                                        }
                                      }
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.phone_outlined,
                                          size: 14,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          lead['phone']?.toString() ?? '',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.email_outlined,
                                    size: 14,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    lead['email']?.toString() ?? '',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              if (lead['message'] != null &&
                                  lead['message'].toString().isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8F9FB),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    lead['message'].toString(),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                      color: Color(0xFF2D2F3A),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
