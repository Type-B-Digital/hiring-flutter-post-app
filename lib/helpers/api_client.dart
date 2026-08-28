import 'package:news_bay/library.dart';

abstract class ApiClient {
  Future<dynamic> post(String path, {Map<String, dynamic>? data});
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters});
}

class ApiHelperClient implements ApiClient {
  const ApiHelperClient([ApiHelper? apiHelper]) : _apiHelper = apiHelper;

  final ApiHelper? _apiHelper;

  ApiHelper get _client => _apiHelper ?? ApiHelper.instance;

  @override
  Future<dynamic> post(String path, {Map<String, dynamic>? data}) async {
    final response = await _client.post(path, data: data);
    return response.data;
  }

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    final response = await _client.get(path, queryParameters: queryParameters);
    return response.data;
  }
}
