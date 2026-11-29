import 'package:ai_roadmap/features/roadmap/presentation/pages/weekly_scheduler_page.dart';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'routine_page.dart';


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Sayfa kontrolcüsü
  final PageController _pageController = PageController(initialPage: 1);
  int _currentIndex = 1;

  // Sayfalar Listesi
  final List<Widget> _pages = [
    const WeeklySchedulerPage(), // 0: Takvim
    const HomePage(),     // 1: Hedeflerim (Ana Ekran)
    const RoutinePage(),  // 2: Rutinlerim / Diğer
  ];

  // Alt menüye tıklanınca SADECE sayfa değişsin
  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.jumpToPage(index);
  }
  
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const BouncingScrollPhysics(), 
        children: _pages,
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          // Sol: Takvim
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Takvim',
          ),
          
          // Orta: Hedeflerim (ARTIK EYLEM DEĞİL, SAYFA)
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Hedefler',
          ),
          
          // Sağ: Diğer -> Rutin
          BottomNavigationBarItem(
            icon: Icon(Icons.date_range_outlined), // İkonu değiştirdim
            activeIcon: Icon(Icons.date_range),
            label: 'Programım', // İsmi değiştirdim
          ),
        ],
      ),
    );
  }
}