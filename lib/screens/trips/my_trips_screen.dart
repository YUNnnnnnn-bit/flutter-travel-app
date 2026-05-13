import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/session.dart';
import '../../theme/app_theme.dart';

class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  late Future<List<Trip>> _futureTrips;
  String userRole = '';
  int userId = 0;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _futureTrips = _fetchTrips();
  }

  void _loadUserInfo() async {
    userRole = Session.currentRole ?? 'traveler';
    userId = Session.currentUserId ?? 0;
    setState(() {});
  }

  Future<List<Trip>> _fetchTrips() async {
    final token = Session.currentToken ?? '';
    final guideId = Session.currentUserId ?? 0;

    try {
      http.Response response;
      if (userRole == 'guide') {
        response = await http.get(
          Uri.parse('http://localhost:3036/api/trips/guide/$guideId'),
          headers: {'Authorization': 'Bearer $token'},
        );
      } else {
        response = await http.get(
          Uri.parse('http://localhost:3036/api/trips'),
          headers: {'Authorization': 'Bearer $token'},
        );
      }

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final data = jsonData['data'] as List;
        return data.map((json) => Trip.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load trips');
      }
    } catch (e) {
      print('Error fetching trips: $e');
      return [];
    }
  }

  void _refreshTrips() {
    setState(() {
      _futureTrips = _fetchTrips();
    });
  }

  void _openCreateTripDialog() {
    showDialog(
      context: context,
      builder: (context) => _CreateTripDialog(onTripCreated: _refreshTrips),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: 200.0,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: AppTheme.primaryColor,
              leading: null,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 24, bottom: 64),
                title: const Text(
                  'My Trips',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/2a4028cfda3cda6d2d71eef70a4cdc292c82b02c.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: Colors.lightBlue[100]);
                      },
                    ),
                    Container(color: Colors.black.withOpacity(0.3)),
                  ],
                ),
              ),
            ),
          ];
        },
        body: FutureBuilder<List<Trip>>(
          future: _futureTrips,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_off,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text('No trips found'),
                    const SizedBox(height: 8),
                    if (userRole == 'guide')
                      ElevatedButton(
                        onPressed: _openCreateTripDialog,
                        child: const Text('Create Your First Trip'),
                      ),
                  ],
                ),
              );
            }

            final trips = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                return _TripListItem(
                  trip: trip,
                  isGuide: userRole == 'guide',
                  onEdit: userRole == 'guide'
                      ? () => _openEditTripDialog(trip)
                      : null,
                  onDelete: userRole == 'guide'
                      ? () => _deleteTrip(trip.id)
                      : null,
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: userRole == 'guide'
          ? FloatingActionButton(
              onPressed: _openCreateTripDialog,
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _openEditTripDialog(Trip trip) {
    showDialog(
      context: context,
      builder: (context) =>
          _EditTripDialog(trip: trip, onTripUpdated: _refreshTrips),
    );
  }

  void _deleteTrip(int tripId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip'),
        content: const Text('Are you sure you want to delete this trip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final token = Session.currentToken ?? '';

    try {
      final response = await http.delete(
        Uri.parse('http://localhost:3036/api/trips/$tripId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip deleted successfully')),
        );
        _refreshTrips();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error deleting trip: $e')));
    }
  }
}

class Trip {
  final int id;
  final int guide_id;
  final String title;
  final String? description;
  final String duration;
  final double price;
  final String location;
  final String? image_url;
  final String? status;
  final String? guide_name;
  final DateTime? created_at;

  Trip({
    required this.id,
    required this.guide_id,
    required this.title,
    this.description,
    required this.duration,
    required this.price,
    required this.location,
    this.image_url,
    this.status,
    this.guide_name,
    this.created_at,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as int,
      guide_id: json['guide_id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      duration: json['duration'] as String,
      price: double.parse(json['price'].toString()),
      location: json['location'] as String,
      image_url: json['image_url'] as String?,
      status: json['status'] as String?,
      guide_name: json['guide_name'] as String?,
      created_at: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }
}

class _TripListItem extends StatelessWidget {
  final Trip trip;
  final bool isGuide;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _TripListItem({
    required this.trip,
    required this.isGuide,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (trip.image_url != null)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: Image.network(
                trip.image_url!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 160,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(icon: Icons.location_on, label: trip.location),
                        const SizedBox(height: 4),
                        _InfoRow(icon: Icons.schedule, label: trip.duration),
                      ],
                    ),
                    Text(
                      '\$${trip.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                if (isGuide) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}

class _CreateTripDialog extends StatefulWidget {
  final VoidCallback onTripCreated;

  const _CreateTripDialog({required this.onTripCreated});

  @override
  State<_CreateTripDialog> createState() => _CreateTripDialogState();
}

class _CreateTripDialogState extends State<_CreateTripDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _durationController;
  late TextEditingController _priceController;
  late TextEditingController _locationController;
  late TextEditingController _imageUrlController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _durationController = TextEditingController();
    _priceController = TextEditingController();
    _locationController = TextEditingController();
    _imageUrlController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_titleController.text.isEmpty ||
        _durationController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final token = Session.currentToken ?? '';

    try {
      final response = await http.post(
        Uri.parse('http://localhost:3036/api/trips'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': _titleController.text,
          'description': _descriptionController.text,
          'duration': _durationController.text,
          'price': double.parse(_priceController.text),
          'location': _locationController.text,
          'image_url': _imageUrlController.text.isNotEmpty
              ? _imageUrlController.text
              : null,
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip created successfully')),
        );
        widget.onTripCreated();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to create trip')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Trip'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(_titleController, 'Trip Title *'),
            const SizedBox(height: 12),
            _buildTextField(_descriptionController, 'Description'),
            const SizedBox(height: 12),
            _buildTextField(_durationController, 'Duration (e.g., 3 days) *'),
            const SizedBox(height: 12),
            _buildTextField(
              _priceController,
              'Price *',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _buildTextField(_locationController, 'Location *'),
            const SizedBox(height: 12),
            _buildTextField(_imageUrlController, 'Image URL'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitForm,
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}

class _EditTripDialog extends StatefulWidget {
  final Trip trip;
  final VoidCallback onTripUpdated;

  const _EditTripDialog({required this.trip, required this.onTripUpdated});

  @override
  State<_EditTripDialog> createState() => _EditTripDialogState();
}

class _EditTripDialogState extends State<_EditTripDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _durationController;
  late TextEditingController _priceController;
  late TextEditingController _locationController;
  late TextEditingController _imageUrlController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.trip.title);
    _descriptionController = TextEditingController(
      text: widget.trip.description ?? '',
    );
    _durationController = TextEditingController(text: widget.trip.duration);
    _priceController = TextEditingController(
      text: widget.trip.price.toString(),
    );
    _locationController = TextEditingController(text: widget.trip.location);
    _imageUrlController = TextEditingController(
      text: widget.trip.image_url ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_titleController.text.isEmpty ||
        _durationController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final token = Session.currentToken ?? '';

    try {
      final response = await http.put(
        Uri.parse('http://localhost:3036/api/trips/${widget.trip.id}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': _titleController.text,
          'description': _descriptionController.text,
          'duration': _durationController.text,
          'price': double.parse(_priceController.text),
          'location': _locationController.text,
          'image_url': _imageUrlController.text.isNotEmpty
              ? _imageUrlController.text
              : null,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip updated successfully')),
        );
        widget.onTripUpdated();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to update trip')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Trip'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(_titleController, 'Trip Title *'),
            const SizedBox(height: 12),
            _buildTextField(_descriptionController, 'Description'),
            const SizedBox(height: 12),
            _buildTextField(_durationController, 'Duration (e.g., 3 days) *'),
            const SizedBox(height: 12),
            _buildTextField(
              _priceController,
              'Price *',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _buildTextField(_locationController, 'Location *'),
            const SizedBox(height: 12),
            _buildTextField(_imageUrlController, 'Image URL'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitForm,
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Update'),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}
