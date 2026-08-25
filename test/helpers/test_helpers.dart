import 'package:mocktail/mocktail.dart';
import 'package:news_bay/src/feature/authentication/data/datasources/auth_local_data_source.dart';
import 'package:news_bay/src/feature/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:news_bay/src/feature/authentication/domain/repositories/auth_repository.dart';
import 'package:news_bay/src/feature/home/data/datasources/posts_remote_data_source.dart';
import 'package:news_bay/src/feature/home/domain/repositories/posts_repository.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockPostsRemoteDataSource extends Mock implements PostsRemoteDataSource {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockPostsRepository extends Mock implements PostsRepository {}
