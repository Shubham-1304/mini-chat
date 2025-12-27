import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/core/models/chat_response_model.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/core/utils/string_utils.dart';
import 'package:mysivi_task/modules/chat_details/providers/chat_details_provider.dart';
import 'package:mysivi_task/modules/chat_details/ui/widgets/chat_tile_widget.dart';
import 'package:mysivi_task/modules/common/ui/widgets/circular_profile_icon.dart';
import 'package:provider/provider.dart';

class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatDetailsProvider>().fetchChats(userId: widget.user.id ?? 0);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, size: 24.sp),
        ),
        title: Row(
          children: [
            SizedBox(
              width: 40.w,
              height: 40.w,
              child: CircularProfileIcon(
                colors: widget.user.color.split(','),
                initials: widget.user.name.initials,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.user.name,
                    style: GoogleFonts.dmSans(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    'Online',
                    style: GoogleFonts.dmSans(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey.shade300,
          ),
        ),
      ),
      body: Selector<ChatDetailsProvider, (List<ChatModel>,ProviderStatusEnum)>(
        selector: (context, provider) => (provider.chats, provider.fetchChatsStatus),
        builder: (context, data, child) {
          final (chats, status) = data;
          if(status == ProviderStatusEnum.loading){
            return Center(child: CircularProgressIndicator());
          }
          if(status == ProviderStatusEnum.error){
            return Center(child: Text('Error fetching chats'));
          }
          return ListView.separated(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            separatorBuilder: (context, index) {
              return SizedBox(height: 16.h);
            },
            itemCount: chats.length,
            itemBuilder: (context, index) {
              return ChatTileWidget(user: widget.user, chat: chats[index],);
            },
          );
        }
      ),
    );
  }
}
