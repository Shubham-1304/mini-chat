import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/core/models/chat_response_model.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/core/models/word_meaning_response_model.dart';
import 'package:mysivi_task/core/utils/color_constants.dart';
import 'package:mysivi_task/core/utils/string_utils.dart';
import 'package:mysivi_task/modules/chat_details/providers/chat_details_provider.dart';
import 'package:mysivi_task/modules/common/ui/widgets/circular_profile_icon.dart';
import 'package:provider/provider.dart';

class ChatTileWidget extends StatelessWidget {
  const ChatTileWidget({super.key, required this.user, required this.chat});

  final UserModel user;
  final ChatModel chat;

  // Future<Map<String, dynamic>?> _fetchWordMeaning(String word) async {
  //   try {
  //     final cleanWord = word.toLowerCase().replaceAll(RegExp(r'[^\w]'), '');
  //     if (cleanWord.isEmpty) return null;

  //     final response = await http.get(
  //       Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$cleanWord'),
  //     ).timeout(Duration(seconds: 5));

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       if (data is List && data.isNotEmpty) {
  //         return data[0];
  //       }
  //     }
  //     return null;
  //   } catch (e) {
  //     return null;
  //   }
  // }

  void _showWordMeaningBottomSheet(BuildContext context, String word) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
              child: Selector<ChatDetailsProvider,(WordMeaningResponse?,ProviderStatusEnum)>(
                selector: (context, provider) => (provider.meanings, provider.fetchWordMeaningStatus),
                builder: (context,data, child) {
                  final (meaning, status) = data;
                  if (status == ProviderStatusEnum.loading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16.h),
                          Text(
                            'Looking up "$word"...',
                            style: GoogleFonts.dmSans(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (status == ProviderStatusEnum.error) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.r),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 48.sp, color: Colors.grey),
                            SizedBox(height: 16.h),
                            Text(
                              'No definition found for "$word"',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final meanings = meaning?.meanings ?? [];
                  final phonetic = meaning?.phonetics?.first.text;

                  return ListView(
                    controller: scrollController,
                    padding: EdgeInsets.all(20.r),
                    children: [
                      Center(
                        child: Container(
                          width: 40.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        word.toLowerCase(),
                        style: GoogleFonts.dmSans(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w700,
                          color: ColorConstants.primaryColor,
                        ),
                      ),
                      if (phonetic != null) ...[
                        SizedBox(height: 4.h),
                        Text(
                          phonetic,
                          style: GoogleFonts.dmSans(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                      SizedBox(height: 24.h),
                      ...meanings.map((meaning) {
                        final partOfSpeech = meaning.partOfSpeech;
                        final definitions = meaning.definitions;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (partOfSpeech != null) ...[
                              Text(
                                partOfSpeech,
                                style: GoogleFonts.dmSans(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: ColorConstants.primaryColor,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              SizedBox(height: 12.h),
                            ],
                            if(definitions != null)
                            ...definitions.take(3).map((def) {
                              final definition = def.definition;
                              final example = def.example;

                              return Padding(
                                padding: EdgeInsets.only(bottom: 16.h),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (definition != null) ...[
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '• ',
                                            style: GoogleFonts.dmSans(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              definition,
                                              style: GoogleFonts.dmSans(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (example != null) ...[
                                      SizedBox(height: 4.h),
                                      Padding(
                                        padding: EdgeInsets.only(left: 16.w),
                                        child: Text(
                                          '"$example"',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.grey.shade600,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                            SizedBox(height: 8.h),
                          ],
                        );
                      }).toList(),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  List<TextSpan> _buildInteractiveTextSpans(BuildContext context, String message, bool isSender) {
    final words = message.split(' ');
    final List<TextSpan> spans = [];

    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      final recognizer = LongPressGestureRecognizer()
        ..onLongPress = () {
          Future.microtask(() {
            Provider.of<ChatDetailsProvider>(context, listen: false).fetchWordMeaning(word: word);
          });
          _showWordMeaningBottomSheet(context, word);
        };

      spans.add(
        TextSpan(
          text: word + (i < words.length - 1 ? ' ' : ''),
          style: GoogleFonts.dmSans(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: isSender ? Colors.white : Colors.black,
          ),
          recognizer: recognizer,
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final isSender = chat.userId == null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment:
          isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isSender) ...[
          CircularProfileIcon(
            colors: user.color.split(','),
            initials: user.name.initials,
            radius: 32.r,
          ),
          SizedBox(width: 8.w),
        ],
        Column(
          crossAxisAlignment: isSender? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: 0.5.sw),
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: isSender ? ColorConstants.primaryColor : Colors.grey.shade200,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12.r),
                  bottomRight: Radius.circular(12.r),
                  topLeft:
                      isSender ? Radius.circular(12.r) : Radius.circular(4.r),
                  topRight:
                      isSender ? Radius.circular(4.r) : Radius.circular(12.r),
                ),
              ),
              child: RichText(
                text: TextSpan(
                  children: _buildInteractiveTextSpans(context, chat.message, isSender),
                ),
              ),
            ),
            SizedBox(height: 4.h,),
            Text(
              chat.time ?? '',
              style: GoogleFonts.dmSans(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        if (isSender) ...[
          SizedBox(width: 8.w),
          CircularProfileIcon(
            colors: ['0xFFE040FB', '0xFFE91E63'],
            initials: 'You',
            radius: 32.r,
          ),
        ],
      ],
    );
  }
}
