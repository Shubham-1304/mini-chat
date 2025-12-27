import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mysivi_task/core/services/injection_container.dart';
import 'package:mysivi_task/modules/chat_details/providers/chat_details_provider.dart';
import 'package:mysivi_task/modules/chat_history/provider/chat_history_provider.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/common/providers/bottom_navigation_provider.dart';
import 'package:mysivi_task/modules/common/ui/screens/bottom_navigation_screen.dart';
import 'package:provider/provider.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => sl<ChatUsersProvider>()),
        ChangeNotifierProvider(create: (context) => sl<BottomNavigationProvider>()),
        ChangeNotifierProvider(create: (context) => sl<ChatDetailsProvider>()),
        ChangeNotifierProvider(create: (context) => sl<ChatHistoryProvider>()),
      ],
      child: ScreenUtilInit(
        useInheritedMediaQuery: true,
        child: MaterialApp(
          title: 'MySivi Task',
          debugShowCheckedModeBanner: false,
          home: const BottomNavigationScreen(),
        ),
      ),
    );
  }
}

