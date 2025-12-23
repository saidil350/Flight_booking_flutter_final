import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'providers/search_provider.dart';
import 'providers/booking_provider.dart';
import 'pages/flight_search_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider untuk data pengguna
        ChangeNotifierProvider(create: (_) => UserProvider()),
        // Provider untuk pencarian penerbangan
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        // Provider untuk booking dan riwayat tiket
        ChangeNotifierProvider(create: (_) => BookingProvider()),
      ],
      child: MaterialApp(
        title: 'Flight Search',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF137FEC)),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const AppInitializer(),
      ),
    );
  }
}

/// Widget untuk inisialisasi data awal aplikasi
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();
    // Inisialisasi data sample booking setelah build pertama
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      final bookingProvider = context.read<BookingProvider>();

      // Tambahkan sample bookings untuk demo
      bookingProvider.addSampleBookings(userProvider.user);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const FlightSearchPage();
  }
}
