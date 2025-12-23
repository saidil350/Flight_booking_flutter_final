import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../models/booking_model.dart';
import '../models/flight_model.dart';
import 'e_ticket_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController _promoController = TextEditingController();
  bool _isPromoApplied = false;
  String _promoMessage = '';

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingProvider>(
      builder: (context, bookingProvider, child) {
        final booking = bookingProvider.currentBooking;

        if (booking == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Checkout')),
            body: const Center(child: Text('Tidak ada booking yang dipilih')),
          );
        }

        final flight = booking.flight;

        return Scaffold(
          backgroundColor: const Color(0xFFF6F7F8),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.black,
                size: 20,
              ),
              onPressed: () {
                bookingProvider.resetCurrentBooking();
                Navigator.pop(context);
              },
            ),
            centerTitle: true,
            title: Text(
              'Checkout',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF111418),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Flight Summary Card
                  _buildFlightSummaryCard(flight, booking),
                  const SizedBox(height: 32),

                  // Payment Methods Header
                  Text(
                    'Metode Pembayaran',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111418),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Payment Options
                  _buildPaymentOption(
                    context: context,
                    label: 'Mastercard',
                    sublabel: '•••• 8842',
                    value: PaymentMethod.mastercard,
                    icon: Icons.credit_card_rounded,
                    selectedMethod: bookingProvider.selectedPaymentMethod,
                    onTap: () => bookingProvider.setPaymentMethod(
                      PaymentMethod.mastercard,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPaymentOption(
                    context: context,
                    label: 'Gopay',
                    sublabel: '',
                    value: PaymentMethod.gopay,
                    icon: Icons.account_balance_wallet_rounded,
                    selectedMethod: bookingProvider.selectedPaymentMethod,
                    onTap: () =>
                        bookingProvider.setPaymentMethod(PaymentMethod.gopay),
                  ),
                  const SizedBox(height: 12),
                  _buildPaymentOption(
                    context: context,
                    label: 'Transfer Bank',
                    sublabel: 'BCA / Mandiri / BRI',
                    value: PaymentMethod.bankTransfer,
                    icon: Icons.account_balance_rounded,
                    selectedMethod: bookingProvider.selectedPaymentMethod,
                    onTap: () => bookingProvider.setPaymentMethod(
                      PaymentMethod.bankTransfer,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Add New Card Button
                  GestureDetector(
                    onTap: () => _showAddCardDialog(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_card_rounded,
                            color: Color(0xFF57636C),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tambah Kartu Baru',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF57636C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Promo Code
                  Text(
                    'Kode Promo',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111418),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _isPromoApplied
                                  ? const Color(0xFF22C55E)
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: TextField(
                            controller: _promoController,
                            enabled: !_isPromoApplied,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'Masukkan kode',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                color: Colors.grey.shade400,
                              ),
                              border: InputBorder.none,
                              icon: Icon(
                                _isPromoApplied
                                    ? Icons.check_circle
                                    : Icons.local_offer_outlined,
                                color: _isPromoApplied
                                    ? const Color(0xFF22C55E)
                                    : Colors.grey.shade400,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isPromoApplied
                            ? () => _clearPromo(bookingProvider)
                            : () => _applyPromo(bookingProvider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isPromoApplied
                              ? Colors.red.shade400
                              : const Color(0xFF111418),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                        ),
                        child: Text(
                          _isPromoApplied ? 'Hapus' : 'Pakai',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Promo message
                  if (_promoMessage.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _promoMessage,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: _isPromoApplied
                            ? const Color(0xFF22C55E)
                            : Colors.red.shade400,
                      ),
                    ),
                  ],

                  // Available promo codes hint
                  const SizedBox(height: 8),
                  Text(
                    'Coba: DISKON10, DISKON20, HEMAT50K, HEMAT100K',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: Colors.grey.shade400,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 120), // Spacing for bottom bar
                ],
              ),
            ),
          ),
          bottomSheet: _buildBottomSheet(context, bookingProvider, flight),
        );
      },
    );
  }

  Widget _buildFlightSummaryCard(dynamic flight, dynamic booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.flight_takeoff_rounded,
                color: Color(0xFF137FEC),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Sekali Jalan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        'Ubah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF137FEC),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${flight.origin.code}  ➔  ${flight.destination.code}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111418),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatFlightDateTime(flight.departureTime),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        FlightClassHelper.getDisplayName(flight.flightClass),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF111418),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• ${flight.isDirect ? "Langsung" : "Transit"}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Destination Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              _getDestinationImage(flight.destination.code),
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required BuildContext context,
    required String label,
    required String sublabel,
    required PaymentMethod value,
    required IconData icon,
    required PaymentMethod selectedMethod,
    required VoidCallback onTap,
  }) {
    final isSelected = selectedMethod == value;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF137FEC) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: Colors.grey.shade700, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF111418),
                    ),
                  ),
                  if (sublabel.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      sublabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF137FEC)
                      : Colors.grey.shade300,
                  width: isSelected ? 5 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheet(
    BuildContext context,
    BookingProvider bookingProvider,
    dynamic flight,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Subtotal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  flight.priceFormatted,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111418),
                  ),
                ),
              ],
            ),

            // Discount row (if applied)
            if (bookingProvider.discountAmount > 0) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Diskon (${bookingProvider.promoCode})',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFF22C55E),
                    ),
                  ),
                  Text(
                    '- ${_formatPrice(bookingProvider.discountAmount)}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF22C55E),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 12),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL HARGA',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade500,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      bookingProvider.totalPriceFormatted,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111418),
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: bookingProvider.isProcessing
                      ? null
                      : () => _processPayment(context, bookingProvider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF137FEC),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: bookingProvider.isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Bayar Sekarang',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.lock_outline_rounded, size: 16),
                          ],
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _applyPromo(BookingProvider bookingProvider) {
    final code = _promoController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _promoMessage = 'Masukkan kode promo';
        _isPromoApplied = false;
      });
      return;
    }

    final success = bookingProvider.applyPromoCode(code);
    setState(() {
      _isPromoApplied = success;
      _promoMessage = success
          ? 'Promo berhasil diterapkan! Hemat ${_formatPrice(bookingProvider.discountAmount)}'
          : 'Kode promo tidak valid';
    });
  }

  void _clearPromo(BookingProvider bookingProvider) {
    bookingProvider.clearPromoCode();
    _promoController.clear();
    setState(() {
      _isPromoApplied = false;
      _promoMessage = '';
    });
  }

  Future<void> _processPayment(
    BuildContext context,
    BookingProvider bookingProvider,
  ) async {
    final confirmedBooking = await bookingProvider.processPayment();

    if (!context.mounted) return;

    if (confirmedBooking != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Pembayaran Berhasil!'),
          backgroundColor: const Color(0xFF22C55E),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ETicketPage()),
      );
    }
  }

  void _showAddCardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Tambah Kartu Baru',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Nomor Kartu',
                  hintText: '1234 5678 9012 3456',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: 'MM/YY',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      obscureText: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Kartu berhasil ditambahkan'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF137FEC),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  String _formatFlightDateTime(DateTime dateTime) {
    const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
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
    final time =
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    return '${days[dateTime.weekday % 7]}, ${dateTime.day} ${months[dateTime.month - 1]} • $time';
  }

  String _formatPrice(int price) {
    final formatted = price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  String _getDestinationImage(String code) {
    final images = {
      'DPS':
          'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&q=80&w=200&h=150',
      'CGK':
          'https://images.unsplash.com/photo-1555899434-94d1368aa7af?auto=format&fit=crop&q=80&w=200&h=150',
      'SUB':
          'https://images.unsplash.com/photo-1588668214407-6ea9a6d8c272?auto=format&fit=crop&q=80&w=200&h=150',
      'JOG':
          'https://images.unsplash.com/photo-1596402180292-629532d84a7e?auto=format&fit=crop&q=80&w=200&h=150',
      'KNO':
          'https://images.unsplash.com/photo-1559628233-100c798642d4?auto=format&fit=crop&q=80&w=200&h=150',
    };
    return images[code] ?? images['DPS']!;
  }
}
