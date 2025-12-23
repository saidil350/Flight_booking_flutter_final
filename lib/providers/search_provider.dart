import 'package:flutter/foundation.dart';
import '../models/airport_model.dart';
import '../models/flight_model.dart';
import '../models/search_model.dart';

/// Provider untuk mengelola pencarian penerbangan
class SearchProvider extends ChangeNotifier {
  SearchModel _currentSearch = SearchModel.defaultSearch();
  FlightModel? _selectedFlight;
  List<FlightModel> _searchResults = [];
  List<SearchHistoryItem> _searchHistory = [];
  bool _isLoading = false;

  /// Pencarian saat ini
  SearchModel get currentSearch => _currentSearch;

  /// Penerbangan yang dipilih
  FlightModel? get selectedFlight => _selectedFlight;

  /// Hasil pencarian
  List<FlightModel> get searchResults => _searchResults;

  /// Riwayat pencarian
  List<SearchHistoryItem> get searchHistory => _searchHistory;

  /// Status loading
  bool get isLoading => _isLoading;

  /// Update kota asal
  void setOrigin(AirportModel airport) {
    _currentSearch = _currentSearch.copyWith(origin: airport);
    notifyListeners();
  }

  /// Update kota tujuan
  void setDestination(AirportModel airport) {
    _currentSearch = _currentSearch.copyWith(destination: airport);
    notifyListeners();
  }

  /// Swap origin dan destination
  void swapOriginDestination() {
    _currentSearch = _currentSearch.swapped();
    notifyListeners();
  }

  /// Update tanggal keberangkatan
  void setDepartureDate(DateTime date) {
    _currentSearch = _currentSearch.copyWith(departureDate: date);
    // Jika return date lebih awal dari departure, update juga
    if (_currentSearch.returnDate != null &&
        _currentSearch.returnDate!.isBefore(date)) {
      _currentSearch = _currentSearch.copyWith(
        returnDate: date.add(const Duration(days: 7)),
      );
    }
    notifyListeners();
  }

  /// Update tanggal kepulangan
  void setReturnDate(DateTime? date) {
    _currentSearch = _currentSearch.copyWith(returnDate: date);
    notifyListeners();
  }

  /// Update jumlah penumpang
  void setPassengerCount(int count) {
    if (count >= 1 && count <= 9) {
      _currentSearch = _currentSearch.copyWith(passengerCount: count);
      notifyListeners();
    }
  }

  /// Update kelas penerbangan
  void setFlightClass(FlightClass flightClass) {
    _currentSearch = _currentSearch.copyWith(flightClass: flightClass);
    notifyListeners();
  }

  /// Toggle round trip
  void setRoundTrip(bool isRoundTrip) {
    _currentSearch = _currentSearch.copyWith(isRoundTrip: isRoundTrip);
    if (!isRoundTrip) {
      _currentSearch = _currentSearch.copyWith(returnDate: null);
    } else if (_currentSearch.returnDate == null) {
      _currentSearch = _currentSearch.copyWith(
        returnDate: _currentSearch.departureDate.add(const Duration(days: 7)),
      );
    }
    notifyListeners();
  }

  /// Melakukan pencarian penerbangan
  Future<void> searchFlights() async {
    _isLoading = true;
    notifyListeners();

    // Simulasi pencarian API
    await Future.delayed(const Duration(milliseconds: 500));

    // Tambahkan ke riwayat pencarian
    _searchHistory.insert(
      0,
      SearchHistoryItem(search: _currentSearch, searchedAt: DateTime.now()),
    );

    // Batasi riwayat pencarian menjadi 10 item terakhir
    if (_searchHistory.length > 10) {
      _searchHistory = _searchHistory.sublist(0, 10);
    }

    // Generate hasil pencarian demo
    _searchResults = _generateSampleFlights();

    _isLoading = false;
    notifyListeners();
  }

  /// Pilih penerbangan
  void selectFlight(FlightModel flight) {
    _selectedFlight = flight;
    notifyListeners();
  }

  /// Reset pencarian
  void resetSearch() {
    _currentSearch = SearchModel.defaultSearch();
    _selectedFlight = null;
    _searchResults = [];
    notifyListeners();
  }

