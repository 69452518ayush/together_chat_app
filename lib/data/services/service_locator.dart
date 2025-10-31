import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:together_chat_aap/data/repositories/auth_repository.dart';
import 'package:together_chat_aap/data/repositories/chat_repositories.dart';
import 'package:together_chat_aap/firebase_options.dart';
import 'package:together_chat_aap/logic/cubits/auth_cubit.dart';
import 'package:together_chat_aap/logic/cubits/chat/chat_cubit.dart';
import 'package:together_chat_aap/router/app_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../repositories/contact_repositories.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  getIt.registerLazySingleton(() => AppRouter());
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton(() => ContactRepository());
  getIt.registerLazySingleton(() => AuthRepository());
  getIt.registerLazySingleton(
    () => AuthCubit(authRepository: AuthRepository()),
  );
  getIt.registerLazySingleton(
    () => ChatCubit(
      chatRepository: ChatRepository(),
      currentUserId: getIt<FirebaseAuth>().currentUser!.uid,
    ),
  );
}
