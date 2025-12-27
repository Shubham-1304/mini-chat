import 'package:flutter/material.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/modules/chat_history/provider/chat_history_provider.dart';
import 'package:mysivi_task/modules/chat_history/ui/widgets/chat_history_list.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/common/ui/widgets/custom_snackbar_widget.dart';
import 'package:provider/provider.dart';

class ChatHistoryScreen extends StatelessWidget {
  const ChatHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ChatHistoryProvider, (String?,ProviderStatusEnum)>(
      selector: (context, provider) => (provider.fetchChatMessage,provider.fetchChatsStatus),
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
          body: ChatHistoryListWidget(),
        );
      },
    );
  }
}
