import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../search/search_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final destinations = [
      {
        'title': 'Seoul Minimal City Walk',
        'subtitle': 'Architecture • Cafe • Photo spots',
        'price': '\$24',
        'icon': Icons.apartment_rounded,
      },
      {
        'title': 'Tokyo Local Food Night',
        'subtitle': 'Street food • Hidden alleys',
        'price': '\$32',
        'icon': Icons.ramen_dining_rounded,
      },
      {
        'title': 'Da Nang Sunrise Route',
        'subtitle': 'Beach • Mountain • Local guide',
        'price': '\$18',
        'icon': Icons.wb_sunny_rounded,
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Explore', style: Theme.of(context).textTheme.headlineLarge),
                      const SizedBox(height: 6),
                      Text('Clean trips. Local guides. Easy booking.', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.borderLightColor),
                    ),
                    child: const Icon(Icons.person_outline_rounded, color: AppTheme.primaryColor),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SearchScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.borderLightColor),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: AppTheme.textSecondaryColor),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Search city, guide or experience',
                          style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 14),
                        ),
                      ),
                      Icon(Icons.tune_rounded, color: AppTheme.primaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.textPrimaryColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        'FEATURED THIS WEEK',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Plan a simple trip with trusted local guides.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.textPrimaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      ),
                      onPressed: () {},
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Start planning'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recommended', style: Theme.of(context).textTheme.headlineMedium),
                  const Text('See all', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 16),
              ...destinations.map((item) => _DestinationTile(item: item)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationTile extends StatelessWidget {
  const _DestinationTile({required this.item});

  final Map<String, Object> item;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLightColor),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(item['icon'] as IconData, color: AppTheme.primaryColor, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textPrimaryColor),
                ),
                const SizedBox(height: 6),
                Text(
                  item['subtitle'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondaryColor),
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
                    SizedBox(width: 4),
                    Text('4.9', style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(width: 8),
                    Text('• 128 reviews', style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            item['price'] as String,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppTheme.primaryColor),
          ),
        ],
      ),
    );
  }
}
