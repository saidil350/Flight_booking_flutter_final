import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../providers/search_provider.dart';
import '../models/booking_model.dart';
import '../models/flight_model.dart';
import 'flight_details_page.dart';
import 'e_ticket_page.dart';

class TicketHistoryPage extends StatefulWidget {
  final VoidCallback? onBackTap;

  const TicketHistoryPage({super.key, this.onBackTap});

  @override
  State<TicketHistoryPage> createState() => _TicketHistoryPageState();
}

class _TicketHistoryPageState extends State<TicketHistoryPage> {
  String _selectedTab = 'Akan Datang';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F7F8).withValues(alpha: 0.95),
        elevation: 0,
        leading: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Color(0xFF111418),
              ),
              onPressed: widget.onBackTap ?? () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        title: const Text(
          'Tiket Saya',
          style: TextStyle(
            color: Color(0xFF111418),
            fontWeight: FontWeight.bold,
            fontSize: 18,
            fontFamily: 'Inter',
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildSegmentedControl(),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<BookingProvider>(
              builder: (context, bookingProvider, child) {
                final bookings = _selectedTab == 'Akan Datang'
                    ? bookingProvider.upcomingBookings
                    : bookingProvider.historyBookings;

                if (bookings.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _buildTicketCard(context, bookings[index]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _selectedTab == 'Akan Datang'
                ? Icons.flight_takeoff_rounded
                : Icons.history,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            _selectedTab == 'Akan Datang'
                ? 'Belum ada tiket mendatang'
                : 'Belum ada riwayat tiket',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedTab == 'Akan Datang'
                ? 'Pesan penerbangan pertama Anda!'
                : 'Riwayat perjalanan akan muncul di sini',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      height: 48,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [_buildTabButton('Akan Datang'), _buildTabButton('Riwayat')],
      ),
    );
  }

  Widget _buildTabButton(String text) {
    final bool isSelected = _selectedTab == text;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = text;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 1,
                      offset: const Offset(0, 1),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? const Color(0xFF137FEC) : Colors.grey[500],
              fontFamily: 'Inter',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTicketCard(BuildContext context, BookingModel booking) {
    final flight = booking.flight;
    final isActive = BookingStatusHelper.isActive(booking.status);
    final isHistory = !isActive;
    final isCancelled = booking.status == BookingStatus.cancelled;

    // Status colors
    Color statusColor;
    Color statusBgColor;
    String statusText = BookingStatusHelper.getDisplayName(booking.status);

    switch (booking.status) {
      case BookingStatus.confirmed:
        statusColor = const Color(0xFF137FEC);
        statusBgColor = const Color(0xFF137FEC).withValues(alpha: 0.1);
        statusText = 'Aktif';
        break;
      case BookingStatus.pending:
        statusColor = Colors.orange;
        statusBgColor = Colors.orange.withValues(alpha: 0.1);
        break;
      case BookingStatus.completed:
        statusColor = Colors.green.shade700;
        statusBgColor = Colors.green.shade100;
        break;
      case BookingStatus.cancelled:
        statusColor = Colors.red.shade700;
        statusBgColor = Colors.red.shade100;
        break;
    }

    // Apply grayscale filter for history items
    final bool isGrayscale = isHistory;

    return ColorFiltered(
      colorFilter: isGrayscale
          ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
          : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          children: [
            // TOP SECTION
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                children: [
                  // Airline Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Image.network(
                                flight.airline.logoUrl,
                                errorBuilder: (c, o, s) => Icon(
                                  Icons.flight,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                flight.airline.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[500],
                                  fontFamily: 'Inter',
                                ),
                              ),
                              Text(
                                'Flight ${flight.flightNumber}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey[400],
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusBgColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Flight Path
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Origin
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            flight.origin.code,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF111418),
                              letterSpacing: -0.5,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Text(
                            flight.origin.city,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[400],
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),

                      // Visual Path
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  // Start Dot
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isActive
                                            ? const Color(0xFF137FEC)
                                            : Colors.grey[400]!,
                                        width: 2,
                                      ),
                                      color: Colors.white,
                                    ),
                                  ),
                                  // Left Dash
                                  Expanded(
                                    child: CustomPaint(
                                      painter: DashedLinePainter(
                                        color: Colors.grey[300]!,
                                      ),
                                    ),
                                  ),
                                  // Plane Icon
                                  RotatedBox(
                                    quarterTurns: 1,
                                    child: Icon(
                                      Icons.flight,
                                      color: isActive
                                          ? const Color(0xFF137FEC)
                                          : Colors.grey[400],
                                      size: 20,
                                    ),
                                  ),
                                  // Right Dash
                                  Expanded(
                                    child: CustomPaint(
                                      painter: DashedLinePainter(
                                        color: Colors.grey[300]!,
                                      ),
                                    ),
                                  ),
                                  // End Dot
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isActive
                                          ? const Color(0xFF137FEC)
                                          : Colors.grey[400]!,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                flight.durationFormatted,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Destination
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            flight.destination.code,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF111418),
                              letterSpacing: -0.5,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Text(
                            flight.destination.city,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[400],
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  if (isActive) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildInfoColumn(
                          'Tanggal',
                          _formatShortDate(flight.departureTime),
                          CrossAxisAlignment.start,
                        ),
                        _buildInfoColumn(
                          'Keberangkatan',
                          _formatTime(flight.departureTime),
                          CrossAxisAlignment.center,
                        ),
                        _buildInfoColumn(
                          'Gate',
                          flight.departureGate,
                          CrossAxisAlignment.end,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // CUTOUT / TEAR LINE
            SizedBox(
              height: 24,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Dashed Line
                  Row(
                    children: List.generate(
                      20,
                      (index) => Expanded(
                        child: Container(
                          height: 1,
                          color: index % 2 == 0
                              ? Colors.grey[300]
                              : Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                  // Left Cutout
                  Positioned(
                    left: -12,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF6F7F8),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  // Right Cutout
                  Positioned(
                    right: -12,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF6F7F8),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // BOTTOM SECTION
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFAFAFA),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  isActive
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kelas',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                                fontFamily: 'Inter',
                              ),
                            ),
                            Text(
                              FlightClassHelper.getDisplayName(
                                flight.flightClass,
                              ),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111418),
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                  isActive
                      ? ElevatedButton.icon(
                          onPressed: () => _viewTicket(context, booking),
                          icon: const Icon(Icons.qr_code, size: 18),
                          label: const Text('Lihat Tiket'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF137FEC),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        )
                      : Expanded(
                          child: OutlinedButton(
                            onPressed: () => isCancelled
                                ? _showDetails(context, booking)
                                : _bookAgain(context, booking),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey[300]!),
                              foregroundColor: Colors.grey[700],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              isCancelled ? 'Lihat Detail' : 'Pesan Lagi',
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(
    String label,
    String value,
    CrossAxisAlignment alignment,
  ) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[400],
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111418),
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }

  void _viewTicket(BuildContext context, BookingModel booking) {
    // Set current booking untuk menampilkan di ETicketPage
    final bookingProvider = context.read<BookingProvider>();
    bookingProvider.setCurrentBooking(booking);

    // Navigasi ke ETicketPage
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ETicketPage()),
    );
  }

  void _bookAgain(BuildContext context, BookingModel booking) {
    final searchProvider = context.read<SearchProvider>();
    final flight = booking.flight;

    // Set search parameters dari booking sebelumnya
    searchProvider.setOrigin(flight.origin);
    searchProvider.setDestination(flight.destination);
    searchProvider.setFlightClass(flight.flightClass);

    // Navigasi ke flight details
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FlightDetailsPage()),
    );
  }

  void _showDetails(BuildContext context, BookingModel booking) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              const Text(
                'Detail Booking Dibatalkan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Kode Booking', booking.bookingCode),
              _buildDetailRow(
                'Rute',
                '${booking.flight.origin.code} → ${booking.flight.destination.code}',
              ),
              _buildDetailRow(
                'Tanggal',
                _formatDate(booking.flight.departureTime),
              ),
              _buildDetailRow('Status', 'Dibatalkan'),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _bookAgain(context, booking);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF137FEC),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Pesan Ulang Rute Ini',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatShortDate(DateTime date) {
    const months = [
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
    return '${date.day} ${months[date.month - 1]}';
  }

  String _formatDate(DateTime date) {
    const months = [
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class DashedLinePainter extends CustomPainter {
  final Color color;
  DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    double dashWidth = 5;
    double dashSpace = 3;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
