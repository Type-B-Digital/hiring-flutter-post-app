import 'package:get_it/get_it.dart';
import 'package:news_bay/src/core/network/api_client.dart';
import 'package:news_bay/src/core/services/global_key_services.dart';
import 'package:news_bay/src/core/storage/secure_storage_service.dart';
import 'package:news_bay/src/feature/authentication/data/datasources/auth_local_data_source.dart';
import 'package:news_bay/src/feature/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:news_bay/src/feature/authentication/data/repositories/auth_repository_impl.dart';
import 'package:news_bay/src/feature/authentication/domain/repositories/auth_repository.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_bloc.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_bloc.dart';
import 'package:news_bay/src/feature/home/data/datasources/posts_remote_data_source.dart';
import 'package:news_bay/src/feature/home/data/repositories/posts_repository_impl.dart';
import 'package:news_bay/src/feature/home/domain/repositories/posts_repository.dart';

final GetIt sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
  sl.registerLazySingleton<GlobalKeyServices>(() => GlobalKeyServices());

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      storageService: sl<SecureStorageService>(),
      globalKeyServices: sl<GlobalKeyServices>(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl<SecureStorageService>()),
  );
  sl.registerLazySingleton<PostsRemoteDataSource>(
    () => PostsRemoteDataSourceImpl(sl<ApiClient>()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton<PostsRepository>(
    () => PostsRepositoryImpl(remoteDataSource: sl<PostsRemoteDataSource>()),
  );

  // Blocs
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(authRepository: sl<AuthRepository>()),
  );
  sl.registerFactory<PostsBloc>(
    () => PostsBloc(postsRepository: sl<PostsRepository>()),
  );
  sl.registerFactory<PostDetailBloc>(
    () => PostDetailBloc(postsRepository: sl<PostsRepository>()),
  );
}
