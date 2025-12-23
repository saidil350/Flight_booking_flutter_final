import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/airport_model.dart';
import '../providers/search_provider.dart';
import '../pages/flight_list_page.dart';

/// Model untuk promo/deal
class PromoModel {
  final String destinationCode;
  final String imageUrl;
  final String title;
  final String price;
  final String description;
  final String? badge;
  final Color? badgeColor;
  final int priceValue;

  const PromoModel({
    required this.destinationCode,
    required this.imageUrl,
    required this.title,
    required this.price,
    required this.description,
    this.badge,
    this.badgeColor,
    required this.priceValue,
  });
}

class HotDealsList extends StatelessWidget {
  const HotDealsList({super.key});

  static const List<PromoModel> promos = [
    PromoModel(
      destinationCode: 'DPS',
      imageUrl:
          'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&q=80&w=400',
      title: 'Bali, Indonesia',
      price: 'Rp 2.5jt',
      priceValue: 2500000,
      description: 'Nikmati surga tropis dengan paket liburan eksklusif kami.',
      badge: '20% OFF',
      badgeColor: Color(0xFF137FEC),
    ),
    PromoModel(
      destinationCode: 'LBJ',
      imageUrl:
          'https://images.unsplash.com/photo-1516026672322-bc52d61a55cd?auto=format&fit=crop&q=80&w=400',
      title: 'Labuan Bajo',
      price: 'Rp 3.2jt',
      priceValue: 3200000,
      description: 'Jelajahi keajaiban alam dan pantai yang menakjubkan.',
    ),
    PromoModel(
      destinationCode: 'JOG',
      imageUrl:
          'https://images.unsplash.com/photo-1596402180292-629532d84a7e?auto=format&fit=crop&q=80&w=400',
      title: 'Yogyakarta',
      price: 'Rp 1.8jt',
      priceValue: 1800000,
      description: 'Rasakan warisan budaya dan sejarah di Yogyakarta.',
      badge: 'HOT',
      badgeColor: Colors.deepOrange,
    ),
    PromoModel(
      destinationCode: 'SUB',
      imageUrl:
          'https://images.unsplash.com/photo-1588668214407-6ea9a6d8c272?auto=format&fit=crop&q=80&w=400',
      title: 'Surabaya',
      price: 'Rp 1.2jt',
      priceValue: 1200000,
      description: 'Kota pahlawan dengan kuliner khas dan sejarah.',
    ),
    PromoModel(
      destinationCode: 'KNO',
      imageUrl:
          'https://images.unsplash.com/photo-1559628233-100c798642d4?auto=format&fit=crop&q=80&w=400',
      title: 'Medan',
      price: 'Rp 2.1jt',
      priceValue: 2100000,
      description: 'Pintu gerbang ke Danau Toba dan wisata alam Sumatera.',
      badge: 'NEW',
      badgeColor: Colors.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Hot Deals',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111418),
                ),
              ),
              GestureDetector(
                onTap: () => _showAllDeals(context),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF137FEC),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 24, right: 8, bottom: 20),
            itemCount: 3,
            itemBuilder: (context, index) {
              final promo = promos[index];
              return _buildPromoCard(context: context, promo: promo);
            },
          ),
        ),
      ],
    );
  }

  void _showAllDeals(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              const Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.local_offer, color: Color(0xFF137FEC)),
                    SizedBox(width: 12),
                    Text(
                      'Semua Hot Deals',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Grid of deals
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: promos.length,
                  itemBuilder: (context, index) {
                    final promo = promos[index];
                    return _buildGridPromoCard(context, promo);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGridPromoCard(BuildContext context, PromoModel promo) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _navigateToDestination(context, promo);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Image.network(
                    promo.imageUrl,
                    height: 100,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 100,
                        color: Colors.grey.shade100,
                        child: const Icon(Icons.image_not_supported_outlined),
                      );
                    },
                  ),
                ),
                if (promo.badge != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        promo.badge!,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: promo.badgeColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    promo.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    promo.price,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    promo.description,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDestination(BuildContext context, PromoModel promo) {
    final searchProvider = context.read<SearchProvider>();
    final destination = AirportModel.findByCode(promo.destinationCode);

    if (destination != null) {
      // Set destinasi
      searchProvider.setDestination(destination);

      // Lakukan pencarian
      searchProvider.searchFlights().then((_) {
        if (!context.mounted) return;

        if (searchProvider.searchResults.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FlightListPage()),
          );
        }
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mencari penerbangan ke ${promo.title}...'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildPromoCard({
    required BuildContext context,
    required PromoModel promo,
  }) {
    return GestureDetector(
      onTap: () => _navigateToDestination(context, promo),
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Image.network(
                    promo.imageUrl,
                    height: 144,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 144,
                        width: double.infinity,
                        color: Colors.grey.shade100,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
                if (promo.badge != null)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        promo.badge!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: promo.badgeColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        promo.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111418),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          promo.price,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    promo.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
