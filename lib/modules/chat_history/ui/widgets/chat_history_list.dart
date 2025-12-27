import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mysivi_task/core/models/chat_history_response_model.dart';
import 'package:mysivi_task/core/utils/string_utils.dart';
import 'package:mysivi_task/modules/chat_details/ui/screens/chat_details_screen.dart';
import 'package:mysivi_task/modules/chat_history/provider/chat_history_provider.dart';
import 'package:mysivi_task/modules/common/providers/bottom_navigation_provider.dart';
import 'package:mysivi_task/modules/common/ui/widgets/circular_profile_icon.dart';
import 'package:provider/provider.dart';

class ChatHistoryListWidget extends StatelessWidget {
  const ChatHistoryListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final scrollController =
        context.watch<BottomNavigationProvider>().chatHistoryController;

    return Selector<ChatHistoryProvider, List<ChatHistoryModel>>(
      selector: (context, provider) => provider.chats,
      builder: (context, chats, child) {
        return chats.isEmpty
            ? Center(child: Text('No chats found'))
            : Scrollbar(
              controller: scrollController,
              thickness: 10.w,
              radius: Radius.circular(16.r),
              child: ListView.builder(
                controller: scrollController,
                itemBuilder: (context, index) {
                  return ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  ChatDetailsScreen(user: chats[index].user),
                        ),
                      );
                    },
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    leading: CircularProfileIcon(
                      colors: chats[index].user.color.split(','),
                      initials: chats[index].user.name.initials,
                    ),
                    title: Text(chats[index].user.name, style: GoogleFonts.dmSans(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),),
                    subtitle: Text(chats[index].message,overflow: TextOverflow.ellipsis, style: GoogleFonts.dmSans(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),),
                    trailing: Text(chats[index].time, style: GoogleFonts.dmSans(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black45,
                      ),),
                  );
                },
                itemCount: chats.length,
              ),
            );
      },
    );
  }
}
