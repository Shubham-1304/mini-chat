import 'package:flutter/material.dart';
import 'package:mysivi_task/modules/home/ui/screens/home_screen.dart';
import 'package:mysivi_task/modules/offers/ui/screens/offer_screen.dart';
import 'package:mysivi_task/modules/settings/ui/screens/settings_screen.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:mysivi_task/modules/common/providers/bottom_navigation_provider.dart';

class BottomNavigationScreen extends StatefulWidget {
  const BottomNavigationScreen({super.key});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  late PersistentTabController _tabController;
  late ScrollController _userlistController;
  late ScrollController _chatHistoryController;

  @override
  void initState() {
    super.initState();
    _tabController = PersistentTabController(initialIndex: 0);
    _userlistController = ScrollController();
    _chatHistoryController = ScrollController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BottomNavigationProvider>();
      if (provider.userListController == null) {
        provider.setUserListController(_userlistController);
      }
      if (provider.chatHistoryController == null) {
        provider.setChatHistoryController(_chatHistoryController);
      }
    });
  }

  @override
  void dispose() {
    _userlistController.dispose();
    _chatHistoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BottomNavigationProvider>(
      builder: (context, navigationProvider, child) {
        return Scaffold(
          body: PersistentTabView(
            controller: _tabController,
            tabs: [
              PersistentTabConfig(
            screen: HomeScreen(),
            item: ItemConfig(
              icon: Icon(Icons.chat_bubble_outline_sharp),
              title: "Home",
            ),
          ),
              PersistentTabConfig(
            screen: OfferScreen(),
            item: ItemConfig(
              icon: Icon(Icons.local_offer_outlined),
              title: "Offers",

            ),
          ),
          PersistentTabConfig(
            screen: SettingsScreen(),
            item: ItemConfig(
              icon: Icon(Icons.settings_outlined),
              title: "Settings",
            ),
          ),
            ],
            
            navBarBuilder:
                (navBarConfig) =>
                    Style1BottomNavBar(navBarConfig: navBarConfig),
          ),
          // body: IndexedStack(
          //   index: navigationProvider.currentIndex,
          //   children: _screens,
          // ),
          // bottomNavigationBar: BottomNavigationBar(
          //   currentIndex: navigationProvider.currentIndex,
          //   onTap: (index) {
          //     navigationProvider.setIndex(index);
          //   },
          //   type: BottomNavigationBarType.fixed,
          //   items: const [
          //     BottomNavigationBarItem(
          //       icon: Icon(Icons.home),
          //       label: 'Home',
          //     ),
          //     BottomNavigationBarItem(
          //       icon: Icon(Icons.chat),
          //       label: 'Chats',
          //     ),
          //   ],
          // ),
        );
      },
    );
  }
}
