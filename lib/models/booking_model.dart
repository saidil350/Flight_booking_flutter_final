import 'flight_model.dart';
import 'user_model.dart';

/// Enum untuk status booking
enum BookingStatus { pending, confirmed, completed, cancelled }

/// Helper class untuk BookingStatus
class BookingStatusHelper {
  static String getDisplayName(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'Menunggu';
      case BookingStatus.confirmed:
        return 'Aktif';
      case BookingStatus.completed:
        return 'Selesai';
      case BookingStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  static bool isActive(BookingStatus status) =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;
}

/// Enum untuk metode pembayaran
enum PaymentMethod { mastercard, visa, gopay, ovo, dana, bankTransfer }

/// Helper class untuk PaymentMethod
class PaymentMethodHelper {
  static String getDisplayName(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.mastercard:
        return 'Mastercard';
      case PaymentMethod.visa:
        return 'Visa';
      case PaymentMethod.gopay:
        return 'Gopay';
      case PaymentMethod.ovo:
        return 'OVO';
      case PaymentMethod.dana:
        return 'DANA';
      case PaymentMethod.bankTransfer:
        return 'Transfer Bank';
    }
  }

  static String getSublabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.mastercard:
        return '•••• 8842';
      case PaymentMethod.visa:
        return '•••• 1234';
      case PaymentMethod.gopay:
        return '';
      case PaymentMethod.ovo:
        return '';
      case PaymentMethod.dana:
        return '';
      case PaymentMethod.bankTransfer:
        return 'BCA / Mandiri / BRI';
    }
  }
}

/// Model untuk data booking/pemesanan tiket
class BookingModel {
  final String id;
  final String bookingCode;
  final UserModel passenger;
  final FlightModel flight;
  final String seatNumber;
  final DateTime bookingDate;
  final BookingStatus status;
  final PaymentMethod? paymentMethod;
  final String? promoCode;
  final int discountAmount;
  final int totalPrice;
  final DateTime? boardingTime;

  BookingModel({
    required this.id,
    required this.bookingCode,
    required this.passenger,
    required this.flight,
    required this.seatNumber,
    required this.bookingDate,
    this.status = BookingStatus.confirmed,
    this.paymentMethod,
    this.promoCode,
    this.discountAmount = 0,
    required this.totalPrice,
    this.boardingTime,
  });

  /// Waktu boarding default adalah 1 jam sebelum keberangkatan
  DateTime get effectiveBoardingTime =>
      boardingTime ??
      flight.departureTime.subtract(const Duration(minutes: 60));

  /// Format waktu boarding "09:30"
  String get boardingTimeFormatted {
    final time = effectiveBoardingTime;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  /// Format harga total "Rp 1.500.000"
  String get totalPriceFormatted {
    final formatted = totalPrice.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  /// Membuat booking sample untuk testing
  factory BookingModel.sample({
    required UserModel user,
    required FlightModel flight,
    BookingStatus status = BookingStatus.confirmed,
  }) {
    return BookingModel(
      id: 'BK${DateTime.now().millisecondsSinceEpoch}',
      bookingCode:
          'FLY${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      passenger: user,
      flight: flight,
      seatNumber: '14A',
      bookingDate: DateTime.now(),
      status: status,
      paymentMethod: PaymentMethod.mastercard,
      totalPrice: flight.price,
    );
  }

  /// Copy dengan perubahan
  BookingModel copyWith({
    String? id,
    String? bookingCode,
    UserModel? passenger,
    FlightModel? flight,
    String? seatNumber,
    DateTime? bookingDate,
    BookingStatus? status,
    PaymentMethod? paymentMethod,
    String? promoCode,
    int? discountAmount,
    int? totalPrice,
    DateTime? boardingTime,
  }) {
    return BookingModel(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      passenger: passenger ?? this.passenger,
      flight: flight ?? this.flight,
      seatNumber: seatNumber ?? this.seatNumber,
      bookingDate: bookingDate ?? this.bookingDate,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      promoCode: promoCode ?? this.promoCode,
      discountAmount: discountAmount ?? this.discountAmount,
      totalPrice: totalPrice ?? this.totalPrice,
      boardingTime: boardingTime ?? this.boardingTime,
    );
  }
}
