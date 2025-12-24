import 'package:flutter/material.dart';
import 'package:job/Screens/menudrawer/menudrawer.dart';
import 'homescreen/homescreen.dart';
import 'jobopening.dart';
import '../../dashboard/dashboard.dart';
import 'mainupskill/upskill.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

class MainNavigation extends StatefulWidget {
  // 🔑 GLOBAL KEY (USED BY DRAWER)
  static final GlobalKey<_MainNavigationState> navKey =
      GlobalKey<_MainNavigationState>();

  MainNavigation({Key? key}) : super(key: key ?? navKey);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  String currentSector = "software";

  /// 🔄 CHANGE TAB (Drawer safe)
  void changeTab(int index) {
    setState(() {
      _index = index;
    });
  }

  /// 🔄 UPDATE SECTOR + SWITCH TO UPSKILL
  void updateSector(String sector) {
    setState(() {
      currentSector = sector;
      _index = 2; // 👉 Upskill tab
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      extendBody: true,

      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          const JobsScreen(),
          UpskillScreen(initialSector: currentSector),
          const UserDashboard(),
        ],
      ),

      bottomNavigationBar: CurvedNavigationBar(
        index: _index,
        height: 60.0,
        items: const <Widget>[
          Icon(Icons.home, size: 30, color: Colors.white),
          Icon(Icons.work, size: 30, color: Colors.white),
          Icon(Icons.school, size: 30, color: Colors.white),
          Icon(Icons.person, size: 30, color: Colors.white),
        ],
        color: const Color(0xFF04BEFE),
        buttonBackgroundColor: const Color(0xFF04BEFE),
        backgroundColor: Colors.transparent,
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 600),
        onTap: changeTab,
        letIndexChange: (index) => true,
      ),
    );
  }
}
