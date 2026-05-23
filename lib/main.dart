import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'constants/app_colors.dart';
import 'utils/status_bar_config.dart';
import 'constants/app_strings.dart';
import 'cubit/conversations_cubit.dart';
import 'model/conversation_model.dart';
import 'routes/app_routes.dart';
import 'screen/chat_screen.dart';
import 'screen/conversations_screen.dart';
import 'screen/login_screen.dart';
import 'screen/splash_screen.dart';
import 'utils/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  StatusBarConfig.applyLogin();
  runApp(const ShuleDirectApp());
}

class ShuleDirectApp extends StatelessWidget {
  const ShuleDirectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryDark),
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.conversations:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<ConversationsCubit>(),
            child: const ConversationsScreen(),
          ),
        );
      case AppRoutes.chat:
        final conversation = settings.arguments as ConversationModel?;
        if (conversation == null) return null;
        return MaterialPageRoute(
          builder: (_) => ChatScreen(conversation: conversation),
        );
      default:
        return null;
    }
  }
}
