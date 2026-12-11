import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/core/api_config.dart';
import '../../../car/presentation/pages/car_details_page.dart';
import '../../data/pusher_service.dart';
import 'package:dbzile/utils/translation_service.dart';

class ChatDetailsPage extends StatefulWidget {
  final String name;
  final String imageUrl;
  final String chatroomId;
  final String projectTitle;
  final String projectId;

  const ChatDetailsPage({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.chatroomId,
    required this.projectTitle,
    required this.projectId,
  });

  @override
  State<ChatDetailsPage> createState() => _ChatDetailsPageState();
}

class _ChatDetailsPageState extends State<ChatDetailsPage> {
  final AuthUser _authUser = AuthUser();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _messages = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _memberId = '1';
  final PusherService _pusherService = PusherService();

  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _subscribeToPusher();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _pusherService.unsubscribeFromChannel(
      widget.chatroomId,
      _onPusherMessageReceived,
    );
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _currentPage < _totalPages) {
      _loadMoreMessages();
    }
  }

  Future<void> _loadMoreMessages() async {
    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });
    await _fetchMessages(reset: false, showLoading: false);
  }

  void _subscribeToPusher() {
    _pusherService.subscribeToChannel(
      widget.chatroomId,
      _onPusherMessageReceived,
    );
  }

  void _onPusherMessageReceived(dynamic payload) {
    if (payload == null) return;
    debugPrint("Received message via Pusher in ChatDetailsPage: $payload");

    final String? messageId = payload['message_id']?.toString();
    if (messageId == null) return;

    // Prevent duplicates
    final bool alreadyExists = _messages.any(
      (msg) => msg['message_id']?.toString() == messageId,
    );
    if (alreadyExists) return;

    final newMessage = {
      'message_id': messageId,
      'message': payload['message'] ?? '',
      'is_file': payload['type'] == 'ATTACHMENT' ? '1' : null,
      'sender_id': payload['senderid']?.toString(),
      'sending_date':
          payload['created_datetime'] ??
          DateTime.now().toString().substring(0, 19),
      'is_read': '0',
      'type': payload['type'] ?? 'TEXT',
      'sender_profile': {
        'member_name': payload['sender_profile']?['name'] ?? 'Unknown',
        'logo': payload['sender_profile']?['avatar'] ?? '',
      },
    };

    if (mounted) {
      setState(() {
        _messages.insert(0, newMessage);
      });
    }
  }

  Future<void> _fetchMessages({
    bool reset = true,
    bool showLoading = true,
  }) async {
    if (reset) {
      setState(() {
        _isLoading = showLoading;
        _errorMessage = null;
        _currentPage = 1;
        _totalPages = 1;
        _messages = [];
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
        api: 'get_message_list',
        extraQuery: {
          'member_id': _memberId,
          'chatroom': widget.chatroomId,
          'page': _currentPage.toString(),
        },
        requireAuth: false,
      );

      if (!mounted) return;

      if (response != null && response['status'].toString() == '1') {
        final data = response['data'];
        final List<dynamic> messagesList = data['all_mesages'] ?? [];
        _totalPages = data['total_page'] ?? 1;

        setState(() {
          if (reset) {
            _messages = messagesList;
          } else {
            _messages.addAll(messagesList);
          }
          _isLoading = false;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response?['message'] ??
              'failed_to_load_messages'.t(fallback: 'Failed to load messages');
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

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    // Optimistically insert user's message at the start (index 0) of the list
    // (since list is rendered newest-first at bottom using reverse: true)
    final tempMsgId = DateTime.now().millisecondsSinceEpoch.toString();
    final tempMessage = {
      'message_id': tempMsgId,
      'message': text,
      'is_file': null,
      'sender_id': _memberId,
      'sending_date': DateTime.now().toString().substring(0, 19),
      'is_read': '0',
      'type': 'TEXT',
      'sender_profile': {'member_name': 'Me', 'logo': ''},
    };

    setState(() {
      _messages.insert(0, tempMessage);
    });

    try {
      final response = await _authUser.callApi(
        method: 'POST',
        api: 'sendmessage',
        data: {
          'channel_id': widget.chatroomId,
          'senderid': _memberId,
          'type': 'TEXT',
          'message': text,
        },
        extraQuery: {'member_id': _memberId},
        requireAuth: false,
      );
      print("📩 Send message response: $response");

      if (response != null && response['status'].toString() == '1') {
        // Refresh to get server timestamps and message IDs
        _fetchMessages(showLoading: false);
      }
    } catch (e) {
      debugPrint("⚠️ Send message error: $e");
    }
  }

  Future<void> _pickAndUploadAttachment() async {
    final ImagePicker picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'select_attachment_source'.t(
                fallback: 'Select Attachment Source',
              ),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2F3A),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: Color(0xFFFF5252),
                        child: Icon(Icons.camera_alt, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'camera'.t(fallback: 'Camera'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.blue,
                        child: Icon(Icons.photo_library, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'gallery'.t(fallback: 'Gallery'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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
    );

    if (source == null) return;

    try {
      final XFile? file = await picker.pickImage(source: source);
      if (file == null) return;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(width: 15),
              Text(
                'uploading_attachment'.t(fallback: 'Uploading attachment...'),
              ),
            ],
          ),
          duration: const Duration(days: 1),
        ),
      );

      final File fileObj = File(file.path);
      final response = await _authUser.callApi(
        method: 'CUSTOM_POST',
        api: 'uploadattachment',
        data: {'fileinput': fileObj},
        extraQuery: {'from': 'message'},
        requireAuth: false,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();

      if (response != null && response['status'].toString() == '1') {
        final uploadResponse = response['upload_response'];
        final fileName = uploadResponse['file_name']?.toString() ?? '';
        final fileUrl = response['file_url']?.toString() ?? '';

        if (fileName.isNotEmpty) {
          final String attachmentJson = jsonEncode({
            'file_name': fileName,
            'original_name': uploadResponse['original_name']?.toString() ?? '',
          });

          final tempMsgId = DateTime.now().millisecondsSinceEpoch.toString();
          final tempMessage = {
            'message_id': tempMsgId,
            'message': attachmentJson,
            'is_file': '1',
            'sender_id': _memberId,
            'sending_date': DateTime.now().toString().substring(0, 19),
            'is_read': '0',
            'type': 'ATTACHMENT',
            'sender_profile': {'member_name': 'Me', 'logo': ''},
          };

          setState(() {
            _messages.insert(0, tempMessage);
          });

          final sendResponse = await _authUser.callApi(
            method: 'POST',
            api: 'sendmessage',
            data: {
              'channel_id': widget.chatroomId,
              'senderid': _memberId,
              'type': 'ATTACHMENT',
              'message': attachmentJson,
            },
            extraQuery: {'member_id': _memberId},
            requireAuth: false,
          );

          print("📩 Send attachment message response: $sendResponse");

          if (sendResponse != null &&
              sendResponse['status'].toString() == '1') {
            _fetchMessages(showLoading: false);
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response?['message'] ??
                  'failed_to_upload_attachment'.t(
                    fallback: 'Failed to upload attachment',
                  ),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'error_uploading_attachment'.t(
                  fallback: 'Error uploading attachment:',
                ) +
                ' $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool _isJson(String str) {
    final s = str.trim();
    return s.startsWith('{') && s.endsWith('}');
  }

  bool _isImageUrl(String url) {
    final lower = url.toLowerCase();
    return lower.startsWith('http') &&
        (lower.contains('/tempfile/') ||
            lower.contains('/userupload/') ||
            lower.endsWith('.jpg') ||
            lower.endsWith('.jpeg') ||
            lower.endsWith('.png') ||
            lower.endsWith('.webp') ||
            lower.endsWith('.gif'));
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

  String _formatTime(String timeStr) {
    if (timeStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(timeStr);
      // Format as "hh:mm AM/PM"
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    } catch (_) {
      // Return HH:mm portion if parser fails
      if (timeStr.length >= 16) {
        return timeStr.substring(11, 16);
      }
      return timeStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(child: _buildMessagesArea()),
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
      decoration: BoxDecoration(
        color: Colors.white,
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
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back, color: Colors.black, size: 24),
          ),
          const SizedBox(width: 15),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF0F0F0),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: widget.imageUrl.startsWith('http')
                  ? Image.network(
                      widget.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.person,
                        color: Colors.grey,
                        size: 20,
                      ),
                    )
                  : Image.asset(
                      widget.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.person,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
                if (widget.projectTitle.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CarDetailsPage(adId: widget.projectId),
                        ),
                      );
                    },
                    child: Text(
                      widget.projectTitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontWeight: FontWeight.w400,
                        // decoration: TextDecoration.underline,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                // Text(
                //   'Online',
                //   style: TextStyle(
                //     fontSize: 12,
                //     color: Colors.green.shade600,
                //     fontWeight: FontWeight.w600,
                //   ),
                // ),
              ],
            ),
          ),
          // const Icon(Icons.more_vert, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildMessagesArea() {
    if (_isLoading && _messages.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
        ),
      );
    }

    if (_errorMessage != null && _messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 50,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(_errorMessage!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _fetchMessages(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF4B2B),
                foregroundColor: Colors.white,
              ),
              child: Text('retry'.t(fallback: 'Retry')),
            ),
          ],
        ),
      );
    }

    if (_messages.isEmpty) {
      return Center(
        child: Text(
          'no_messages_yet_start_conversation'.t(
            fallback: 'No messages yet. Send a message to start conversation!',
          ),
          style: const TextStyle(color: Colors.grey, fontSize: 14),
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _fetchMessages(showLoading: false),
      color: const Color(0xFFFF4B2B),
      child: ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.all(15),
        itemCount: _messages.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _messages.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4B2B)),
                ),
              ),
            );
          }
          final msg = _messages[index];
          final bool isMe = msg['sender_id']?.toString() == _memberId;
          final time = _formatTime(msg['sending_date'] ?? '');

          return _buildMessageBubble(
            message: msg['message'] ?? '',
            isMe: isMe,
            time: time,
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble({
    required String message,
    required bool isMe,
    required String time,
  }) {
    String displayMessage = message;
    if (_isJson(message)) {
      try {
        final parsed = jsonDecode(message);
        final fileName = parsed['file_name'] ?? '';
        final baseUrl = ApiConfig.baseUrl.replaceAll('/app/', '');
        displayMessage = "$baseUrl/userupload/tempfile/$fileName";
      } catch (_) {
        displayMessage = message;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            constraints: const BoxConstraints(maxWidth: 280),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFFFF5252) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isMe ? 20 : 0),
                bottomRight: Radius.circular(isMe ? 0 : 20),
              ),
              boxShadow: [
                if (!isMe)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: _isImageUrl(displayMessage)
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      _resolveImageUrl(displayMessage),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(15.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Text(
                        displayMessage,
                        style: TextStyle(
                          color: isMe ? Colors.white : const Color(0xFF2D2F3A),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                : Text(
                    displayMessage,
                    style: TextStyle(
                      color: isMe ? Colors.white : const Color(0xFF2D2F3A),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          GestureDetector(
            onTap: _pickAndUploadAttachment,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.grey, size: 24),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'type_your_message'.t(
                    fallback: 'Type your message...',
                  ),
                  border: InputBorder.none,
                  hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFFF5252),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
