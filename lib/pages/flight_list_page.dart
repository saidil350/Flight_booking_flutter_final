import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../models/flight_model.dart';
import 'flight_details_page.dart';

class FlightListPage extends StatelessWidget {
  const FlightListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Consumer<SearchProvider>(
        builder: (context, searchProvider, child) {
          final search = searchProvider.currentSearch;
          final flights = searchProvider.searchResults;

          return CustomScrollView(
            slivers: [
              // App Bar dengan header info
              _buildSliverAppBar(context, search),

              // Filter & Sort Bar
              SliverToBoxAdapter(
                child: _buildFilterSortBar(context, flights.length),
              ),

              // Flight List
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final flight = flights[index];
                    return _buildFlightCard(context, flight, searchProvider);
                  }, childCount: flights.length),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, search) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agt',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final dateStr =
        '${months[search.departureDate.month - 1]} ${search.departureDate.day}';
    final passengerStr =
        '${search.passengerCount} ${search.passengerCount == 1 ? "Traveler" : "Travelers"}';

    return SliverAppBar(
      expandedHeight: 140,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFF137FEC),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 56),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${search.origin.code} → ${search.destination.code}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              '$dateStr • $passengerStr',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSortBar(BuildContext context, int resultCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                _showFilterDialog(context);
              },
              icon: const Icon(Icons.filter_list, size: 18),
              label: Text(
                'Filter',
                style: GoogleFonts.plusJakartaSans(fontSize: 14),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                _showSortDialog(context);
              },
              icon: const Icon(Icons.sort, size: 18),
              label: Text(
                'Sort',
                style: GoogleFonts.plusJakartaSans(fontSize: 14),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$resultCount Results',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightCard(
    BuildContext context,
    FlightModel flight,
    SearchProvider searchProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          searchProvider.selectFlight(flight);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FlightDetailsPage()),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Airline + Badge
              Row(
                children: [
                  // Airline Logo
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: flight.airline.logoUrl.isNotEmpty
                          ? Image.network(
                              flight.airline.logoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    Icons.flight,
                                    color: Colors.grey[400],
                                    size: 24,
                                  ),
                            )
                          : Icon(
                              Icons.flight,
                              color: Colors.grey[400],
                              size: 24,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Airline Name + Aircraft
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          flight.airline.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111418),
                          ),
                        ),
                        Text(
                          flight.aircraft,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge
                  if (flight.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getBadgeColor(flight.badge!),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        flight.badge!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Flight Time Info
              Row(
                children: [
                  // Departure
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatTime(flight.departureTime),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111418),
                          ),
                        ),
                        Text(
                          flight.origin.code,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Flight Duration & Status
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Text(
                          flight.durationFormatted,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF137FEC),
                                      const Color(
                                        0xFF137FEC,
                                      ).withValues(alpha: 0.3),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFF137FEC),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.flight,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(
                                        0xFF137FEC,
                                      ).withValues(alpha: 0.3),
                                      const Color(0xFF137FEC),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          flight.isDirect
                              ? 'Direct'
                              : '1 Stop (${flight.transitCity})',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: flight.isDirect
                                ? Colors.green[600]
                                : Colors.orange[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Arrival
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatTime(flight.arrivalTime),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111418),
                          ),
                        ),
                        Text(
                          flight.destination.code,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Amenities & Price
              Row(
                children: [
                  // Amenities Icons
                  if (flight.hasBaggage)
                    _buildAmenityIcon(
                      Icons.luggage,
                      '${flight.checkedBaggageKg}kg',
                    ),
                  if (flight.hasBaggage) const SizedBox(width: 12),
                  if (flight.hasMeal) _buildAmenityIcon(Icons.fastfood, 'Meal'),
                  if (flight.hasMeal) const SizedBox(width: 12),
                  if (flight.hasWifi) _buildAmenityIcon(Icons.wifi, 'Wi-Fi'),

                  const Spacer(),

                  // Price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        flight.priceFormatted,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF137FEC),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          searchProvider.selectFlight(flight);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FlightDetailsPage(),
                            ),
                          );
                        },
                        icon: const Text('Details'),
                        label: const Icon(Icons.chevron_right, size: 16),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmenityIcon(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Color _getBadgeColor(String badge) {
    switch (badge) {
      case 'BEST VALUE':
        return const Color(0xFF10B981); // Green
      case 'CHEAPEST':
        return const Color(0xFFEF4444); // Red
      case 'FASTEST':
        return const Color(0xFFF59E0B); // Orange
      default:
        return Colors.blue;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Filter Penerbangan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Direct Flights Only'),
                        trailing: Switch(
                          value: false,
                          onChanged: (value) {},
                          activeColor: const Color(0xFF137FEC),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('With Wi-Fi'),
                        trailing: Switch(
                          value: false,
                          onChanged: (value) {},
                          activeColor: const Color(0xFF137FEC),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSortDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Urutkan Berdasarkan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Harga Terendah'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Durasi Tercepat'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Keberangkatan Paling Awal'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
