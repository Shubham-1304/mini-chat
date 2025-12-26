import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/chat_users/ui/widgets/users_list_widget.dart';
import 'package:provider/provider.dart';

class ChatUsersScreen extends StatelessWidget {
  const ChatUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: UsersListWidget(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<ChatUsersProvider>().addUser();
        },
        shape: CircleBorder(),
        backgroundColor: Colors.indigo,
        child: Icon(Icons.add, color: Colors.white, size: 24.sp),
      ),
    );
  }
}
