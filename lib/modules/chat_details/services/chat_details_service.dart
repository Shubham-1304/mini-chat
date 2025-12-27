

import 'package:mysivi_task/core/helper/api_base_helper.dart';
import 'package:mysivi_task/core/models/chat_response_model.dart';
import 'package:mysivi_task/core/models/word_meaning_response_model.dart';
import 'package:mysivi_task/core/utils/api_constants.dart';

class ChatDetailsService {
  ChatDetailsService(this._apiBaseHelper);

  final ApiBaseHelper _apiBaseHelper;

  Future<List<ChatModel>> getChatsReceived({required int userId}) async {
    try{
    final chats = await _apiBaseHelper.get(endpoint: '${ApiConstants.chatsEndpoint}?postId=$userId',exactEndpoint: true,);
    return (chats as List).map((chat) => ChatModel.fromDummyApi(chat)).toList();
    }catch(e){
      print("error: $e");
      throw Exception("Error while fetching chats");
    }
  }

  Future<List<WordMeaningResponse>> getWordMeaning({required String word}) async {
    try{
      final wordMeaning = await _apiBaseHelper.get(endpoint: '${ApiConstants.wordMeaningEndpoint}$word',exactEndpoint: true,);

      return (wordMeaning as List).map((e) =>  WordMeaningResponse.fromJson(e)).toList();
    }catch(e){
      print("error: $e");
      throw Exception("Error while fetching word meaning");
    }
  }



}