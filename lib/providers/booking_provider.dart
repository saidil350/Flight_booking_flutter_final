import 'package:flutter/foundation.dart';
import '../models/airport_model.dart';
import '../models/booking_model.dart';
import '../models/flight_model.dart';
import '../models/user_model.dart';

/// Provider untuk mengelola booking dan riwayat tiket
class BookingProvider extends ChangeNotifier {
  List<BookingModel> _bookings = [];
  BookingModel? _currentBooking;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.mastercard;
  String _promoCode = '';
  int _discountAmount = 0;
  bool _isProcessing = false;

  /// Daftar semua booking
  List<BookingModel> get bookings => _bookings;

  /// Booking yang sedang diproses
  BookingModel? get currentBooking => _currentBooking;

  /// Metode pembayaran yang dipilih
  PaymentMethod get selectedPaymentMethod => _selectedPaymentMethod;

  /// Kode promo yang dimasukkan
  String get promoCode => _promoCode;

  /// Jumlah diskon
  int get discountAmount => _discountAmount;

  /// Status proses pembayaran
  bool get isProcessing => _isProcessing;

  /// Tiket yang akan datang (status aktif/pending)
  List<BookingModel> get upcomingBookings =>
      _bookings.where((b) => BookingStatusHelper.isActive(b.status)).toList()
        ..sort(
          (a, b) => a.flight.departureTime.compareTo(b.flight.departureTime),
        );

  /// Riwayat tiket (selesai/dibatalkan)
  List<BookingModel> get historyBookings =>
      _bookings.where((b) => !BookingStatusHelper.isActive(b.status)).toList()
        ..sort((a, b) => b.bookingDate.compareTo(a.bookingDate));

