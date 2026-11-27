import 'package:dio/dio.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/NetWork/ErrorMessageModel.dart';


class DioHelper {
  late final Dio _dio;

  // Constructor لتوفير baseUrl و إعدادات أخرى عند الإنشاء
  DioHelper({required String baseUrl, Map<String, dynamic>? headers}) {
    BaseOptions options = BaseOptions(
      baseUrl: baseUrl, // تحديد baseUrl حسب الحاجة
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        if (headers != null) ...headers,
      },
    );

    _dio = Dio(options);

    // Optional: Interceptors for logging/debug
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  // GET
  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
      }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
    } on DioError catch (e) {
      // التعامل مع أخطاء Dio
      if (e.response != null) {
        // إذا كان هناك رد من السيرفر
        throw ServerException(
          errorMessageModel: ErrorMessageModel.fromJson(e.response?.data),
        );
      } else {
        // إذا كان هناك مشكلة في الاتصال أو الشبكة
        throw NetworkException(errorMessage: e.message!);
      }
    } catch (e) {
      // أخطاء غير متوقعة
      throw UnknownException(errorMessage: e.toString());
    }
  }

  // POST
  Future<Response> post(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
      }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
    } on DioError catch (e) {
      // التعامل مع أخطاء Dio
      if (e.response != null) {
        // إذا كان هناك رد من السيرفر
        throw ServerException(
          errorMessageModel: ErrorMessageModel.fromJson(e.response?.data),
        );
      } else {
        // إذا كان هناك مشكلة في الاتصال أو الشبكة
        throw NetworkException(errorMessage: e.message!);
      }
    } catch (e) {
      // أخطاء غير متوقعة
      throw UnknownException(errorMessage: e.toString());
    }
  }

  // PUT
  Future<Response> put(
      String path, {
        dynamic data,
        Map<String, dynamic>? headers,
      }) async {
    try {
      return await _dio.put(
        path,
        data: data,
        options: Options(headers: headers),
      );
    } on DioError catch (e) {
      // التعامل مع أخطاء Dio
      if (e.response != null) {
        // إذا كان هناك رد من السيرفر
        throw ServerException(
          errorMessageModel: ErrorMessageModel.fromJson(e.response?.data),
        );
      } else {
        // إذا كان هناك مشكلة في الاتصال أو الشبكة
        throw NetworkException(errorMessage: e.message!);
      }
    } catch (e) {
      // أخطاء غير متوقعة
      throw UnknownException(errorMessage: e.toString());
    }
  }

  // DELETE
  Future<Response> delete(
      String path, {
        Map<String, dynamic>? headers,
      }) async {
    try {
      return await _dio.delete(
        path,
        options: Options(headers: headers),
      );
    } on DioError catch (e) {
      // التعامل مع أخطاء Dio
      if (e.response != null) {
        // إذا كان هناك رد من السيرفر
        throw ServerException(
          errorMessageModel: ErrorMessageModel.fromJson(e.response?.data),
        );
      } else {
        // إذا كان هناك مشكلة في الاتصال أو الشبكة
        throw NetworkException(errorMessage: e.message!);
      }
    } catch (e) {
      // أخطاء غير متوقعة
      throw UnknownException(errorMessage: e.toString());
    }
  }
}
