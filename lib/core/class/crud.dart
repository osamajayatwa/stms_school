import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/functions/checkinternet.dart';

class Crud {
Future<Either<StatusRequest, Map>> postData(
    String linkurl,
    Map data, {
    Map<String, String>? headers, 
  }) async {
    if (await checkInternet()) {
    
      final response = await http.post(
        Uri.parse(linkurl),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map responsebody = jsonDecode(response.body);
        return Right(responsebody);
      } else {
        return const Left(StatusRequest.serverfailure);
      }
    } else {
      return const Left(StatusRequest.offlinefailure);
    }
  }

  Future<Either<StatusRequest, Map>> Data(
      String linkurl, Map<String, dynamic> params) async {
    if (await checkInternet()) {
      try {
        final uri = Uri.parse(linkurl).replace(queryParameters: params);

        final response = await http.get(uri);

        print("Response: ${response.body}");
        if (response.statusCode == 200 || response.statusCode == 201) {
          final Map<String, dynamic> responseBody = jsonDecode(response.body);
          return Right(responseBody);
        } else {
          return const Left(StatusRequest.serverfailure);
        }
      } catch (e) {
        print("Exception: $e");
        return const Left(StatusRequest.failure);
      }
    } else {
      return const Left(StatusRequest.offlinefailure);
    }
  }

  Future<Either<StatusRequest, Map>> getData(
    String linkurl,
    Map<String, dynamic> params, {
    Map<String, String>? headers,
  }) async {
    if (await checkInternet()) {
      final uri = Uri.parse(linkurl).replace(queryParameters: params);

      final response = await http.get(
        uri,
        headers: headers,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        return Right(responseBody);
      } else {
        return const Left(StatusRequest.serverfailure);
      }
    } else {
      return const Left(StatusRequest.offlinefailure);
    }
  }
}






// import 'dart:async';
// import 'dart:convert';
// import 'package:dio/dio.dart';
// import 'package:dartz/dartz.dart';
// import 'package:stms_school/core/class/statusrequest.dart';
// import 'package:stms_school/core/functions/checkinternet.dart';

// class ApiService {
//   final Dio _dio;

//   ApiService({BaseOptions? options})
//       : _dio = Dio(options ??
//             BaseOptions(
//               connectTimeout: const Duration(seconds: 15),
//               receiveTimeout: const Duration(seconds: 15),
//             )) {
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) {
//           print("➡️ [REQUEST] ${options.method} ${options.uri}");
//           print("Headers: ${options.headers}");
//           print("Data: ${options.data}");
//           return handler.next(options);
//         },
//         onResponse: (response, handler) {
//           print("✅ [RESPONSE] ${response.statusCode}: ${response.data}");
//           return handler.next(response);
//         },
//         onError: (DioError e, handler) {
//           print("❌ [ERROR] ${e.response?.statusCode} - ${e.message}");
//           return handler.next(e);
//         },
//       ),
//     );
//   }

//   /// Generic GET request
//   Future<Either<StatusRequest, Map<String, dynamic>>> get(
//     String url, {
//     Map<String, dynamic>? queryParameters,
//     Map<String, String>? headers,
//   }) async {
//     if (!await checkInternet()) return const Left(StatusRequest.offlinefailure);

//     try {
//       final response = await _dio.get(
//         url,
//         queryParameters: queryParameters,
//         options: Options(headers: headers),
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return Right(response.data);
//       } else {
//         return const Left(StatusRequest.serverfailure);
//       }
//     } on DioError catch (e) {
//       return _handleDioError(e);
//     } catch (e) {
//       print("Exception: $e");
//       return const Left(StatusRequest.failure);
//     }
//   }

//   /// Generic POST request
//   Future<Either<StatusRequest, Map<String, dynamic>>> post(
//     String url,
//     Map<String, dynamic> data, {
//     Map<String, String>? headers,
//   }) async {
//     if (!await checkInternet()) return const Left(StatusRequest.offlinefailure);

//     try {
//       final response = await _dio.post(
//         url,
//         data: data,
//         options: Options(headers: headers),
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return Right(response.data);
//       } else {
//         return const Left(StatusRequest.serverfailure);
//       }
//     } on DioError catch (e) {
//       return _handleDioError(e);
//     } catch (e) {
//       print("Exception: $e");
//       return const Left(StatusRequest.failure);
//     }
//   }

//   /// Error handler for Dio
//   Either<StatusRequest, Map<String, dynamic>> _handleDioError(DioError e) {
//     if (e.type == DioErrorType.connectionTimeout ||
//         e.type == DioErrorType.receiveTimeout) {
//       return const Left(StatusRequest.timeout);
//     } else if (e.type == DioErrorType.badResponse) {
//       return const Left(StatusRequest.serverfailure);
//     } else if (e.type == DioErrorType.unknown) {
//       return const Left(StatusRequest.failure);
//     }
//     return const Left(StatusRequest.failure);
//   }
// }
