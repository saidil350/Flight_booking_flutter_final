import 'airport_model.dart';
import 'flight_model.dart';

/// Model untuk menyimpan parameter pencarian penerbangan
class SearchModel {
  final AirportModel origin;
  final AirportModel destination;
  final DateTime departureDate;
  final DateTime? returnDate;
  final int passengerCount;
  final FlightClass flightClass;
  final bool isRoundTrip;

  SearchModel({
    required this.origin,
    required this.destination,
    required this.departureDate,
    this.returnDate,
    this.passengerCount = 1,
    this.flightClass = FlightClass.economy,
    this.isRoundTrip = false,
  });

  /// Search default untuk demo
  factory SearchModel.defaultSearch() {
    final airports = AirportModel.getIndonesianAirports();
    final now = DateTime.now();

    return SearchModel(
      origin: airports[0], // CGK Jakarta
      destination: airports[1], // DPS Bali
      departureDate: DateTime(now.year, now.month, now.day + 7),
      returnDate: DateTime(now.year, now.month, now.day + 14),
      passengerCount: 1,
      flightClass: FlightClass.economy,
      isRoundTrip: true,
    );
  }

  /// Swap origin dan destination
  SearchModel swapped() {
    return SearchModel(
      origin: destination,
      destination: origin,
      departureDate: departureDate,
      returnDate: returnDate,
      passengerCount: passengerCount,
      flightClass: flightClass,
      isRoundTrip: isRoundTrip,
    );
  }

  /// Copy dengan perubahan
  SearchModel copyWith({
    AirportModel? origin,
    AirportModel? destination,
    DateTime? departureDate,
    DateTime? returnDate,
    int? passengerCount,
    FlightClass? flightClass,
    bool? isRoundTrip,
  }) {
    return SearchModel(
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      departureDate: departureDate ?? this.departureDate,
      returnDate: returnDate ?? this.returnDate,
      passengerCount: passengerCount ?? this.passengerCount,
      flightClass: flightClass ?? this.flightClass,
      isRoundTrip: isRoundTrip ?? this.isRoundTrip,
    );
  }

  /// Format tanggal keberangkatan "Sen, 12 Agt"
  String get departureDateFormatted => _formatDate(departureDate);

  /// Format tanggal kepulangan "Kam, 24 Agt"
  String get returnDateFormatted =>
      returnDate != null ? _formatDate(returnDate!) : '-';

  /// Format tanggal menjadi "Sen, 12 Agt"
  String _formatDate(DateTime date) {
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

    return '${days[date.weekday % 7]}, ${date.day} ${months[date.month - 1]}';
  }

  /// Deskripsi jumlah penumpang
  String get passengerDescription {
    if (passengerCount == 1) return '1 Penumpang';
    return '$passengerCount Penumpang';
  }

  @override
  String toString() {
    return '${origin.code} → ${destination.code} | $departureDateFormatted';
  }
}

/// Model untuk riwayat pencarian
class SearchHistoryItem {
  final SearchModel search;
  final DateTime searchedAt;

  SearchHistoryItem({required this.search, required this.searchedAt});

  /// Deskripsi ringkas "CGK → DPS | 12 Agt - 20 Agt | 2 Penumpang"
  String get description {
    final dateRange = search.isRoundTrip && search.returnDate != null
        ? '${_formatShortDate(search.departureDate)} - ${_formatShortDate(search.returnDate!)}'
        : _formatShortDate(search.departureDate);

    return '$dateRange • ${search.passengerDescription}';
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
}
