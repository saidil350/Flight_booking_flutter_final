import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../providers/user_provider.dart';
import '../models/flight_model.dart';
import 'checkout_page.dart';

/// Status kursi
enum SeatStatus { available, occupied, selected }

/// Model untuk kursi
class SeatModel {
  final String row;
  final String column;
  final SeatStatus status;
  final bool isWindow;
  final bool isAisle;
  final bool isExitRow;
  final FlightClass seatClass;

  const SeatModel({
    required this.row,
    required this.column,
    this.status = SeatStatus.available,
    this.isWindow = false,
    this.isAisle = false,
    this.isExitRow = false,
    required this.seatClass,
  });

  String get seatNumber => '$row$column';

  SeatModel copyWith({SeatStatus? status}) {
    return SeatModel(
      row: row,
      column: column,
      status: status ?? this.status,
      isWindow: isWindow,
      isAisle: isAisle,
      isExitRow: isExitRow,
      seatClass: seatClass,
    );
  }
}

class SeatSelectionPage extends StatefulWidget {
  const SeatSelectionPage({super.key});

  @override
  State<SeatSelectionPage> createState() => _SeatSelectionPageState();
}

class _SeatSelectionPageState extends State<SeatSelectionPage> {
  String? _selectedSeat;
  FlightClass _selectedSeatClass = FlightClass.economy;

  // Kursi yang sudah terisi (simulasi)
  final Set<String> _occupiedSeats = {
    '1A',
    '1F',
    '2A',
    '2B',
    '3B',
    '3C',
    '4A',
    '4B',
    '4C',
    '5D',
    '5E',
    '5F',
  };