  /// Generate sample flights untuk demo
  List<FlightModel> _generateSampleFlights() {
    final airlines = AirlineModel.getIndonesianAirlines();
    final List<FlightModel> flights = [];

    // Base price berdasarkan kelas
    final basePrice = _currentSearch.flightClass == FlightClass.business
        ? 1500000
        : _currentSearch.flightClass == FlightClass.firstClass
        ? 3000000
        : 800000;

    // Aircraft types untuk variasi
    final aircraftTypes = [
      'Boeing 737-800',
      'Boeing 737-900',
      'Airbus A320',
      'Airbus A350',
      'Boeing 777',
    ];

    // Transit cities
    final transitCities = ['DPS (Denpasar)', 'SUB (Surabaya)', 'CGK (Jakarta)'];

    // Generate 10 flights
    for (int i = 0; i < 10; i++) {
      final airline = airlines[i % airlines.length];
      final departureHour = 6 + (i * 2); // Variasi waktu keberangkatan
      final departureTime = DateTime(
        _currentSearch.departureDate.year,
        _currentSearch.departureDate.month,
        _currentSearch.departureDate.day,
        departureHour % 24,
        i % 2 == 0 ? 0 : 30, // Variasi menit
      );

      // 70% direct, 30% transit
      final isDirect = i < 7;
      final duration = isDirect
          ? Duration(hours: 1, minutes: 30 + (i * 10))
          : Duration(hours: 4, minutes: 30 + (i * 15));

      // Variasi harga
      final priceVariation = isDirect ? (i * 80000) : (i * 120000);
      final price =
          (basePrice + priceVariation) * _currentSearch.passengerCount;

      // Variasi amenities
      final List<String> amenitiesList = ['Makanan'];
      if (i % 3 == 0) amenitiesList.add('Wifi Gratis');
      if (i % 2 == 0) amenitiesList.add('Hiburan');
      amenitiesList.add('Snack');

      flights.add(
        FlightModel(
          id: 'FL${DateTime.now().millisecondsSinceEpoch}$i',
          airline: airline,
          flightNumber: '${airline.iataCode} ${400 + i}',
          origin: _currentSearch.origin,
          destination: _currentSearch.destination,
          departureTime: departureTime,
          arrivalTime: departureTime.add(duration),
          duration: duration,
          price: price,
          flightClass: _currentSearch.flightClass,
          aircraft: aircraftTypes[i % aircraftTypes.length],
          departureGate: 'E${10 + i}',
          isDirect: isDirect,
          transitCity: isDirect
              ? null
              : transitCities[i % transitCities.length],
          checkedBaggageKg: 20 + (i ~/ 2) * 3, // 20-35 kg
          amenities: amenitiesList,
        ),
      );
    }

    // Assign badges
    if (flights.isNotEmpty) {
      // Find cheapest
      flights.sort((a, b) => a.price.compareTo(b.price));
      flights[0] = FlightModel(
        id: flights[0].id,
        airline: flights[0].airline,
        flightNumber: flights[0].flightNumber,
        origin: flights[0].origin,
        destination: flights[0].destination,
        departureTime: flights[0].departureTime,
        arrivalTime: flights[0].arrivalTime,
        duration: flights[0].duration,
        price: flights[0].price,
        flightClass: flights[0].flightClass,
        aircraft: flights[0].aircraft,
        departureGate: flights[0].departureGate,
        isDirect: flights[0].isDirect,
        transitCity: flights[0].transitCity,
        checkedBaggageKg: flights[0].checkedBaggageKg,
        amenities: flights[0].amenities,
        badge: 'CHEAPEST',
      );

      // Find fastest (shortest duration among direct flights)
      final directFlights = flights.where((f) => f.isDirect).toList();
      if (directFlights.isNotEmpty) {
        directFlights.sort((a, b) => a.duration.compareTo(b.duration));
        final fastestIndex = flights.indexOf(directFlights[0]);
        if (fastestIndex != 0) {
          // Jangan override cheapest
          flights[fastestIndex] = FlightModel(
            id: flights[fastestIndex].id,
            airline: flights[fastestIndex].airline,
            flightNumber: flights[fastestIndex].flightNumber,
            origin: flights[fastestIndex].origin,
            destination: flights[fastestIndex].destination,
            departureTime: flights[fastestIndex].departureTime,
            arrivalTime: flights[fastestIndex].arrivalTime,
            duration: flights[fastestIndex].duration,
            price: flights[fastestIndex].price,
            flightClass: flights[fastestIndex].flightClass,
            aircraft: flights[fastestIndex].aircraft,
            departureGate: flights[fastestIndex].departureGate,
            isDirect: flights[fastestIndex].isDirect,
            transitCity: flights[fastestIndex].transitCity,
            checkedBaggageKg: flights[fastestIndex].checkedBaggageKg,
            amenities: flights[fastestIndex].amenities,
            badge: 'FASTEST',
          );
        }
      }

      // Find best value (good price-duration ratio)
      final flightsWithRatio = flights
          .where((f) => f.badge == null)
          .map((f) => {'flight': f, 'ratio': f.price / f.duration.inMinutes})
          .toList();

      if (flightsWithRatio.isNotEmpty) {
        flightsWithRatio.sort(
          (a, b) => (a['ratio'] as num).compareTo(b['ratio'] as num),
        );
        final bestValueFlight = flightsWithRatio[0]['flight'] as FlightModel;
        final bestValueIndex = flights.indexOf(bestValueFlight);

        flights[bestValueIndex] = FlightModel(
          id: flights[bestValueIndex].id,
          airline: flights[bestValueIndex].airline,
          flightNumber: flights[bestValueIndex].flightNumber,
          origin: flights[bestValueIndex].origin,
          destination: flights[bestValueIndex].destination,
          departureTime: flights[bestValueIndex].departureTime,
          arrivalTime: flights[bestValueIndex].arrivalTime,
          duration: flights[bestValueIndex].duration,
          price: flights[bestValueIndex].price,
          flightClass: flights[bestValueIndex].flightClass,
          aircraft: flights[bestValueIndex].aircraft,
          departureGate: flights[bestValueIndex].departureGate,
          isDirect: flights[bestValueIndex].isDirect,
          transitCity: flights[bestValueIndex].transitCity,
          checkedBaggageKg: flights[bestValueIndex].checkedBaggageKg,
          amenities: flights[bestValueIndex].amenities,
          badge: 'BEST VALUE',
        );
      }

      // Sort back by departure time
      flights.sort((a, b) => a.departureTime.compareTo(b.departureTime));
    }

    return flights;
  }
}
