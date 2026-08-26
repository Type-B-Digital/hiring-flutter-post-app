import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:newsbay/core/constants/app_constants.dart';
import 'package:newsbay/core/network/api_client.dart';
import 'package:newsbay/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:newsbay/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:newsbay/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:newsbay/features/auth/domain/repositories/auth_repository.dart';
import 'package:newsbay/features/auth/domain/usecases/get_cached_user_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/login_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/logout_use_case.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:newsbay/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:newsbay/features/posts/data/repositories/posts_repository_impl.dart';
import 'package:newsbay/features/posts/domain/repositories/posts_repository.dart';
import 'package:newsbay/features/posts/domain/usecases/get_post_details_use_case.dart';
import 'package:newsbay/features/posts/domain/usecases/get_posts_use_case.dart';
import 'package:newsbay/features/posts/domain/usecases/search_posts_use_case.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_bloc.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  _initCore();
  _initAuth();
  _initPosts();
}

void _initCore() {
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  getIt.registerLazySingleton<Dio>(
    () => ApiClient.createDio(
      tokenProvider: () =>
          getIt<FlutterSecureStorage>().read(key: AppConstants.tokenKey),
    ),
  );
}

void _initAuth() {
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      getCachedUserUseCase: getIt<GetCachedUserUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
    ),
  );

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dio: getIt<Dio>()),
  );

  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(storage: getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      localDataSource: getIt<AuthLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<GetCachedUserUseCase>(
    () => GetCachedUserUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );
}

void _initPosts() {
  getIt.registerFactory<PostsBloc>(
    () => PostsBloc(
      getPostsUseCase: getIt<GetPostsUseCase>(),
      searchPostsUseCase: getIt<SearchPostsUseCase>(),
    ),
  );

  getIt.registerLazySingleton<PostsRemoteDataSource>(
    () => PostsRemoteDataSourceImpl(dio: getIt<Dio>()),
  );

  getIt.registerLazySingleton<PostsRepository>(
    () => PostsRepositoryImpl(
      remoteDataSource: getIt<PostsRemoteDataSource>(),
    ),
  );

  getIt.registerLazySingleton<GetPostsUseCase>(
    () => GetPostsUseCase(getIt<PostsRepository>()),
  );

  getIt.registerLazySingleton<SearchPostsUseCase>(
    () => SearchPostsUseCase(getIt<PostsRepository>()),
  );

  getIt.registerLazySingleton<GetPostDetailsUseCase>(
    () => GetPostDetailsUseCase(getIt<PostsRepository>()),
  );
}
