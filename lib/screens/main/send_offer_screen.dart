import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';

class SendOfferScreen extends StatefulWidget {
  final String tripTitle;
  final String tripLocation;

  const SendOfferScreen({
    super.key,
    required this.tripTitle,
    required this.tripLocation,
  });

  @override
  State<SendOfferScreen> createState() => _SendOfferScreenState();
}

class _SendOfferScreenState extends State<SendOfferScreen> {
  final TextEditingController _feeController = TextEditingController();
  final TextEditingController _offerController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _feeController.dispose();
    _offerController.dispose();
    super.dispose();
  }

  Future<void> _sendOffer() async {
    final feeText = _feeController.text.trim();
    final offerText = _offerController.text.trim();
    final fee = double.tryParse(feeText);

    if (fee == null || fee <= 0 || offerText.isEmpty) {
      _showMessage('Vui lòng nhập phí và nội dung offer hợp lệ.');
      return;
    }

    setState(() => _loading = true);

    final senderEmail = Session.currentEmail;
    if (senderEmail == null || senderEmail.isEmpty) {
      _showMessage('Bạn cần đăng nhập trước khi gửi offer.');
      setState(() => _loading = false);
      return;
    }

    try {
      final response = await ApiService.sendOffer(
        senderEmail: senderEmail,
        fee: fee,
        offer: offerText,
        tripTitle: widget.tripTitle,
        tripLocation: widget.tripLocation,
      );

      if (response['success'] == true) {
        if (!mounted) return;
        _showMessage('Gửi offer thành công.');
        Navigator.pop(context);
      } else {
        _showMessage(response['message'] ?? 'Gửi offer thất bại.');
      }
    } catch (e) {
      _showMessage('Lỗi kết nối. Vui lòng thử lại.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.close,
            color: AppTheme.textPrimaryColor,
            size: 28,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Send Offer',
          style: TextStyle(
            color: AppTheme.textPrimaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.tripTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.tripLocation,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Your Fee',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.textSecondaryColor),
                    ),
                    child: const Icon(
                      Icons.attach_money,
                      size: 14,
                      color: AppTheme.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _feeController,
                      decoration: const InputDecoration(
                        hintText: 'Fee',
                        hintStyle: TextStyle(
                          color: AppTheme.textSecondaryColor,
                          fontSize: 16,
                        ),
                        suffixText: '(/hour)',
                        suffixStyle: TextStyle(
                          color: AppTheme.textPrimaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: AppTheme.borderLightColor,
                          ),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.textPrimaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              const Text(
                'Your Offer',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _offerController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText:
                      'Describe your offer, how you can help ${widget.tripTitle} in ${widget.tripLocation}',
                  hintStyle: const TextStyle(
                    color: AppTheme.textSecondaryColor,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.borderLightColor,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryColor,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 48),
              CustomButton(
                text: _loading ? 'SENDING...' : 'SEND OFFER',
                onPressed: _loading ? () {} : _sendOffer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
