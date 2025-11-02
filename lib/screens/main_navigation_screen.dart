import 'package:flutter/material.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/screens/home_screen.dart';
import 'package:cc_tracker/screens/transactions_screen.dart';
import 'package:cc_tracker/screens/history_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const TransactionsScreen(),
    const HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppConstants.primaryColor,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Text(AppEmojis.creditCard, style: TextStyle(fontSize: 20)),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Text(AppEmojis.list, style: TextStyle(fontSize: 20)),
            label: AppStrings.transactions,
          ),
          BottomNavigationBarItem(
            icon: Text(AppEmojis.chart, style: TextStyle(fontSize: 20)),
            label: AppStrings.history,
          ),
        ],
      ),
    );
  }
}