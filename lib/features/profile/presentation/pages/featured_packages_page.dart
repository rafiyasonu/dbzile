import 'package:flutter/material.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/utils/translation_service.dart';
import 'package:dbzile/core/api_config.dart';
import 'package:dbzile/features/profile/presentation/pages/payment_webview_page.dart';

class FeaturedPackagesPage extends StatefulWidget {
  final String projectId;
  final String? projectImage;
  const FeaturedPackagesPage({
    super.key,
    required this.projectId,
    this.projectImage,
  });

  @override
  State<FeaturedPackagesPage> createState() => _FeaturedPackagesPageState();
}

class _FeaturedPackagesPageState extends State<FeaturedPackagesPage> {
  final AuthUser _authUser = AuthUser();
  bool _isLoading = true;
  bool _isProcessingPayment = false;
  String? _errorMessage;

  List<dynamic> _packages = [];
  List<dynamic> _paymentMethods = [];
  Map<String, dynamic>? _project;
  String _currency = 'USD';

  String? _selectedPackageId;
  String? _selectedPaymentKey;

  @override
  void initState() {
    super.initState();
    _fetchPackages();
  }

  Future<void> _fetchPackages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _authUser.callApi(
        method: 'GET',
        api: 'get_feature_packages',
        extraQuery: {'project_id': widget.projectId},
        requireAuth: false,
      );

