/// Model untuk data bandara
class AirportModel {
  final String code; // Kode IATA (CGK, DPS, dll)
  final String city;
  final String country;
  final String fullName;

  const AirportModel({
    required this.code,
    required this.city,
    required this.country,
    required this.fullName,
  });

  /// Daftar bandara Indonesia yang tersedia
  static List<AirportModel> getIndonesianAirports() {
    return const [
      AirportModel(
        code: 'CGK',
        city: 'Jakarta',
        country: 'Indonesia',
        fullName: 'Soekarno-Hatta International Airport',
      ),
      AirportModel(
        code: 'DPS',
        city: 'Bali',
        country: 'Indonesia',
        fullName: 'Ngurah Rai International Airport',
      ),
      AirportModel(
        code: 'SUB',
        city: 'Surabaya',
        country: 'Indonesia',
        fullName: 'Juanda International Airport',
      ),
      AirportModel(
        code: 'JOG',
        city: 'Yogyakarta',
        country: 'Indonesia',
        fullName: 'Adisucipto International Airport',
      ),
      AirportModel(
        code: 'KNO',
        city: 'Medan',
        country: 'Indonesia',
        fullName: 'Kualanamu International Airport',
      ),
      AirportModel(
        code: 'UPG',
        city: 'Makassar',
        country: 'Indonesia',
        fullName: 'Sultan Hasanuddin International Airport',
      ),
      AirportModel(
        code: 'BDO',
        city: 'Bandung',
        country: 'Indonesia',
        fullName: 'Husein Sastranegara International Airport',
      ),
      AirportModel(
        code: 'PLM',
        city: 'Palembang',
        country: 'Indonesia',
        fullName: 'Sultan Mahmud Badaruddin II International Airport',
      ),
      AirportModel(
        code: 'PKU',
        city: 'Pekanbaru',
        country: 'Indonesia',
        fullName: 'Sultan Syarif Kasim II International Airport',
      ),
      AirportModel(
        code: 'LBJ',
        city: 'Labuan Bajo',
        country: 'Indonesia',
        fullName: 'Komodo Airport',
      ),
    ];
  }

  /// Mencari bandara berdasarkan kode
  static AirportModel? findByCode(String code) {
    try {
      return getIndonesianAirports().firstWhere(
        (airport) => airport.code.toUpperCase() == code.toUpperCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Format tampilan: "Jakarta, ID" atau "Jakarta, Indonesia"
  String get displayName {
    if (country.toLowerCase() == 'indonesia') {
      return '$city, ID';
    }
    return '$city, ${country.substring(0, 2).toUpperCase()}';
  }

  @override
  String toString() => '$code - $city';
}
