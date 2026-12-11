import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/features/chat/presentation/pages/chat_details_page.dart';
import 'package:dbzile/features/car/presentation/pages/car_details_page.dart';
import 'package:dbzile/utils/translation_service.dart';

class NotificationModel {
  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String category;
  bool isRead;
  final String? projectId;
  final String? conversationId;
  final String? chatroomId;
  final String? url;
  final String? senderName;
  final String? senderLogo;

  NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.category,
    this.isRead = false,
    this.projectId,
    this.conversationId,
    this.chatroomId,
    this.url,
    this.senderName,
    this.senderLogo,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final notificationMessage = json['notification_message'] ?? '';
    final senderName = json['sender_name'] ?? 'system'.t(fallback: 'System');
    final messageText = json['message_text'] ?? '';
    final isReadVal = int.tryParse(json['is_read']?.toString() ?? '') == 1;

    IconData icon = Icons.notifications_rounded;
    Color iconColor = const Color(0xFFFF4B2B);
    Color iconBgColor = const Color(0xFFFFEBEE);
    String category = 'System';

    if (notificationMessage.toString().contains('NEW_MESSAGE')) {
      icon = Icons.chat_bubble_rounded;
      iconColor = const Color(0xFF2196F3);
      iconBgColor = const Color(0xFFE3F2FD);
      category = 'System';
    } else if (notificationMessage.toString().contains('NEW_CONTACT')) {
      icon = Icons.contact_mail_rounded;
      iconColor = const Color(0xFF4CAF50);
      iconBgColor = const Color(0xFFE8F5E9);
      category = 'System';
    } else if (notificationMessage.toString().contains('OFFER') ||
        messageText.toString().toLowerCase().contains('offer') ||
        messageText.toString().toLowerCase().contains('discount')) {
      icon = Icons.local_offer_rounded;
      iconColor = const Color(0xFFFF8008);
      iconBgColor = const Color(0xFFFFF3E0);
      category = 'Offers';
    }

    final regDateStr = json['reg_date'] ?? '';
    DateTime timestamp;
    if (regDateStr.isNotEmpty) {
      timestamp = DateTime.tryParse(regDateStr) ?? DateTime.now();
    } else {
      timestamp = DateTime.now();
    }

    String title = '';
    String description = '';

    if (notificationMessage.toString().contains('NEW_MESSAGE')) {
      title = 'new_message'.t(fallback: 'New Message');
      description = '$senderName: $messageText';
    } else if (notificationMessage.toString().contains('NEW_CONTACT')) {
      title = 'new_inquiry'.t(fallback: 'New Inquiry');
      description = '$senderName: $messageText';
    } else {
      title = messageText.isNotEmpty ? messageText : 'notification'.t(fallback: 'Notification');
      description = '${'notification_from'.t(fallback: 'Notification from')} $senderName';
    }