  @override
  void initState() {
    super.initState();
    final bookingProvider = context.read<BookingProvider>();
    final currentBooking = bookingProvider.currentBooking;
    if (currentBooking != null) {
      _selectedSeatClass = currentBooking.flight.flightClass;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingProvider>(
      builder: (context, bookingProvider, child) {
        final booking = bookingProvider.currentBooking;
        if (booking == null) {
          return const Scaffold(
            body: Center(child: Text('Booking tidak ditemukan')),
          );
        }

        final flight = booking.flight;
        final user = context.read<UserProvider>().user;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF111418)),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Pilih Kursi',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111418),
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              // Flight info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  '${flight.origin.code} → ${flight.destination.code} • ${flight.flightNumber}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Legend
              _buildLegend(),
              const SizedBox(height: 16),

              // Seat Map
              Expanded(
                child: SingleChildScrollView(child: _buildSeatMap(flight)),
              ),

              // Bottom Section
              _buildBottomSection(user.name, flight.priceFormatted),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLegendItem('Tersedia', SeatStatus.available),
          const SizedBox(width: 24),
          _buildLegendItem('Terisi', SeatStatus.occupied),
          const SizedBox(width: 24),
          _buildLegendItem('Dipilih', SeatStatus.selected),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, SeatStatus status) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: _getSeatColor(status),
            borderRadius: BorderRadius.circular(4),
            border: status == SeatStatus.available
                ? Border.all(color: Colors.grey.shade300)
                : null,
          ),
          child: status == SeatStatus.selected
              ? const Icon(Icons.check, color: Colors.white, size: 16)
              : null,
        ),
        const SizedBox(width: 8),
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

  Color _getSeatColor(SeatStatus status) {
    switch (status) {
      case SeatStatus.available:
        return Colors.white;
      case SeatStatus.occupied:
        return Colors.grey.shade300;
      case SeatStatus.selected:
        return const Color(0xFF137FEC);
    }
  }

  Widget _buildSeatMap(FlightModel flight) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Airplane nose
          Container(
            margin: const EdgeInsets.only(bottom: 24),
            child: Icon(Icons.flight, size: 48, color: Colors.grey.shade400),
          ),

          // Business Class Section
          _buildClassSection('BUSINESS CLASS', _buildBusinessSeats()),

          const SizedBox(height: 16),

          // Exit Row Divider
          _buildExitRowDivider(),

          const SizedBox(height: 16),

          // Economy Class Section
          _buildClassSection('ECONOMY CLASS', _buildEconomySeats()),
        ],
      ),
    );
  }

  Widget _buildClassSection(String title, Widget seats) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF137FEC),
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 16),
        seats,
      ],
    );
  }

  Widget _buildBusinessSeats() {
    return Column(
      children: [
        // Column labels
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildColumnLabel('A'),
            _buildColumnLabel('B'),
            const SizedBox(width: 40), // Aisle
            _buildColumnLabel('E'),
            _buildColumnLabel('F'),
          ],
        ),
        const SizedBox(height: 8),
        // Rows 1-2
        for (int row = 1; row <= 2; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSeat(row.toString(), 'A', FlightClass.business),
                _buildSeat(row.toString(), 'B', FlightClass.business),
                _buildRowNumber(row.toString()),
                _buildSeat(row.toString(), 'E', FlightClass.business),
                _buildSeat(row.toString(), 'F', FlightClass.business),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildEconomySeats() {
    return Column(
      children: [
        // Column labels
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildColumnLabel('A'),
            _buildColumnLabel('B'),
            _buildColumnLabel('C'),
            const SizedBox(width: 40), // Aisle
            _buildColumnLabel('D'),
            _buildColumnLabel('E'),
            _buildColumnLabel('F'),
          ],
        ),
        const SizedBox(height: 8),
        // Rows 3-8
        for (int row = 3; row <= 8; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSeat(row.toString(), 'A', FlightClass.economy),
                _buildSeat(row.toString(), 'B', FlightClass.economy),
                _buildSeat(row.toString(), 'C', FlightClass.economy),
                _buildRowNumber(row.toString()),
                _buildSeat(row.toString(), 'D', FlightClass.economy),
                _buildSeat(row.toString(), 'E', FlightClass.economy),
                _buildSeat(row.toString(), 'F', FlightClass.economy),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildColumnLabel(String label) {
    return SizedBox(
      width: 44,
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[500],
          ),
        ),
      ),
    );
  }

  Widget _buildRowNumber(String row) {
    return SizedBox(
      width: 40,
      child: Center(
        child: Text(
          row,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.grey[400],
          ),
        ),
      ),
    );
  }

  Widget _buildSeat(String row, String column, FlightClass seatClass) {
    final seatNumber = '$row$column';
    final isOccupied = _occupiedSeats.contains(seatNumber);
    final isSelected = _selectedSeat == seatNumber;

    SeatStatus status;
    if (isSelected) {
      status = SeatStatus.selected;
    } else if (isOccupied) {
      status = SeatStatus.occupied;
    } else {
      status = SeatStatus.available;
    }

    final bool canSelect = !isOccupied;

    return GestureDetector(
      onTap: canSelect
          ? () {
              setState(() {
                if (_selectedSeat == seatNumber) {
                  _selectedSeat = null;
                } else {
                  _selectedSeat = seatNumber;
                  _selectedSeatClass = seatClass;
                }
              });
            }
          : null,
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: _getSeatColor(status),
          borderRadius: BorderRadius.circular(8),
          border: status == SeatStatus.available
              ? Border.all(color: Colors.grey.shade300)
              : null,
          boxShadow: status == SeatStatus.selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF137FEC).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: status == SeatStatus.selected
              ? const Icon(Icons.check, color: Colors.white, size: 20)
              : status == SeatStatus.available
              ? Text(
                  seatNumber,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildExitRowDivider() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.shade300,
                    style: BorderStyle.solid,
                  ),
                ),
              ),
              child: CustomPaint(
                painter: DashedLinePainter(color: Colors.grey.shade300),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'EXIT ROW',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(
            child: CustomPaint(
              painter: DashedLinePainter(color: Colors.grey.shade300),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection(String passengerName, String price) {
    final bookingProvider = context.read<BookingProvider>();
    final booking = bookingProvider.currentBooking;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Passenger & Seat Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Penumpang',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    passengerName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111418),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Kursi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        _selectedSeat ?? '-',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _selectedSeat != null
                              ? const Color(0xFF137FEC)
                              : Colors.grey,
                        ),
                      ),
                      if (_selectedSeat != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          FlightClassHelper.getDisplayName(_selectedSeatClass),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Total Price & Confirm Button
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Harga',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111418),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: ElevatedButton(
                  onPressed: _selectedSeat != null
                      ? () => _confirmSelection(booking!)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF137FEC),
                    disabledBackgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Konfirmasi Pilihan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmSelection(booking) {
    if (_selectedSeat == null) return;

    final bookingProvider = context.read<BookingProvider>();

    // Update seat number di booking
    bookingProvider.updateSeatNumber(_selectedSeat!);

    // Navigasi ke checkout
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const CheckoutPage()),
    );
  }
}

/// Custom painter untuk garis putus-putus
class DashedLinePainter extends CustomPainter {
  final Color color;

  DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
