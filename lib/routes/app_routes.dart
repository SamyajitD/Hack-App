import 'package:flutter/material.dart';
import '../presentation/main_chat_interface/main_chat_interface.dart';
import '../presentation/profile_settings_screen/profile_settings_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/chat_history_screen/chat_history_screen.dart';
import '../presentation/sign_up_screen/sign_up_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String mainChatInterface = '/main-chat-interface';
  static const String profileSettings = '/profile-settings-screen';
  static const String splash = '/splash-screen';
  static const String login = '/login-screen';
  static const String chatHistory = '/chat-history-screen';
  static const String signUp = '/sign-up-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    mainChatInterface: (context) => const MainChatInterface(),
    profileSettings: (context) => const ProfileSettingsScreen(),
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    chatHistory: (context) => const ChatHistoryScreen(),
    signUp: (context) => const SignUpScreen(),
    // TODO: Add your other routes here
  };
}
