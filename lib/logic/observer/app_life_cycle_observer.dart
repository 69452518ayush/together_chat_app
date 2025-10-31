import 'package:flutter/cupertino.dart';
import 'package:together_chat_aap/data/repositories/chat_repositories.dart';

class AppLifeCycleObserver extends WidgetsBindingObserver{
  final String userId;
  final ChatRepository chatRepository;

  AppLifeCycleObserver({required this.userId, required this.chatRepository});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // TODO: implement didChangeAppLifecycleState
    super.didChangeAppLifecycleState(state);
    switch(state){
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        chatRepository.updateOnlineStatus(userId, false);


        break;
      case AppLifecycleState.resumed:
      chatRepository.updateOnlineStatus(userId, true);
      default:
        break;
    }
  }
}