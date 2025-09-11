
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uonly_app/Screens/scantopay_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/error_utils.dart';
import 'Login/home_screen.dart';

import 'Transction history/transaction_history.dart';
import 'e_visiting_card.dart';

class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({Key? key}) : super(key: key);

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  int currentPage = 0;
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void initState() {
    super.initState();
    // _fetchCounts(); // Assuming this is handled elsewhere
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        ErrorUtils.showConfirmDialog(
          context,
          color: Theme.of(context).colorScheme.primary,
          onConfirm: () {
            SystemNavigator.pop();
          },
          message: 'Are you sure you want to exit?',
        );
      },
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              currentPage = index;
            });
          },
          children: const [
            HomeScreen(),
            EVisitingCard(),
            HistoryScreen(),
          ],
        ),
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 0,
          color: Colors.white,
          child: Container(
            height: 90,
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildNavItem(imagePath:"assets/home.png", label: 'Home', index: 0),
                buildNavItem(imagePath:"assets/card.png", label: 'Card', index: 1),
                buildNavItem(imagePath:"assets/history.png", label: 'History', index: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNavItem({required String imagePath, required String label, required int index}) {
    final bool isSelected = currentPage == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          currentPage = index;
          _pageController.jumpToPage(index);
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            imagePath,
            height: 30,
            color: isSelected ? Colors.black : Colors.grey,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.black : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
class CardScreen extends StatelessWidget {
  const CardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Card Screen'));
  }
}