    return NotificationModel(
      id: json['notification_id']?.toString() ?? UniqueKey().toString(),
      title: title,
      description: description,
      timestamp: timestamp,
      icon: icon,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      category: category,
      isRead: isReadVal,
      projectId: json['project_id']?.toString(),
      conversationId: json['conversation_id']?.toString(),
      chatroomId: json['chatroom_id']?.toString(),
      url: json['url']?.toString(),
      senderName: senderName,
      senderLogo: json['sender_logo']?.toString(),
    );
  }
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final AuthUser _authUser = AuthUser();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  // String _selectedCategory = 'All';
  // final List<String> _categories = ['All', 'Offers', 'Alerts', 'System'];

  @override
  void initState() {
    super.initState();
    _fetchNotifications(reset: true);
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
        !_isLoadingMore &&
        _currentPage < _totalPages) {
      _loadMoreNotifications();
    }
  }

  Future<void> _fetchNotifications({bool reset = true}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _currentPage = 1;
        _totalPages = 1;
        _notifications = [];
      });
    }

    try {
      if (!_authUser.isLoggedIn) {
        setState(() {
          _errorMessage = 'please_login_view_notifications'.t(fallback: 'Please login to view notifications');
          _isLoading = false;
        });
        return;
      }

      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final response = await _authUser.callApi(
        method: 'GET',
        api: 'get_notification_list',
        extraQuery: {'member_id': memberId, 'page': _currentPage.toString()},
        requireAuth: true,
      );

      if (response != null && response['status']?.toString() == '1') {
        final data = response['data'] ?? {};
        final List<dynamic> allNotificationJson =
            data['all_notification'] ?? [];
        _totalPages = data['total_page'] ?? 1;

        final List<NotificationModel> newNotifications = allNotificationJson
            .map((json) => NotificationModel.fromJson(json))
            .toList();

        setState(() {
          if (reset) {
            _notifications = newNotifications;
          } else {
            _notifications.addAll(newNotifications);
          }
          _isLoading = false;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response?['message'] ?? 'failed_to_load_notifications'.t(fallback: 'Failed to load notifications');
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = '${'error'.t(fallback: 'Error')}: $e';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMoreNotifications() async {
    if (_currentPage < _totalPages) {
      setState(() {
        _isLoadingMore = true;
        _currentPage++;
      });
      await _fetchNotifications(reset: false);
    }
  }

  List<NotificationModel> get _filteredNotifications {
    return _notifications;
  }

  Future<void> _markAllAsRead() async {
    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final response = await _authUser.callApi(
        method: 'POST',
        api: 'mark_notification_read',
        data: {'member_id': memberId},
        requireAuth: true,
      );

      if (response != null && response['status']?.toString() == '1') {
        if (!mounted) return;
        setState(() {
          for (var notification in _notifications) {
            notification.isRead = true;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('all_notifications_marked_as_read'.t(fallback: 'All notifications marked as read')),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error marking notifications as read: $e");
    }
  }

  Future<void> _markSingleAsRead(String notificationId) async {
    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';
      await _authUser.callApi(
        method: 'POST',
        api: 'mark_notification_read',
        data: {'member_id': memberId, 'notification_id': notificationId},
        requireAuth: true,
      );
    } catch (e) {
      debugPrint("Error marking notification read: $e");
    }
  }

  // void _deleteNotification(String id) {
  //   setState(() {
  //     _notifications.removeWhere((n) => n.id == id);
  //   });
  // }

  // void _clearAllNotifications() {
  //   setState(() {
  //     _notifications.clear();
  //   });
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('All notifications cleared'),
  //       backgroundColor: Colors.redAccent,
  //       behavior: SnackBarBehavior.floating,
  //     ),
  //   );
  // }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}${'m_ago'.t(fallback: 'm ago')}';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}${'h_ago'.t(fallback: 'h ago')}';
    } else {
      return '${difference.inDays}${'d_ago'.t(fallback: 'd ago')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _notifications.any((n) => !n.isRead);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF0F0F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 20,
              ),
            ),
          ),
        ),
        title: Text(
          'notifications'.t(fallback: 'Notifications'),
          style: const TextStyle(
            color: Color(0xFF2D2F3A),
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        actions: [
          if (_notifications.isNotEmpty && hasUnread)
            IconButton(
              icon: const Icon(
                Icons.done_all_rounded,
                color: Color(0xFFFF4B2B),
              ),
              tooltip: 'mark_all_as_read'.t(fallback: 'Mark all as read'),
              onPressed: _markAllAsRead,
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter Categories Bar (Commented out for now)
          // Container(
          //   color: Colors.white,
          //   padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
          //   child: SingleChildScrollView(
          //     scrollDirection: Axis.horizontal,
          //     physics: const BouncingScrollPhysics(),
          //     child: Row(
          //       children: _categories.map((category) {
          //         final isSelected = _selectedCategory == category;
          //         return Padding(
          //           padding: const EdgeInsets.only(right: 8.0),
          //           child: ChoiceChip(
          //             label: Text(
          //               category,
          //               style: TextStyle(
          //                 color: isSelected ? Colors.white : const Color(0xFF2D2F3A),
          //                 fontWeight: FontWeight.bold,
          //                 fontSize: 13,
          //               ),
          //             ),
          //             selected: isSelected,
          //             selectedColor: const Color(0xFFFF4B2B),
          //             backgroundColor: const Color(0xFFF5F5F5),
          //             checkmarkColor: Colors.white,
          //             shape: RoundedRectangleBorder(
          //               borderRadius: BorderRadius.circular(20),
          //               side: BorderSide(
          //                 color: isSelected ? Colors.transparent : Colors.grey.shade200,
          //               ),
          //             ),
          //             onSelected: (selected) {
          //               if (selected) {
          //                 setState(() {
          //                   _selectedCategory = category;
          //                 });
          //               }
          //             },
          //           ),
          //         );
          //       }).toList(),
          //     ),
          //   ),
          // ),

          // Notifications List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFFF4B2B),
                      ),
                    ),
                  )
                : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 50,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _fetchNotifications(reset: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF4B2B),
                            ),
                            child: Text(
                              'retry'.t(fallback: 'Retry'),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () => _fetchNotifications(reset: true),
                    color: const Color(0xFFFF4B2B),
                    child: _filteredNotifications.isEmpty
                        ? ListView(
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.2,
                              ),
                              _buildEmptyState(),
                            ],
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 15,
                            ),
                            itemCount:
                                _filteredNotifications.length +
                                (_isLoadingMore ? 1 : 0),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              if (index == _filteredNotifications.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16.0),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFFFF4B2B),
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final notification =
                                  _filteredNotifications[index];
                              return _buildNotificationCard(notification);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : const Color(0xFFFFFAF9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: notification.isRead
              ? Colors.grey.shade100
              : const Color(0xFFFFE5E0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () {
            setState(() {
              notification.isRead = true;
            });
            _markSingleAsRead(notification.id);

            // Navigate based on type
            if (notification.chatroomId != null &&
                notification.chatroomId!.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatDetailsPage(
                    name: notification.senderName ?? 'Chat',
                    imageUrl: notification.senderLogo ?? '',
                    chatroomId: notification.chatroomId!,
                    projectTitle: notification.title,
                    projectId: notification.projectId ?? '',
                  ),
                ),
              );
            } else if (notification.projectId != null &&
                notification.projectId!.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      CarDetailsPage(adId: notification.projectId!),
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: notification.iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    notification.icon,
                    color: notification.iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 15),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                color: const Color(0xFF2D2F3A),
                                fontWeight: notification.isRead
                                    ? FontWeight.bold
                                    : FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(left: 8),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF4B2B),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.description,
                        style: TextStyle(
                          color: notification.isRead
                              ? Colors.grey.shade600
                              : const Color(0xFF5A5C66),
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: notification.isRead
                              ? FontWeight.normal
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatTimestamp(notification.timestamp),
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (!notification.isRead)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  notification.isRead = true;
                                });
                                _markSingleAsRead(notification.id);
                              },
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 14,
                                    color: Color(0xFFFF4B2B),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'mark_as_read'.t(fallback: 'Mark as read'),
                                    style: const TextStyle(
                                      color: Color(0xFFFF4B2B),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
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
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.notifications_off_rounded,
                color: Color(0xFFFF4B2B),
                size: 60,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'no_notifications_yet'.t(fallback: 'No Notifications Yet'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D2F3A),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'no_notifications_desc'.t(fallback: 'We will let you know when something exciting or important happens!'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
