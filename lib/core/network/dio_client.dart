import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Dio createDioClient({required String apiKey}) {
  print('[dioProvider] TMDB_API_KEY = $apiKey');

  final dio = Dio(
    BaseOptions(
      baseUrl: dotenv.env['BASE_URL'] ?? 'https://api.themoviedb.org/3',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      queryParameters: {
        "api_key": apiKey,
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        print('\n[REQUEST]');
        print('[${options.method}] ${options.uri}');
        print('Headers: ${options.headers}');
        print('Query: ${options.queryParameters}');
        if (options.data != null) {
          print('Body: ${options.data}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('\n[RESPONSE]');
        print('URL: ${response.requestOptions.uri}');
        print('Status: ${response.statusCode}');
        print('Data: ${response.data}');
        handler.next(response);
      },
      onError: (DioException e, handler) {
        print('\n[ERROR]');
        print('URL: ${e.requestOptions.uri}');
        print('Message: ${e.message}');
        if (e.response != null) {
          print('Status: ${e.response?.statusCode}');
          print('Data: ${e.response?.data}');
        }
        handler.next(e);
      },
    ),
  );

  return dio;
}

