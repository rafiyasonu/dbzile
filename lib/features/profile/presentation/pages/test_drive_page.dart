import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/api_config.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dbzile/utils/translation_service.dart';

class TestDrivePage extends StatefulWidget {
  const TestDrivePage({super.key});

  @override
  State<TestDrivePage> createState() => _TestDrivePageState();
}

class _TestDrivePageState extends State<TestDrivePage> {
  final AuthUser _authUser = AuthUser();
  List<dynamic> _testDrives = [];
  bool _isLoading = true;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchTestDrives();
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
      _fetchMoreTestDrives();
    }
  }

  Future<void> _fetchTestDrives({bool reset = true}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _testDrives = [];
        _currentPage = 1;
        _totalPages = 1;
      });
    }

    try {
      if (!_authUser.isLoggedIn) {
        return;
      }

      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final response = await _authUser.callApi(
        method: 'GET',
        api: 'get_test_drive_list',
        extraQuery: {'member_id': memberId, 'page': _currentPage.toString()},
        requireAuth: true,
      );

      if (response != null && response['status']?.toString() == '1') {
        final data = response['data'] ?? {};
        final List<dynamic> requests = data['all_test_drive'] ?? [];
        _totalPages = int.tryParse(data['total_page']?.toString() ?? '1') ?? 1;

        if (mounted) {
          setState(() {
            if (reset) {
              _testDrives = requests;
            } else {
              _testDrives.addAll(requests);
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching test drives: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _fetchMoreTestDrives() async {
    if (_isLoadingMore) return;
    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });
    await _fetchTestDrives(reset: false);
  }

  Future<void> _updateStatus(String requestId, String status) async {
    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '';

      final response = await _authUser.callApi(
        method: 'POST',
        api: 'change_test_drive_status',
        data: {'id': requestId, 'status': status, 'member_id': memberId},
        extraQuery: {'member_id': memberId},
        requireAuth: true,
      );

      if (response != null && response['status']?.toString() == '1') {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message'] ?? 'Status updated successfully.',
            ),
            backgroundColor: Colors.green,
          ),
        );
        _fetchTestDrives(reset: true);
      } else {
        final errorMsg = response?['message'] ?? 'Failed to update status';
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  String _resolveImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.contains('localhost')) {
      try {
        final baseUri = Uri.parse(ApiConfig.baseUrl);
        final rawUri = Uri.parse(url);
        return rawUri
            .replace(
              scheme: baseUri.scheme,
              host: baseUri.host,
              port:
                  (baseUri.port == 80 ||
                      baseUri.port == 443 ||
                      baseUri.port == 0)
                  ? null
                  : baseUri.port,
            )
            .toString();
      } catch (e) {
        debugPrint("⚠️ URL parsing error: $e");
      }
    }
    return url;
  }

  Color _getStatusColor(String? statusText) {
    switch (statusText?.toLowerCase()) {
      case 'accepted':
      case 'approved':
      case 'completed':
        return const Color(0xFF4CAF50);
      case 'pending':
        return const Color(0xFFFF9800);
      case 'cancelled':
      case 'rejected':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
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
                            color: Colors.black.withOpacity(0.04),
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
                    'test_drives'.t(fallback: 'Test Drives'),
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

            // Test Drives List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFFF4B2B),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _fetchTestDrives(reset: true),
                      color: const Color(0xFFFF4B2B),
                      child: _testDrives.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.2,
                                ),
                                Center(
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 60,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'no_test_drive_requests_found'.t(fallback: 'No test drive requests found'),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                              ),
                              itemCount:
                                  _testDrives.length + (_isLoadingMore ? 1 : 0),
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                if (index == _testDrives.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 16.0,
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Color(0xFFFF4B2B),
                                            ),
                                      ),
                                    ),
                                  );
                                }

                                final request = _testDrives[index];
                                final imageUrl = _resolveImageUrl(
                                  request['project_image']?.toString(),
                                );
                                final statusVal =
                                    request['status']?.toString() ?? '0';
                                String statusText =
                                    request['status_text']?.toString() ??
                                    'pending'.t(fallback: 'Pending');
                                if (statusVal == '-1') {
                                  statusText = 'rejected'.t(fallback: 'Rejected');
                                } else if (statusVal == '1') {
                                  statusText = 'completed'.t(fallback: 'Completed');
                                } else if (statusVal == '0') {
                                  statusText = 'pending'.t(fallback: 'Pending');
                                }
                                final statusColor = _getStatusColor(statusVal == '-1' ? 'rejected' : statusVal == '1' ? 'completed' : 'pending');

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(12),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Car Image Container
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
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
                                                            Icons
                                                                .directions_car,
                                                            color: Colors.grey,
                                                          ),
                                                    )
                                                  : const Icon(
                                                      Icons
                                                          .directions_car_rounded,
                                                      color: Colors.grey,
                                                      size: 30,
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          // Title & Request Time
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  request['project_title']
                                                          ?.toString() ??
                                                      'no_title'.t(fallback: 'No Title'),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF2D2F3A),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  request['created_at']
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

                                      // Proposed Schedule Date & Time Slot
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF5F9FD),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFE1EDFA,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .calendar_month_outlined,
                                                    size: 14,
                                                    color: Color(0xFF2196F3),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      request['schedule_time_formatted']
                                                              ?.toString() ??
                                                          request['schedule_time']
                                                              ?.toString() ??
                                                          '',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Color(
                                                          0xFF2196F3,
                                                        ),
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Status Badge with Edit action
                                          PopupMenuButton<String>(
                                            color: Colors.white,
                                            offset: const Offset(0, 32),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            elevation: 4,
                                            onSelected: (String newStatus) {
                                              _updateStatus(
                                                request['id'].toString(),
                                                newStatus,
                                              );
                                            },
                                            itemBuilder: (BuildContext context) => [
                                              PopupMenuItem<String>(
                                                value: '0',
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.hourglass_empty,
                                                      size: 16,
                                                      color: Color(0xFFFF9800),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'pending'.t(fallback: 'Pending'),
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Color(
                                                          0xFF2D2F3A,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              PopupMenuItem<String>(
                                                value: '1',
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .check_circle_outline,
                                                      size: 16,
                                                      color: Color(0xFF4CAF50),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'completed'.t(fallback: 'Completed'),
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Color(
                                                          0xFF2D2F3A,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              PopupMenuItem<String>(
                                                value: '-1',
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.cancel_outlined,
                                                      size: 16,
                                                      color: Color(0xFFF44336),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'rejected'.t(fallback: 'Rejected'),
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Color(
                                                          0xFF2D2F3A,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: statusColor.withOpacity(
                                                  0.1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    statusText,
                                                    style: TextStyle(
                                                      color: statusColor,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    Icons.arrow_drop_down,
                                                    size: 18,
                                                    color: statusColor,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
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
                                            request['fullname']?.toString() ??
                                                '',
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
                                                  request['phone']
                                                      ?.toString() ??
                                                  '';
                                              if (phone.isNotEmpty) {
                                                final Uri launchUri = Uri(
                                                  scheme: 'tel',
                                                  path: phone,
                                                );
                                                try {
                                                  await launchUrl(launchUri);
                                                } catch (e) {
                                                  debugPrint(
                                                    'Error launching tel: $e',
                                                  );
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
                                                  request['phone']
                                                          ?.toString() ??
                                                      '',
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
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
