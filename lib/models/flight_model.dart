import 'airport_model.dart';

/// Enum untuk kelas penerbangan
enum FlightClass { economy, business, firstClass }

/// Helper class untuk FlightClass (menggantikan extension karena masalah runtime di web)
class FlightClassHelper {
  static String getDisplayName(FlightClass flightClass) {
    switch (flightClass) {
      case FlightClass.economy:
        return 'Ekonomi';
      case FlightClass.business:
        return 'Bisnis';
      case FlightClass.firstClass:
        return 'First Class';
    }
  }

  static String getEnglishName(FlightClass flightClass) {
    switch (flightClass) {
      case FlightClass.economy:
        return 'Economy';
      case FlightClass.business:
        return 'Business';
      case FlightClass.firstClass:
        return 'First Class';
    }
  }
}

/// Model untuk data maskapai penerbangan
class AirlineModel {
  final String id;
  final String name;
  final String logoUrl;
  final String iataCode;

  const AirlineModel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.iataCode,
  });

  /// Daftar maskapai Indonesia
  static List<AirlineModel> getIndonesianAirlines() {
    return const [
      AirlineModel(
        id: 'ga',
        name: 'Garuda Indonesia',
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/en/thumb/9/9b/Garuda_Indonesia_Logo.svg/1200px-Garuda_Indonesia_Logo.svg.png',
        iataCode: 'GA',
      ),
      AirlineModel(
        id: 'jt',
        name: 'Lion Air',
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ad/Lion_Air_logo.svg/1200px-Lion_Air_logo.svg.png',
        iataCode: 'JT',
      ),
      AirlineModel(
        id: 'id',
        name: 'Batik Air',
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/b/be/Batik_Air_logo.svg/1280px-Batik_Air_logo.svg.png',
        iataCode: 'ID',
      ),
      AirlineModel(
        id: 'qg',
        name: 'Citilink',
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b5/Logo_Citilink.svg/2560px-Logo_Citilink.svg.png',
        iataCode: 'QG',
      ),
      AirlineModel(
        id: 'sj',
        name: 'Super Air Jet',
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c2/Super_Air_Jet_Logo.svg/1200px-Super_Air_Jet_Logo.svg.png',
        iataCode: 'SJ',
      ),
    ];
  }
}

/// Model untuk data penerbangan
class FlightModel {
  final String id;
  final AirlineModel airline;
  final String flightNumber;
  final AirportModel origin;
  final AirportModel destination;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final Duration duration;
  final int price; // Dalam Rupiah
  final FlightClass flightClass;
  final String aircraft;
  final String departureTerminal;
  final String departureGate;
  final String arrivalTerminal;
  final bool isDirect;
  final String? transitCity; // Kota transit jika tidak direct
  final int cabinBaggageKg;
  final int checkedBaggageKg;
  final List<String> amenities;
  final String? badge; // Label seperti "BEST VALUE", "CHEAPEST", "FASTEST"

  FlightModel({
    required this.id,
    required this.airline,
    required this.flightNumber,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.price,
    required this.flightClass,
    this.aircraft = 'Boeing 737-800',
    this.departureTerminal = 'Terminal 3',
    this.departureGate = 'E12',
    this.arrivalTerminal = 'Terminal Domestik',
    this.isDirect = true,
    this.transitCity,
    this.cabinBaggageKg = 7,
    this.checkedBaggageKg = 20,
    this.amenities = const ['wifi', 'meal', 'entertainment'],
    this.badge,
  });

  // Helper getters untuk fasilitas
  bool get hasBaggage => checkedBaggageKg > 0;
  bool get hasMeal =>
      amenities.contains('meal') || amenities.contains('Makanan');
  bool get hasWifi =>
      amenities.contains('wifi') || amenities.contains('Wifi Gratis');

  /// Format durasi menjadi "1j 50m"
  String get durationFormatted {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}j ${minutes}m';
    }
    return '${minutes}m';
  }

  /// Format harga menjadi "Rp 1.500.000"
  String get priceFormatted {
    final formatted = price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  /// Contoh penerbangan untuk demo
  factory FlightModel.sample() {
    final airlines = AirlineModel.getIndonesianAirlines();
    final airports = AirportModel.getIndonesianAirports();

    final now = DateTime.now();
    final departureDate = DateTime(now.year, now.month, now.day + 7, 10, 30);

    return FlightModel(
      id: 'FL001',
      airline: airlines[0], // Garuda Indonesia
      flightNumber: 'GA 404',
      origin: airports[0], // CGK Jakarta
      destination: airports[1], // DPS Bali
      departureTime: departureDate,
      arrivalTime: departureDate.add(const Duration(hours: 1, minutes: 50)),
      duration: const Duration(hours: 1, minutes: 50),
      price: 1500000,
      flightClass: FlightClass.business,
      aircraft: 'Boeing 737-800',
      departureTerminal: 'Terminal 3',
      departureGate: 'E12',
      arrivalTerminal: 'Terminal Domestik',
      amenities: ['Kursi Datar', 'Wifi Gratis', 'Makanan'],
    );
  }

  /// Membuat copy dengan perubahan
  FlightModel copyWith({
    String? id,
    AirlineModel? airline,
    String? flightNumber,
    AirportModel? origin,
    AirportModel? destination,
    DateTime? departureTime,
    DateTime? arrivalTime,
    Duration? duration,
    int? price,
    FlightClass? flightClass,
    String? aircraft,
    String? departureTerminal,
    String? departureGate,
    String? arrivalTerminal,
    bool? isDirect,
    int? cabinBaggageKg,
    int? checkedBaggageKg,
    List<String>? amenities,
  }) {
    return FlightModel(
      id: id ?? this.id,
      airline: airline ?? this.airline,
      flightNumber: flightNumber ?? this.flightNumber,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      duration: duration ?? this.duration,
      price: price ?? this.price,
      flightClass: flightClass ?? this.flightClass,
      aircraft: aircraft ?? this.aircraft,
      departureTerminal: departureTerminal ?? this.departureTerminal,
      departureGate: departureGate ?? this.departureGate,
      arrivalTerminal: arrivalTerminal ?? this.arrivalTerminal,
      isDirect: isDirect ?? this.isDirect,
      cabinBaggageKg: cabinBaggageKg ?? this.cabinBaggageKg,
      checkedBaggageKg: checkedBaggageKg ?? this.checkedBaggageKg,
      amenities: amenities ?? this.amenities,
    );
  }
}
