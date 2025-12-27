import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/chat_users/ui/widgets/users_list_widget.dart';
import 'package:mysivi_task/modules/common/ui/widgets/custom_snackbar_widget.dart';
import 'package:provider/provider.dart';

class ChatUsersScreen extends StatelessWidget {
  const ChatUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ChatUsersProvider, (String?,ProviderStatusEnum)>(
      selector: (context, provider) => (provider.addUserMessage,provider.addUserStatus),
      shouldRebuild: (previous, next) => next.$1?.isNotEmpty ?? false,
      builder: (context, data, child) {
        final (message, status) = data;
        if(message?.isNotEmpty ?? false){
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CustomSnackbar.show(context: context, message: message!, type: status == ProviderStatusEnum.success ? SnackbarType.success : SnackbarType.failure);
            context.read<ChatUsersProvider>().clearMessages();
          });
        }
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
      },
    );
  }
}
