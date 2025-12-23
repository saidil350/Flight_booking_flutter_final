import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../widgets/top_header.dart';
import '../widgets/search_card.dart';
import '../widgets/hot_deals_list.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Search Card Section
          const TopHeader(),
          Transform.translate(
            offset: const Offset(0, -40),
            child: const SearchCard(),
          ),

          const SizedBox(height: 32),

          // Hot Deals
          const HotDealsList(),

          const SizedBox(height: 24),

          // Recent Searches dari Provider
          Consumer<SearchProvider>(
            builder: (context, searchProvider, child) {
              final history = searchProvider.searchHistory;

              if (history.isEmpty) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pencarian Terakhir',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111418),
                          ),
                        ),
                        if (history.length > 3)
                          TextButton(
                            onPressed: () => _showAllHistory(context, history),
                            child: const Text(
                              'Lihat Semua',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF137FEC),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Tampilkan maksimal 3 riwayat pencarian terbaru
                    ...history
                        .take(3)
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildRecentSearchItem(
                              context: context,
                              fromCode: item.search.origin.code,
                              toCode: item.search.destination.code,
                              description: item.description,
                              onTap: () => _applySearch(context, item),
                            ),
                          ),
                        ),
                  ],
                ),
              );
            },
          ),

          // Padding for Bottom Nav + extra space
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  /// Menampilkan semua riwayat pencarian
  void _showAllHistory(BuildContext context, List<dynamic> history) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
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
                child: Text(
                  'Riwayat Pencarian',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              // List riwayat
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildRecentSearchItem(
                        context: context,
                        fromCode: item.search.origin.code,
                        toCode: item.search.destination.code,
                        description: item.description,
                        onTap: () {
                          Navigator.pop(context);
                          _applySearch(context, item);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Menerapkan pencarian dari riwayat
  void _applySearch(BuildContext context, dynamic historyItem) {
    final searchProvider = context.read<SearchProvider>();
    final search = historyItem.search;

    // Update semua parameter pencarian
    searchProvider.setOrigin(search.origin);
    searchProvider.setDestination(search.destination);
    searchProvider.setDepartureDate(search.departureDate);
    if (search.returnDate != null) {
      searchProvider.setRoundTrip(true);
      searchProvider.setReturnDate(search.returnDate);
    }
    searchProvider.setPassengerCount(search.passengerCount);
    searchProvider.setFlightClass(search.flightClass);

    // Scroll ke atas untuk menunjukkan SearchCard
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pencarian diperbarui: ${search.origin.code} → ${search.destination.code}',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildRecentSearchItem({
    required BuildContext context,
    required String fromCode,
    required String toCode,
    required String description,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFE3F2FD),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history, color: Color(0xFF137FEC)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        fromCode,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF111418),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_right_alt,
                          size: 16,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        toCode,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF111418),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