      if (response != null &&
          response['status'] == 1 &&
          response['data'] != null) {
        final data = response['data'];
        setState(() {
          _packages = data['packages'] ?? [];
          _paymentMethods = data['payment_methods'] ?? [];
          _project = data['project'];
          _currency = data['currency'] ?? 'USD';

          if (_packages.isNotEmpty) {
            _selectedPackageId = _packages[0]['package_id']?.toString();
          }
          if (_paymentMethods.isNotEmpty) {
            _selectedPaymentKey = _paymentMethods[0]['key']?.toString();
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response?['message'] ??
              'failed_to_load_packages'.t(fallback: 'Failed to load packages');
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _resolveImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    try {
      final uri = Uri.parse(url);
      final String siteBase = ApiConfig.baseUrl.replaceAll('/app/', '/');
      final Uri baseParsed = Uri.parse(siteBase);

      if (uri.host == 'localhost' || uri.host == '127.0.0.1') {
        String path = uri.path;
        if (baseParsed.path.isNotEmpty &&
            baseParsed.path != '/' &&
            !path.startsWith(baseParsed.path)) {
          final String baseDir = baseParsed.path.endsWith('/')
              ? baseParsed.path
              : '${baseParsed.path}/';
          final String subPath = path.startsWith('/')
              ? path.substring(1)
              : path;
          path = '$baseDir$subPath';
        }

        String? query = uri.hasQuery ? uri.query : null;
        if (query != null && query.contains('localhost')) {
          query = query.replaceAll('localhost', baseParsed.host);
        }

        return uri
            .replace(
              scheme: baseParsed.scheme,
              host: baseParsed.host,
              port:
                  (baseParsed.port == 80 ||
                      baseParsed.port == 443 ||
                      baseParsed.port == 0)
                  ? null
                  : baseParsed.port,
              path: path,
              query: query,
            )
            .toString();
      }

      if (url.contains('localhost')) {
        return url.replaceAll('localhost', baseParsed.host);
      }
    } catch (e) {
      final String siteBase = ApiConfig.baseUrl.replaceAll('/app/', '/');
      return url
          .replaceAll('https://localhost/car-classified-static/', siteBase)
          .replaceAll('http://localhost/car-classified-static/', siteBase)
          .replaceAll('localhost', Uri.parse(ApiConfig.baseUrl).host);
    }

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      final String siteBase = ApiConfig.baseUrl.replaceAll('/app/', '/');
      if (url.startsWith('/')) {
        return '$siteBase${url.substring(1)}';
      }
      return '$siteBase$url';
    }
    return url;
  }

  Future<void> _proceedToPayment() async {
    if (_selectedPackageId == null || _selectedPaymentKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'select_package_payment_error'.t(
              fallback: 'Please select a package and payment method',
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isProcessingPayment = true;
    });

    try {
      final memberData = await _authUser.getMemberData();
      final memberId = memberData?['member_id']?.toString() ?? '1';

      final response = await _authUser.callApi(
        method: 'POST',
        api: 'process_featured',
        extraQuery: {'member_id': memberId},
        data: {
          'project_id': widget.projectId,
          'method': _selectedPaymentKey!,
          'okey': _selectedPackageId!,
        },
        requireAuth: true,
      );

      if (response != null &&
          response['status']?.toString() == '1' &&
          response['redirect'] != null) {
        String finalUrl = _resolveImageUrl(response['redirect'].toString());

        if (!mounted) return;
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text(
        //       'redirecting_to_payment'.t(
        //         fallback: 'Redirecting to payment gateway...',
        //       ),
        //     ),
        //     backgroundColor: Colors.orange,
        //   ),
        // );
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentWebViewPage(initialUrl: finalUrl),
          ),
        );
        if (mounted) {
          setState(() {
            _isProcessingPayment = false;
          });
        }
      } else {
        setState(() {
          _isProcessingPayment = false;
        });
        final errorMsg =
            response?['message'] ??
            'failed_to_process_payment'.t(
              fallback: 'Failed to process payment',
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg.toString()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isProcessingPayment = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'error'.t(fallback: 'Error')}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF771217),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'feature_your_ad'.t(fallback: 'Feature Your Ad'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF5252)),
            )
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _fetchPackages,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF771217),
                      ),
                      child: Text('retry'.t(fallback: 'Retry')),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Project Ad Header details
                        if (_project != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade100),
                            ),
                            child: Builder(
                              builder: (context) {
                                String? projectImage = widget.projectImage;
                                if (projectImage == null ||
                                    projectImage.isEmpty) {
                                  if (_project != null) {
                                    projectImage =
                                        _project!['project_image'] ??
                                        _project!['image'] ??
                                        _project!['project_img'];
                                  }
                                }
                                final String resolvedImg = projectImage != null
                                    ? _resolveImageUrl(projectImage)
                                    : '';

                                return Row(
                                  children: [
                                    if (resolvedImg.isNotEmpty &&
                                        !resolvedImg.contains(
                                          '/default/noimage.jpg',
                                        ) &&
                                        !resolvedImg.contains('noimage')) ...[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          resolvedImg,
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Container(
                                                    width: 60,
                                                    height: 60,
                                                    color: Colors.grey.shade100,
                                                    child: const Icon(
                                                      Icons.directions_car,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                    ] else ...[
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.directions_car,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                    ],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'featuring_listing'.t(
                                              fallback: 'Featuring Listing',
                                            ),
                                            style: TextStyle(
                                              color: Colors.grey.shade500,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            _project!['project_title'] ?? '',
                                            style: const TextStyle(
                                              color: Color(0xFF2D2F3A),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w900,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        Text(
                          'select_package'.t(fallback: 'Select a Package'),
                          style: const TextStyle(
                            color: Color(0xFF2D2F3A),
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Dynamic Packages List
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _packages.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final package = _packages[index];
                            final pkgId = package['package_id']?.toString();
                            final isSelected = _selectedPackageId == pkgId;
                            final name = package['package_name'] ?? '';
                            final duration = package['duration_text'] ?? '';
                            final price = package['price']?.toString() ?? '0';
                            final curr = package['currency'] ?? _currency;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedPackageId = pkgId;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFFFF1F1)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFFFF5252)
                                        : Colors.grey.shade200,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    // Package radio icon indicator
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.circle_outlined,
                                      color: isSelected
                                          ? const Color(0xFFFF5252)
                                          : Colors.grey.shade300,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: TextStyle(
                                              color: const Color(0xFF2D2F3A),
                                              fontSize: 14,
                                              fontWeight: isSelected
                                                  ? FontWeight.w900
                                                  : FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${'duration'.t(fallback: 'Duration:')} $duration',
                                            style: TextStyle(
                                              color: Colors.grey.shade500,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: '$curr ',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: price,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                      style: const TextStyle(
                                        color: Color(0xFFFF5252),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 25),
                        Text(
                          'select_payment_method'.t(
                            fallback: 'Select Payment Method',
                          ),
                          style: const TextStyle(
                            color: Color(0xFF2D2F3A),
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Dynamic Payment Methods List
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _paymentMethods.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final method = _paymentMethods[index];
                            final key = method['key']?.toString();
                            final name = method['name'] ?? '';
                            final logoUrl = _resolveImageUrl(method['logo']);
                            final isSelected = _selectedPaymentKey == key;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedPaymentKey = key;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFFFF1F1)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFFFF5252)
                                        : Colors.grey.shade200,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.circle_outlined,
                                      color: isSelected
                                          ? const Color(0xFFFF5252)
                                          : Colors.grey.shade300,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 15),
                                    if (logoUrl.isNotEmpty) ...[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Image.network(
                                          logoUrl,
                                          width: 32,
                                          height: 32,
                                          fit: BoxFit.contain,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const SizedBox(
                                                    width: 32,
                                                    height: 32,
                                                    child: Icon(
                                                      Icons.payment_rounded,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                    ],
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: TextStyle(
                                          color: const Color(0xFF2D2F3A),
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w900
                                              : FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Proceed Button Container at bottom
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: GestureDetector(
                    onTap: _isProcessingPayment ? null : _proceedToPayment,
                    child: Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: _isProcessingPayment
                            ? null
                            : const LinearGradient(
                                colors: [Color(0xFFFF5252), Color(0xFFFF7A00)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                        color: _isProcessingPayment ? Colors.grey.shade400 : null,
                      ),
                      child: Center(
                        child: _isProcessingPayment
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                'pay_and_activate'.t(fallback: 'Pay & Activate'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
