import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:together_chat_aap/config/theme/app_theme.dart';
import 'package:together_chat_aap/data/repositories/chat_repositories.dart';
import 'package:together_chat_aap/data/services/service_locator.dart';
import 'package:together_chat_aap/logic/cubits/auth_cubit.dart';
import 'package:together_chat_aap/logic/cubits/auth_state.dart';
import 'package:together_chat_aap/logic/observer/app_life_cycle_observer.dart';
import 'package:together_chat_aap/presentation/home/home_screen.dart';
import 'package:together_chat_aap/presentation/screens/auth/login_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:together_chat_aap/router/app_router.dart';

void main() async {
  await setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppLifeCycleObserver _lifeCycleObserver;

  @override
  void initState() {
    getIt<AuthCubit>().stream.listen((state) {
      if (state.status == AuthStatus.authenticated && state.user != null) {
        _lifeCycleObserver = AppLifeCycleObserver(
            userId: state.user!.uid, chatRepository: getIt<ChatRepository>());
      }
      WidgetsBinding.instance.addObserver(_lifeCycleObserver);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: MaterialApp(
            title: 'Messenger App',
            navigatorKey: getIt<AppRouter>().navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: BlocBuilder<AuthCubit, AuthState>(
              bloc: getIt<AuthCubit>(),
              builder: (context, state) {
                if (state.status == AuthStatus.initial) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state.status == AuthStatus.authenticated) {
                  return const HomeScreen();
                }
                return const LoginScreen();
              },
            ),
            ),
        );
    }
}