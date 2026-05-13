import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';

enum TripDetailState { current, newRequest, accepted }

class TripDetailScreen extends StatefulWidget {
  final TripDetailState tripState;
  final String location;
  final String date;
  final String time;
  final String personName;
  final String personRole;
  final String travelersCount;
  final List<String> attractions;
  final String fee;
  final String imagePath;
  final String profileImagePath;

  const TripDetailScreen({
    super.key,
    this.tripState = TripDetailState.current,
    this.location = 'Hanoi, Vietnam',
    this.date = 'Feb 2, 2020',
    this.time = '8:00AM - 10:00AM',
    this.personName = 'Stephne',
    this.personRole = 'Traveler',
    this.travelersCount = '2',
    this.attractions = const [
      'Ho Guom',
      'Ho Chi Minh Mausoleum',
      'Pho 12 Pho Kim Ma',
    ],
    this.fee = '\$20.00',
    this.imagePath = 'assets/images/dragon-bridge-03.png',
    this.profileImagePath = 'assets/images/yoojin.png',
  });

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late TripDetailState _currentState;

  @override
  void initState() {
    super.initState();
    _currentState = widget.tripState;
  }

  void _cycleState() {
    setState(() {
      if (_currentState == TripDetailState.current) {
        _currentState = TripDetailState.newRequest;
      } else if (_currentState == TripDetailState.newRequest) {
        _currentState = TripDetailState.accepted;
      } else {
        _currentState = TripDetailState.current;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.textPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Trip Detail',
          style: TextStyle(
            color: AppTheme.textPrimaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: const [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Image Card
            _buildImageCard(),
            const SizedBox(height: 24),
            // Details List
            _buildDetailRow('Date', widget.date),
            const SizedBox(height: 16),
            _buildDetailRow('Time', widget.time),
            const SizedBox(height: 16),
            _buildDetailRowWidget(
              widget.personRole,
              Text(
                widget.personName,
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Number of Travelers', widget.travelersCount),
            const SizedBox(height: 16),
            const Text(
              'Attractions',
              style: TextStyle(
                color: AppTheme.textPrimaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: widget.attractions.map((attraction) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppTheme.borderLightColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 14,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        attraction,
                        style: const TextStyle(
                          color: AppTheme.textSecondaryColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            _buildDetailRowWidget(
              'Fee',
              Text(
                widget.fee,
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              titleStyle: const TextStyle(
                color: AppTheme.textPrimaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 48),
            // Bottom Action Area
            _buildBottomAction(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            widget.imagePath,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Container(color: Colors.grey),
          ),
        ),
        // Overlay for text
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  widget.location,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Overlaid Chat Banner (if accepted)
        if (_currentState == TripDetailState.accepted)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Center(
                child: Text(
                  '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        // Profile Avatar Overlay
        Positioned(
          bottom: -20,
          right: 20,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              widget.profileImagePath,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.person, size: 24),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return _buildDetailRowWidget(
      title,
      Text(
        value,
        style: const TextStyle(
          color: AppTheme.textSecondaryColor,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildDetailRowWidget(
    String title,
    Widget valueWidget, {
    TextStyle? titleStyle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            title,
            style:
                titleStyle ??
                const TextStyle(
                  color: AppTheme.textPrimaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
          ),
        ),
        Expanded(child: valueWidget),
      ],
    );
  }

  Widget _buildBottomAction() {
    switch (_currentState) {
      case TripDetailState.current:
        return SizedBox(
          width: 180,
          child: CustomButton(
            onPressed: () {
              setState(() {
                _currentState = TripDetailState.newRequest;
              });
            },
            text: 'Mark Finished',
            isPrimary: false,
            icon: const Icon(Icons.check, size: 18),
          ),
        );
      case TripDetailState.newRequest:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: CustomButton(
                onPressed: () => _showRejectDialog(context),
                text: 'REJECT',
                isPrimary: false,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                onPressed: () {
                  setState(() {
                    _currentState = TripDetailState.accepted;
                  });
                },
                text: 'ACCEPT',
                isPrimary: true,
              ),
            ),
          ],
        );
      case TripDetailState.accepted:
        return SizedBox(
          width: 120,
          child: CustomButton(
            onPressed: () {},
            text: 'Chat',
            isPrimary: false,
            icon: const Icon(Icons.chat_bubble_outline, size: 18),
          ),
        );
    }
  }

  void _showRejectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Reject the Trip',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'The reason why you reject this trip',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                _buildRejectOption(
                  'Lorem Ipsum is simply dummy text of the printing and typesetting industry',
                  false,
                ),
                _buildRejectOption(
                  'Lorem Ipsum has been the industry\'s standard dummy text ever since the',
                  false,
                ),
                _buildRejectOption(
                  'It has survived not only five centuries',
                  true,
                ),
                _buildRejectOption(
                  'But also the leap into electronic typesetting, remaining essentially unchanged',
                  false,
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Another reason',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppTheme.borderLightColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppTheme.borderLightColor,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('REJECT'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRejectOption(String text, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isSelected
                ? AppTheme.primaryColor
                : AppTheme.borderLightColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? AppTheme.textPrimaryColor
                    : AppTheme.textSecondaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