  /// Set metode pembayaran
  void setPaymentMethod(PaymentMethod method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  /// Set kode promo
  void setPromoCode(String code) {
    _promoCode = code;
    notifyListeners();
  }

  /// Validasi dan terapkan kode promo
  bool applyPromoCode(String code) {
    // Simulasi validasi kode promo
    final validCodes = {
      'DISKON10': 0.10,
      'DISKON20': 0.20,
      'HEMAT50K': 50000,
      'HEMAT100K': 100000,
    };

    if (validCodes.containsKey(code.toUpperCase())) {
      _promoCode = code.toUpperCase();
      final discount = validCodes[code.toUpperCase()]!;

      if (discount < 1) {
        // Persentase diskon
        _discountAmount = ((_currentBooking?.flight.price ?? 0) * discount)
            .toInt();
      } else {
        // Nominal diskon
        _discountAmount = discount.toInt();
      }

      notifyListeners();
      return true;
    }

    _promoCode = '';
    _discountAmount = 0;
    notifyListeners();
    return false;
  }

  /// Hapus kode promo
  void clearPromoCode() {
    _promoCode = '';
    _discountAmount = 0;
    notifyListeners();
  }

  /// Hitung total harga setelah diskon
  int get calculatedTotalPrice {
    if (_currentBooking == null) return 0;
    final basePrice = _currentBooking!.flight.price;
    return (basePrice - _discountAmount).clamp(0, basePrice);
  }

  /// Format total harga "Rp 1.500.000"
  String get totalPriceFormatted {
    final formatted = calculatedTotalPrice.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  /// Mulai proses booking dengan penerbangan yang dipilih
  void startBooking({required UserModel user, required FlightModel flight}) {
    _currentBooking = BookingModel(
      id: 'BK${DateTime.now().millisecondsSinceEpoch}',
      bookingCode: _generateBookingCode(),
      passenger: user,
      flight: flight,
      seatNumber: _generateSeatNumber(),
      bookingDate: DateTime.now(),
      status: BookingStatus.pending,
      totalPrice: flight.price,
    );
    _promoCode = '';
    _discountAmount = 0;
    notifyListeners();
  }

  /// Generate kode booking unik
  String _generateBookingCode() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return 'FLY${timestamp.substring(timestamp.length - 6)}';
  }

  /// Generate nomor kursi acak
  String _generateSeatNumber() {
    final row = (DateTime.now().millisecond % 20) + 1;
    final seat = ['A', 'B', 'C', 'D', 'E', 'F'][DateTime.now().second % 6];
    return '$row$seat';
  }

  /// Update nomor kursi yang dipilih
  void updateSeatNumber(String seatNumber) {
    if (_currentBooking != null) {
      _currentBooking = _currentBooking!.copyWith(seatNumber: seatNumber);
      notifyListeners();
    }
  }

  /// Proses pembayaran
  Future<BookingModel?> processPayment() async {
    if (_currentBooking == null) return null;

    _isProcessing = true;
    notifyListeners();

    // Simulasi proses pembayaran
    await Future.delayed(const Duration(seconds: 2));

    // Update booking dengan status confirmed
    final confirmedBooking = _currentBooking!.copyWith(
      status: BookingStatus.confirmed,
      paymentMethod: _selectedPaymentMethod,
      promoCode: _promoCode.isNotEmpty ? _promoCode : null,
      discountAmount: _discountAmount,
      totalPrice: calculatedTotalPrice,
    );

    // Tambahkan ke daftar booking
    _bookings.insert(0, confirmedBooking);
    _currentBooking = confirmedBooking;

    _isProcessing = false;
    notifyListeners();

    return confirmedBooking;
  }

  /// Batalkan booking
  void cancelBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(
        status: BookingStatus.cancelled,
      );
      notifyListeners();
    }
  }

  /// Tandai booking sebagai selesai
  void completeBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(
        status: BookingStatus.completed,
      );
      notifyListeners();
    }
  }

  /// Set current booking untuk melihat tiket yang sudah ada
  void setCurrentBooking(BookingModel booking) {
    _currentBooking = booking;
    _promoCode = booking.promoCode ?? '';
    _discountAmount = booking.discountAmount;
    notifyListeners();
  }

  /// Reset current booking
  void resetCurrentBooking() {
    _currentBooking = null;
    _promoCode = '';
    _discountAmount = 0;
    notifyListeners();
  }

  /// Tambahkan sample booking untuk demo (opsional)
  void addSampleBookings(UserModel user) {
    if (_bookings.isNotEmpty) return; // Hanya tambahkan jika kosong

    final airlines = AirlineModel.getIndonesianAirlines();
    final airports = AirportModel.getIndonesianAirports();
    final now = DateTime.now();

    // Booking upcoming 1
    final flight1 = FlightModel(
      id: 'FL_SAMPLE_1',
      airline: airlines[1], // Lion Air
      flightNumber: 'JT-610',
      origin: airports[1], // DPS
      destination: airports[2], // SUB
      departureTime: DateTime(now.year, now.month, now.day + 5, 10, 0),
      arrivalTime: DateTime(now.year, now.month, now.day + 5, 10, 55),
      duration: const Duration(minutes: 55),
      price: 850000,
      flightClass: FlightClass.economy,
      departureGate: 'C1',
    );

    // Booking upcoming 2
    final flight2 = FlightModel(
      id: 'FL_SAMPLE_2',
      airline: airlines[3], // Citilink
      flightNumber: 'QG-990',
      origin: airports[0], // CGK
      destination: airports[4], // KNO
      departureTime: DateTime(now.year, now.month, now.day + 20, 8, 0),
      arrivalTime: DateTime(now.year, now.month, now.day + 20, 10, 15),
      duration: const Duration(hours: 2, minutes: 15),
      price: 1200000,
      flightClass: FlightClass.business,
      departureGate: 'E5',
    );

    // Booking history (completed)
    final flight3 = FlightModel(
      id: 'FL_SAMPLE_3',
      airline: airlines[2], // Batik Air
      flightNumber: 'ID-6500',
      origin: airports[3], // JOG
      destination: airports[0], // CGK
      departureTime: DateTime(now.year, now.month - 1, 15, 14, 0),
      arrivalTime: DateTime(now.year, now.month - 1, 15, 15, 10),
      duration: const Duration(hours: 1, minutes: 10),
      price: 950000,
      flightClass: FlightClass.economy,
    );

    // Booking history (cancelled)
    final flight4 = FlightModel(
      id: 'FL_SAMPLE_4',
      airline: airlines[4], // Super Air Jet
      flightNumber: 'SJ-182',
      origin: airports[7], // PLM
      destination: airports[0], // CGK
      departureTime: DateTime(now.year, now.month - 2, 10, 9, 0),
      arrivalTime: DateTime(now.year, now.month - 2, 10, 10, 0),
      duration: const Duration(hours: 1),
      price: 750000,
      flightClass: FlightClass.economy,
    );

    _bookings = [
      BookingModel(
        id: 'BK_SAMPLE_1',
        bookingCode: 'FLY123456',
        passenger: user,
        flight: flight1,
        seatNumber: '12A',
        bookingDate: DateTime.now().subtract(const Duration(days: 2)),
        status: BookingStatus.confirmed,
        paymentMethod: PaymentMethod.gopay,
        totalPrice: flight1.price,
      ),
      BookingModel(
        id: 'BK_SAMPLE_2',
        bookingCode: 'FLY789012',
        passenger: user,
        flight: flight2,
        seatNumber: '3F',
        bookingDate: DateTime.now().subtract(const Duration(days: 5)),
        status: BookingStatus.confirmed,
        paymentMethod: PaymentMethod.mastercard,
        totalPrice: flight2.price,
      ),
      BookingModel(
        id: 'BK_SAMPLE_3',
        bookingCode: 'FLY345678',
        passenger: user,
        flight: flight3,
        seatNumber: '18C',
        bookingDate: DateTime(now.year, now.month - 1, 10),
        status: BookingStatus.completed,
        paymentMethod: PaymentMethod.bankTransfer,
        totalPrice: flight3.price,
      ),
      BookingModel(
        id: 'BK_SAMPLE_4',
        bookingCode: 'FLY901234',
        passenger: user,
        flight: flight4,
        seatNumber: '22D',
        bookingDate: DateTime(now.year, now.month - 2, 5),
        status: BookingStatus.cancelled,
        totalPrice: flight4.price,
      ),
    ];

    notifyListeners();
  }
}
