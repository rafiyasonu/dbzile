import 'package:flutter/material.dart';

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
  });
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final List<NotificationModel> _notifications = [
    NotificationModel(
      id: '1',
      title: 'Special Discount on SUV Cars!',
      description: 'Get up to 15% off on Renault Duster and other selected SUVs this week. Don\'t miss out!',
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      icon: Icons.local_offer_rounded,
      iconColor: const Color(0xFFFF8008),
      iconBgColor: const Color(0xFFFFF3E0),
      category: 'Offers',
      isRead: false,
    ),
    NotificationModel(
      id: '2',
      title: 'Price Drop Alert',
      description: 'The price for the Maruti Suzuki Swift you saved has dropped by ₹25,000!',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      icon: Icons.trending_down_rounded,
      iconColor: const Color(0xFFFF4B2B),
      iconBgColor: const Color(0xFFFFEBEE),
      category: 'Alerts',
      isRead: false,
    ),
    NotificationModel(
      id: '3',
      title: 'Booking Confirmed',
      description: 'Your test drive booking for Hyundai Creta on June 12 at 10:00 AM has been confirmed by the seller.',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      icon: Icons.directions_car_rounded,
      iconColor: const Color(0xFF4CAF50),
      iconBgColor: const Color(0xFFE8F5E9),
      category: 'System',
      isRead: true,
    ),
    NotificationModel(
      id: '4',
      title: 'New Message from Seller',
      description: 'Amit Sharma replied to your inquiry about the Honda City: "Hi, yes, the car is available for inspection..."',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      icon: Icons.chat_bubble_rounded,
      iconColor: const Color(0xFF2196F3),
      iconBgColor: const Color(0xFFE3F2FD),
      category: 'System',
      isRead: true,
    ),
    NotificationModel(
      id: '5',
      title: 'Verify Your Email Address',
      description: 'Please complete your account verification to start posting ads and contacting premium sellers.',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      icon: Icons.security_rounded,
      iconColor: const Color(0xFF9C27B0),
      iconBgColor: const Color(0xFFF3E5F5),
      category: 'Alerts',
      isRead: true,
    ),
  ];

  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Offers', 'Alerts', 'System'];

  List<NotificationModel> get _filteredNotifications {
    if (_selectedCategory == 'All') {
      return _notifications;
    }
    return _notifications.where((n) => n.category == _selectedCategory).toList();
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification.isRead = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _deleteNotification(String id) {
    setState(() {
      _notifications.removeWhere((n) => n.id == id);
    });
  }

  void _clearAllNotifications() {
    setState(() {
      _notifications.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications cleared'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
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
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Color(0xFF2D2F3A),
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        actions: [
          if (_notifications.isNotEmpty) ...[
            if (hasUnread)
              IconButton(
                icon: const Icon(Icons.done_all_rounded, color: Color(0xFFFF4B2B)),
                tooltip: 'Mark all as read',
                onPressed: _markAllAsRead,
              ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: Colors.grey),
              tooltip: 'Clear all',
              onPressed: _clearAllNotifications,
            ),
          ]
        ],
      ),
      body: Column(
        children: [
          // Filter Categories Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        category,
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF2D2F3A),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFFFF4B2B),
                      backgroundColor: const Color(0xFFF5F5F5),
                      checkmarkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? Colors.transparent : Colors.grey.shade200,
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Notifications List
          Expanded(
            child: _filteredNotifications.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                    itemCount: _filteredNotifications.length,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final notification = _filteredNotifications[index];
                      return Dismissible(
                        key: Key(notification.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20.0),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.delete_forever,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        onDismissed: (direction) {
                          _deleteNotification(notification.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Notification deleted'),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () {
                                  setState(() {
                                    _notifications.insert(index, notification);
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        child: _buildNotificationCard(notification),
                      );
                    },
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
            // Handle notification tap actions here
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
                      Text(
                        _formatTimestamp(notification.timestamp),
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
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
            const Text(
              'No Notifications Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D2F3A),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'We will let you know when something exciting or important happens!',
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
