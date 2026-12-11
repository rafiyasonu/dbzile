import 'dart:async';
import 'package:flutter/material.dart';
import 'chat_details_page.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/api_config.dart';
import '../../../car/presentation/pages/car_details_page.dart';
import '../../data/pusher_service.dart';
import 'package:dbzile/utils/translation_service.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  final AuthUser _authUser = AuthUser();
  List<dynamic> _conversations = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _memberId = '1';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  final Set<String> _subscribedChatrooms = {};

  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchConversations();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    
    final PusherService pusherService = PusherService();
    for (var id in _subscribedChatrooms) {
      pusherService.unsubscribeFromChannel(id, _onPusherMessageReceived);
    }
    _subscribedChatrooms.clear();
    
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMoreConversations();
      }
    }
  }

  Future<void> _loadMoreConversations() async {
    if (_currentPage < _totalPages) {
      _currentPage++;
      await _fetchConversations(isLoadMore: true);
    }
  }

  Future<void> _fetchConversations({bool isLoadMore = false}) async {
    if (!mounted) return;
    if (isLoadMore) {
      setState(() {
        _isLoadingMore = true;
      });
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _currentPage = 1;
        _hasMore = true;
      });
    }

    try {
      if (_authUser.isLoggedIn) {
        final memberData = await _authUser.getMemberData();
        if (memberData != null && memberData['member_id'] != null) {
          _memberId = memberData['member_id'].toString();
        }
      }

      final response = await _authUser.callApi(
        method: 'GET',
        api: 'get_conversation_group',
        extraQuery: {
          'member_id': _memberId,
          'page': _currentPage.toString(),
          if (_searchQuery.trim().length > 2) 'term': _searchQuery.trim(),
        },
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == '1') {
        final data = response['data'];
        final List<dynamic> conversations = data['all_conversation'] ?? [];
        _totalPages = data['total_page'] ?? 1;
        setState(() {
          if (isLoadMore) {
            _conversations.addAll(conversations);
          } else {
            _conversations = conversations;
          }
          _isLoading = false;
          _isLoadingMore = false;
          _hasMore = _currentPage < _totalPages;
        });
        _updatePusherSubscriptions();
      } else {
        setState(() {
          _errorMessage =
              response?['message'] ?? 'failed_to_load_conversations'.t(fallback: 'Failed to load conversations');
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _updatePusherSubscriptions() {
    final PusherService pusherService = PusherService();
    final currentChatroomIds = _conversations
        .map((conv) => conv['chatroom_id']?.toString())
        .whereType<String>()
        .toSet();

    final toUnsubscribe = _subscribedChatrooms.difference(currentChatroomIds);
    for (var id in toUnsubscribe) {
      pusherService.unsubscribeFromChannel(id, _onPusherMessageReceived);
    }
    _subscribedChatrooms.removeAll(toUnsubscribe);

    final toSubscribe = currentChatroomIds.difference(_subscribedChatrooms);
    for (var id in toSubscribe) {
      pusherService.subscribeToChannel(id, _onPusherMessageReceived);
      _subscribedChatrooms.add(id);
    }
  }

  void _onPusherMessageReceived(dynamic payload) {
    if (payload == null) return;
    debugPrint("Received message via Pusher in ChatListPage: $payload");

    final String? roomid = payload['roomid']?.toString();
    if (roomid == null) return;

    if (mounted) {
      setState(() {
        final index = _conversations.indexWhere(
          (conv) => conv['chatroom_id']?.toString() == roomid,
        );

        if (index != -1) {
          final conversation = Map<String, dynamic>.from(_conversations[index]);
          conversation['last_message'] = {
            'message_id': payload['message_id']?.toString(),
            'message': payload['message'] ?? '',
            'sending_date': payload['created_datetime'] ?? '',
            'is_read': '0',
          };
          _conversations.removeAt(index);
          _conversations.insert(0, conversation);
        } else {
          _fetchConversations();
        }
      });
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
        debugPrint("⚠️ URL parsing error for $url: $e");
      }
    }
    return url;
  }

  List<dynamic> get _filteredConversations {
    return _conversations;
    /*
    if (_searchQuery.trim().isEmpty) {
      return _conversations;
    }
    return _conversations.where((conv) {
      final projectTitle = (conv['project_title'] ?? '')
          .toString()
          .toLowerCase();
      final users = conv['users'] as List? ?? [];
      final hasMatchingUser = users.any((u) {
        final name = (u['member_name'] ?? '').toString().toLowerCase();
        return name.contains(_searchQuery.toLowerCase());
      });
      final lastMessageData = conv['last_message'] as Map<String, dynamic>?;
      final lastMessage = (lastMessageData?['message'] ?? '')
          .toString()
          .toLowerCase();
      return projectTitle.contains(_searchQuery.toLowerCase()) ||
          hasMatchingUser ||
          lastMessage.contains(_searchQuery.toLowerCase());
    }).toList();
    */
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildSearchBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchConversations,
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _conversations.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
        ),
      );
    }

    if (_errorMessage != null && _conversations.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          Center(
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
                  style: const TextStyle(color: Colors.grey, fontSize: 15),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _fetchConversations,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF4B2B),
                    foregroundColor: Colors.white,
                  ),
                  child: Text('retry'.t(fallback: 'Retry')),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final list = _filteredConversations;
    if (list.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          Center(
            child: Column(
              children: [
                const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 50,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  'no_conversations_found'.t(fallback: 'No conversations found'),
                  style: const TextStyle(color: Colors.grey, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 15),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: list.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == list.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
              ),
            ),
          );
        }
        final conv = list[index];
        final chatwith = conv['chatwith']?.toString() ?? '';
        final usersList = conv['users'] as List? ?? [];

        // Find the other participant in the chat
        final otherUser = usersList.firstWhere(
          (u) => u['member_id']?.toString() == chatwith,
          orElse: () => usersList.firstWhere(
            (u) => u['member_id']?.toString() != _memberId,
            orElse: () => usersList.isNotEmpty ? usersList.first : {},
          ),
        );

        final name = otherUser['member_name'] ?? 'Unknown';
        final logoUrl = _resolveImageUrl(otherUser['logo']);
        final lastMessageData = conv['last_message'] is Map
            ? conv['last_message'] as Map
            : null;
        final message = lastMessageData?['message'] ?? '';
        final timeStr = lastMessageData?['sending_date'] ?? '';

        // Formats "yyyy-MM-dd HH:mm:ss" to relative time or simpler display
        String displayTime = '';
        if (timeStr.isNotEmpty) {
          try {
            final dt = DateTime.parse(timeStr);
            final diff = DateTime.now().difference(dt);
            if (diff.inMinutes < 60) {
              displayTime = diff.inMinutes <= 0
                  ? 'just_now'.t(fallback: 'Just Now')
                  : '${diff.inMinutes}${'m_ago'.t(fallback: 'm ago')}';
            } else if (diff.inHours < 24) {
              displayTime = '${diff.inHours}${'h_ago'.t(fallback: 'h ago')}';
            } else {
              displayTime = '${diff.inDays}${'d_ago'.t(fallback: 'd ago')}';
            }
          } catch (_) {
            displayTime = timeStr;
          }
        }

        return _buildChatItem(
          context,
          name: name,
          message: message,
          projectTitle: conv['project_title']?.toString() ?? '',
          projectId: conv['project_id']?.toString() ?? '',
          time: displayTime,
          unreadCount: 0, // Mock or retrieve unread count if available in API
          imageUrl: logoUrl,
          chatroomId: conv['chatroom_id']?.toString() ?? '',
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 22),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 240, 240, 240),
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
            'chats'.t(fallback: 'Chats'),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2F3A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 240, 240, 240),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (val) {
            setState(() {
              _searchQuery = val;
            });
            _debounceTimer?.cancel();
            _debounceTimer = Timer(const Duration(milliseconds: 500), () {
              final query = _searchQuery.trim();
              if (query.length > 2 || query.isEmpty) {
                _fetchConversations();
              }
            });
          },
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 24),
            hintText: 'search_here'.t(fallback: 'Search here'),
            border: InputBorder.none,
            hintStyle: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildChatItem(
    BuildContext context, {
    required String name,
    required String message,
    required String projectTitle,
    required String projectId,
    required String time,
    required int unreadCount,
    required String imageUrl,
    required String chatroomId,
    bool isMoreThanNine = false,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailsPage(
              name: name,
              imageUrl: imageUrl,
              chatroomId: chatroomId,
              projectTitle: projectTitle,
              projectId: projectId,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF0F0F0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: imageUrl.startsWith('http')
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.person, color: Colors.grey),
                      )
                    : Image.asset(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.person, color: Colors.grey),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                  if (projectTitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      projectTitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontWeight: FontWeight.w400,
                        // decoration: TextDecoration.underline,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    message.isNotEmpty ? message : 'no_messages_yet'.t(fallback: 'No messages yet'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      isMoreThanNine ? '9+' : unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
