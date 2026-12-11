import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/utils/translation_service.dart';

class ContactSellerPage extends StatefulWidget {
  final String projectId;
  final String carTitle;
  final String carSubtitle;
  final String carSpecs;
  final String carPrice;
  final String? imageUrl;

  const ContactSellerPage({
    super.key,
    required this.projectId,
    required this.carTitle,
    required this.carSubtitle,
    required this.carSpecs,
    required this.carPrice,
    this.imageUrl,
  });

  @override
  State<ContactSellerPage> createState() => _ContactSellerPageState();
}

class _ContactSellerPageState extends State<ContactSellerPage> {
  final AuthUser _authUser = AuthUser();
  bool _isLoggedIn = false;
  String? _memberId;
  bool _isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isLoggedIn = _authUser.isLoggedIn;
    if (_isLoggedIn) {
      _loadMemberData();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadMemberData() async {
    final memberData = await _authUser.getMemberData();
    if (memberData != null) {
      setState(() {
        _memberId = memberData['member_id']?.toString();
        _nameController.text = memberData['member_name']?.toString() ?? '';
        _emailController.text = memberData['member_email']?.toString() ?? '';
        _phoneController.text =
            memberData['member_mobile']?.toString() ??
            memberData['member_phone']?.toString() ??
            '';
      });
    }
  }

  Future<void> _submitLead() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final note = _noteController.text.trim();

    if (name.isEmpty) {
      _showSnackBar(
        'please_enter_your_name'.t(fallback: 'Please enter your name'),
        Colors.orange,
      );
      return;
    }
    if (phone.isEmpty) {
      _showSnackBar(
        'please_enter_your_phone_number'.t(
          fallback: 'Please enter your phone number',
        ),
        Colors.orange,
      );
      return;
    }
    if (email.isEmpty) {
      _showSnackBar(
        'please_enter_your_email_address'.t(
          fallback: 'Please enter your email address',
        ),
        Colors.orange,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final Map<String, dynamic> requestData = {
        'name': name,
        'phone': phone,
        'email': email,
        'project_id': widget.projectId,
        'message': note.isNotEmpty
            ? note
            : 'i_am_interested_in_this_car_to_buy'.t(
                fallback: 'I am interested in this car to buy',
              ),
      };

      final Map<String, dynamic> extraQuery = {};
      if (_memberId != null && _memberId!.isNotEmpty) {
        extraQuery['member_id'] = _memberId!;
      }

      final response = await _authUser.callApi(
        method: 'CUSTOM_POST',
        api: 'send_lead',
        data: requestData,
        extraQuery: extraQuery,
        requireAuth: _isLoggedIn,
      );

      setState(() {
        _isLoading = false;
      });

      if (response != null && response['status'] == 1) {
        _showSnackBar(
          response['message'] ??
              'request_sent_successfully'.t(
                fallback: 'Request sent successfully!',
              ),
          Colors.green,
        );
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      } else {
        _showSnackBar(
          response?['message'] ??
              'failed_to_send_enquiry'.t(fallback: 'Failed to send enquiry'),
          Colors.red,
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Error: $e', Colors.red);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCarCard(),
                    const SizedBox(height: 20),
                    _buildTextField(
                      label: 'your_name'.t(fallback: 'Your Name') + '*',
                      controller: _nameController,
                      hintText: 'enter_your_name'.t(
                        fallback: 'Enter your name',
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      label: 'phone_number'.t(fallback: 'Phone Number') + '*',
                      controller: _phoneController,
                      hintText: 'enter_your_phone_number'.t(
                        fallback: 'Enter your phone number',
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      label: 'email_address'.t(fallback: 'Email Address') + '*',
                      controller: _emailController,
                      hintText: 'enter_your_email_address'.t(
                        fallback: 'Enter your email address',
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),

                    Text(
                      'message_note'.t(fallback: 'Message Note'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2D2F3A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildNoteTextField(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            _buildBottomSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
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
                'contact_seller'.t(fallback: 'Contact Seller'),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D2F3A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCarCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Car Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 100,
              height: 80,
              color: const Color(0xFFF5F5F5),
              child: widget.imageUrl != null && widget.imageUrl!.isNotEmpty
                  ? Image.network(
                      widget.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.directions_car,
                        color: Colors.grey,
                        size: 40,
                      ),
                    )
                  : const Icon(
                      Icons.directions_car,
                      color: Colors.grey,
                      size: 40,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          // Car Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.carTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D2F3A),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.carSpecs,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.carPrice,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2D2F3A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D2F3A),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              border: InputBorder.none,
            ),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D2F3A),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteTextField() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: _noteController,
        maxLines: null,
        decoration: InputDecoration(
          hintText: 'note'.t(fallback: 'Note'),
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 28),
      decoration: const BoxDecoration(color: Colors.white),
      child: GestureDetector(
        onTap: _isLoading ? null : _submitLead,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [Color(0xFFFF3B3B), Color(0xFFFF6B00)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    'send_message'.t(fallback: 'Send Message'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
