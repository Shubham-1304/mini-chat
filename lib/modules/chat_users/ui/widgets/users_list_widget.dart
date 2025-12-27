import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/core/utils/string_utils.dart';
import 'package:mysivi_task/modules/chat_details/ui/screens/chat_details_screen.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/common/providers/bottom_navigation_provider.dart';
import 'package:mysivi_task/modules/common/ui/widgets/circular_profile_icon.dart';
import 'package:provider/provider.dart';

class UsersListWidget extends StatelessWidget {
  const UsersListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final scrollController =
        context.watch<BottomNavigationProvider>().userListController;

    return Selector<ChatUsersProvider, List<UserModel>>(
      selector: (context, provider) => provider.users,
      builder: (context, users, child) {
        return users.isEmpty
            ? Center(child: Text('No users found'))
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
                                  ChatDetailsScreen(user: users[index]),
                        ),
                      );
                    },
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    leading: CircularProfileIcon(
                      colors: users[index].color.split(','),
                      initials: users[index].name.initials,
                    ),
                    title: Text(
                      users[index].name,
                      style: GoogleFonts.dmSans(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  );
                },
                itemCount: users.length,
              ),
            );
      },
    );
  }
}
