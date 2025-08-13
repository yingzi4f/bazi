import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'bazi_input_screen.dart';
import 'assistant_screen.dart';
import 'workshop_screen.dart';
import 'history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final GlobalKey<HistoryScreenState> _historyScreenKey = GlobalKey<HistoryScreenState>();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const BaziInputScreen(),
      const AssistantScreen(), 
      const WorkshopScreen(),
      HistoryScreen(key: _historyScreenKey),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
            // 如果切换到历史记录页面，刷新数据
            if (index == 3 && _historyScreenKey.currentState != null) {
              _historyScreenKey.currentState!.refreshHistory();
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: const Color(0xFF7A7E83),
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: '八字输入',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assistant_outlined),
              activeIcon: Icon(Icons.assistant),
              label: '辅助功能',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.create_outlined),
              activeIcon: Icon(Icons.create),
              label: '创作工坊',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined),
              activeIcon: Icon(Icons.history),
              label: '历史记录',
            ),
          ],
        ),
      ),
    );
  }
}
