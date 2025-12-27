import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mysivi_task/modules/chat_history/provider/chat_history_provider.dart';
import 'package:mysivi_task/modules/chat_history/ui/screens/chat_history_screen.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/chat_users/ui/screens/chat_users_screen.dart';
import 'package:mysivi_task/modules/common/providers/bottom_navigation_provider.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _isHeaderVisible = true;
  double _previousScrollOffset = 0;
  final double _scrollThreshold = 10.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatUsersProvider>().fetchChatUsers();
      context.read<ChatHistoryProvider>().fetchChatHistory();
      _setupScrollListener();
    });
  }

  void _setupScrollListener() {
    final provider = context.read<BottomNavigationProvider>();
    final controller = provider.userListController;
    
    controller?.addListener(() {
      if (controller.hasClients && controller.position.hasContentDimensions) {
        final currentScrollOffset = controller.offset;
        final scrollDelta = currentScrollOffset - _previousScrollOffset;

        if (scrollDelta.abs() > _scrollThreshold) {
          final shouldShowHeader = scrollDelta < 0 || currentScrollOffset <= 0;
          
          if (_isHeaderVisible != shouldShowHeader) {
            setState(() {
              _isHeaderVisible = shouldShowHeader;
            });
          }
          _previousScrollOffset = currentScrollOffset;
        }
      }
    });
  }

  void _onSelectedIndexChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedPadding(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.only(
            top: _isHeaderVisible ? 80.h : 0,
          ),
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              ChatUsersScreen(),
              ChatHistoryScreen(),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedSlide(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            offset: _isHeaderVisible ? Offset.zero : Offset(0, -1),
            child: AnimatedOpacity(
              duration: Duration(milliseconds: 300),
              opacity: _isHeaderVisible ? 1.0 : 0.0,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 0.2.sw),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Container(
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        flex: 3,
                        child: GestureDetector(
                          onTap: () {
                            _onSelectedIndexChanged(0);
                          },
                          child: CustomTab(selected: _selectedIndex == 0, title: 'Users'),
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: GestureDetector(
                          onTap: () {
                            _onSelectedIndexChanged(1);
                          },
                          child: CustomTab(selected: _selectedIndex == 1, title: 'Chat History'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CustomTab extends StatelessWidget {
  const CustomTab({
    super.key,
    required this.selected,
    required this.title,
  });

  final bool selected;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.r, vertical: 4.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: selected ? [BoxShadow(color: Colors.grey.shade400, blurRadius: 10.r, offset: Offset(0, 0))] : null,
        color: selected ? Colors.white : Colors.transparent,
      ),
      child: Text(title,textAlign: TextAlign.center,style: GoogleFonts.dmSans(fontSize: 16.sp,fontWeight: FontWeight.w500),),
    );
  }
}
