import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/airport_model.dart';
import '../models/flight_model.dart';
import '../providers/search_provider.dart';
import '../pages/flight_list_page.dart';

class SearchCard extends StatefulWidget {
  const SearchCard({super.key});

  @override
  State<SearchCard> createState() => _SearchCardState();
}

class _SearchCardState extends State<SearchCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _swapAnimationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _swapAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(
        parent: _swapAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _swapAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchProvider>(
      builder: (context, searchProvider, child) {
        final search = searchProvider.currentSearch;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            final horizontalPadding = isWide ? 32.0 : 20.0;

            return Container(
              margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Route Inputs with Swap Button
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Column(
                        children: [
                          _buildLocationInput(
                            icon: Icons.flight_takeoff_rounded,
                            label: 'Dari',
                            airport: search.origin,
                            onTap: () =>
                                _showAirportPicker(context, isOrigin: true),
                          ),
                          const SizedBox(height: 12),
                          _buildLocationInput(
                            icon: Icons.flight_land_rounded,
                            label: 'Ke',
                            airport: search.destination,
                            onTap: () =>
                                _showAirportPicker(context, isOrigin: false),
                          ),
                        ],
                      ),
                      // Swap Button
                      Positioned(
                        right: 16,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: GestureDetector(
                            onTap: () => _handleSwap(searchProvider),
                            child: AnimatedBuilder(
                              animation: _rotationAnimation,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _rotationAnimation.value * 3.14159,
                                  child: child,
                                );
                              },
                              child: Container(
                                height: 44,
                                width: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.08,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.swap_vert_rounded,
                                  color: Color(0xFF137FEC),
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Date Inputs
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateInput(
                          'Pergi',
                          search.departureDateFormatted,
                          () => _selectDate(context, isReturn: false),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDateInput(
                          'Pulang',
                          search.isRoundTrip
                              ? search.returnDateFormatted
                              : 'Tambah',
                          () => _selectDate(context, isReturn: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Travelers & Class
                  GestureDetector(
                    onTap: () => _showTravelerClassPicker(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.person_outline_rounded,
                                color: Colors.grey.shade600,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                search.passengerDescription,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: Color(0xFF111418),
                                ),
                              ),
                              Container(
                                height: 20,
                                width: 1,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                color: Colors.grey.shade300,
                              ),
                              Text(
                                FlightClassHelper.getEnglishName(
                                  search.flightClass,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.grey.shade500,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Search Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: searchProvider.isLoading
                          ? null
                          : () => _handleSearch(context, searchProvider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF137FEC),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: searchProvider.isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_rounded, size: 22),
                                SizedBox(width: 10),
                                Text(
                                  'Cari Penerbangan',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Handle swap dengan animasi
  void _handleSwap(SearchProvider provider) {
    _swapAnimationController.forward(from: 0);
    provider.swapOriginDestination();
  }

  /// Handle pencarian dan navigasi ke halaman list
  Future<void> _handleSearch(
    BuildContext context,
    SearchProvider provider,
  ) async {
    await provider.searchFlights();

    if (!context.mounted) return;

    // Jika ada hasil pencarian, navigasi ke flight list
    if (provider.searchResults.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const FlightListPage()),
      );
    }
  }

  Widget _buildLocationInput({
    required IconData icon,
    required String label,
    required AirportModel airport,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey.shade500, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    airport.displayName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111418),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                airport.code,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateInput(String label, String date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              date,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111418),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tampilkan bottom sheet untuk memilih bandara
  void _showAirportPicker(BuildContext context, {required bool isOrigin}) {
    final searchProvider = context.read<SearchProvider>();
    final airports = AirportModel.getIndonesianAirports();
    final currentSelection = isOrigin
        ? searchProvider.currentSearch.origin
        : searchProvider.currentSearch.destination;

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
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  isOrigin ? 'Pilih Kota Asal' : 'Pilih Kota Tujuan',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              // List bandara
              Expanded(
                child: ListView.builder(
                  itemCount: airports.length,
                  itemBuilder: (context, index) {
                    final airport = airports[index];
                    final isSelected = airport.code == currentSelection.code;

                    return ListTile(
                      onTap: () {
                        if (isOrigin) {
                          searchProvider.setOrigin(airport);
                        } else {
                          searchProvider.setDestination(airport);
                        }
                        Navigator.pop(context);
                      },
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF137FEC).withValues(alpha: 0.1)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            airport.code,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? const Color(0xFF137FEC)
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        airport.city,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF137FEC)
                              : const Color(0xFF111418),
                        ),
                      ),
                      subtitle: Text(
                        airport.fullName,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: Color(0xFF137FEC),
                            )
                          : null,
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

  /// Tampilkan date picker
  Future<void> _selectDate(
    BuildContext context, {
    required bool isReturn,
  }) async {
    final searchProvider = context.read<SearchProvider>();
    final now = DateTime.now();
    final initialDate = isReturn
        ? (searchProvider.currentSearch.returnDate ??
              now.add(const Duration(days: 7)))
        : searchProvider.currentSearch.departureDate;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: isReturn ? searchProvider.currentSearch.departureDate : now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF137FEC),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      if (isReturn) {
        searchProvider.setRoundTrip(true);
        searchProvider.setReturnDate(pickedDate);
      } else {
        searchProvider.setDepartureDate(pickedDate);
      }
    }
  }

  /// Tampilkan bottom sheet untuk memilih traveler & class
  void _showTravelerClassPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Consumer<SearchProvider>(
              builder: (context, provider, _) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Jumlah Penumpang
                      const Text(
                        'Jumlah Penumpang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          IconButton(
                            onPressed: provider.currentSearch.passengerCount > 1
                                ? () => provider.setPassengerCount(
                                    provider.currentSearch.passengerCount - 1,
                                  )
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: const Color(0xFF137FEC),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              '${provider.currentSearch.passengerCount}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: provider.currentSearch.passengerCount < 9
                                ? () => provider.setPassengerCount(
                                    provider.currentSearch.passengerCount + 1,
                                  )
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: const Color(0xFF137FEC),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Kelas Penerbangan
                      const Text(
                        'Kelas Penerbangan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        children: FlightClass.values.map((flightClass) {
                          final isSelected =
                              provider.currentSearch.flightClass == flightClass;
                          return ChoiceChip(
                            label: Text(
                              FlightClassHelper.getDisplayName(flightClass),
                            ),
                            selected: isSelected,
                            onSelected: (_) =>
                                provider.setFlightClass(flightClass),
                            selectedColor: const Color(
                              0xFF137FEC,
                            ).withValues(alpha: 0.2),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? const Color(0xFF137FEC)
                                  : Colors.grey.shade700,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Tombol Selesai
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF137FEC),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Selesai',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
