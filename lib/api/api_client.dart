import 'package:dio/dio.dart';

class ApiClient {
  // الـ Base URL بتاع TMDB ثابت
  final String baseUrl = "https://api.themoviedb.org/3";
  
  // حط الـ API Key بتاعك هنا بين الدبل كوتيشن
  final String apiKey = "196b380e2343151da1b01209eeca71ab"; 

  late Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        // عشان نبعت الـ API Key مع كل Request كاستعلام (Query Parameter)
        queryParameters: {"api_key": apiKey}, 
        receiveDataWhenStatusError: true,
      ),
    );
  }

  // دالة لجلب الداتا (Get Request)
  Future<Response> getData(String uri, {Map<String, dynamic>? queryParams}) async {
    try {
      // لو فيه parameters إضافية بنبعتها (زي رقم الصفحة أو البحث)
      Map<String, dynamic> params = {"api_key": apiKey};
      if (queryParams != null) {
        params.addAll(queryParams);
      }

      Response response = await dio.get(uri, queryParameters: params);
      return response;
    } catch (e) {
      rethrow;
    }
  }
}