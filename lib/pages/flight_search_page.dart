import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_page.dart';
import 'ticket_history_page.dart';
import 'profile_page.dart';

class FlightSearchPage extends StatefulWidget {
  const FlightSearchPage({super.key});

  @override
  State<FlightSearchPage> createState() => _FlightSearchPageState();
}

class _FlightSearchPageState extends State<FlightSearchPage> {
  int _selectedIndex = 0;

  List<Widget> get _pages => <Widget>[
    const HomePage(),
    TicketHistoryPage(onBackTap: () => setState(() => _selectedIndex = 0)),
    ProfilePage(
      onMyTicketsTap: () => setState(() => _selectedIndex = 1),
      onBackTap: () => setState(() => _selectedIndex = 0),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      body: Stack(
        children: [
          // Main Content
          IndexedStack(index: _selectedIndex, children: _pages),

          // Bottom Nav Bar (Positioned at bottom)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomNavBar(
              selectedIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
            ),
          ),
        ],
      ),
    );
  }
}
