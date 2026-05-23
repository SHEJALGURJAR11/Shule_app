import 'package:get_it/get_it.dart';

import '../cubit/chat_cubit.dart';
import '../cubit/conversations_cubit.dart';
import '../cubit/login_cubit.dart';
import '../repo/auth_repo.dart';
import '../repo/chat_repo.dart';
import '../repo/conversation_repo.dart';
import '../service/api_client.dart';
import '../service/auth_service.dart';
import '../service/chat_service.dart';
import '../service/storage_service.dart';
import '../service/websocket_service.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  getIt.registerLazySingleton<StorageService>(StorageService.new);
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(getIt<StorageService>()),
  );
  getIt.registerLazySingleton<AuthService>(
    () => AuthService(getIt<ApiClient>(), getIt<StorageService>()),
  );
  getIt.registerLazySingleton<ChatService>(
    () => ChatService(getIt<ApiClient>(), getIt<StorageService>()),
  );
  getIt.registerLazySingleton<WebSocketService>(
    () => WebSocketService(getIt<StorageService>()),
  );

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepo(getIt<AuthService>(), getIt<WebSocketService>()),
  );
  getIt.registerLazySingleton<ConversationRepo>(
    () => ConversationRepo(getIt<ChatService>()),
  );
  getIt.registerLazySingleton<ChatRepo>(
    () => ChatRepo(
      getIt<ChatService>(),
      getIt<WebSocketService>(),
      getIt<StorageService>(),
    ),
  );

  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt<AuthRepo>()));
  getIt.registerFactory<ConversationsCubit>(
    () => ConversationsCubit(getIt<ConversationRepo>()),
  );
  getIt.registerFactory<ChatCubit>(() => ChatCubit(getIt<ChatRepo>()));
}
