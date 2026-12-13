import 'package:dio/dio.dart';

import '../models/ai_model.dart';
import '../models/model_query.dart';

/// A clear Arabic error that the UI can show directly.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// All Hugging Face HTTP calls live in this service, never inside widgets.
class HuggingFaceService {
  HuggingFaceService(this._dio);

  final Dio _dio;

  static const String _modelsPath = '/api/models';

  Future<List<AiModel>> fetchModels(
    ModelQuery query, {
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        _modelsPath,
        queryParameters: query.toQueryParameters(limit: limit, skip: skip),
      );
      final data = response.data;
      if (data is! List) {
        throw const AppException('وصلت بيانات غير متوقعة من الخادم.');
      }

      return data
          .whereType<Map>()
          .map(
            (item) => AiModel.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList(growable: false);
    } on DioException catch (error) {
      throw AppException(_messageFor(error));
    }
  }

  Future<List<AiModel>> fetchTrending({int limit = 8}) {
    return fetchModels(const ModelQuery(), limit: limit);
  }

  Future<AiModel> fetchModelById(String id) async {
    try {
      final encodedId = id.split('/').map(Uri.encodeComponent).join('/');
      final response = await _dio.get<Object?>('$_modelsPath/$encodedId');
      final data = response.data;
      if (data is! Map) {
        throw const AppException('وصلت بيانات غير متوقعة من الخادم.');
      }
      return AiModel.fromJson(
        data.map((key, value) => MapEntry(key.toString(), value)),
      );
    } on DioException catch (error) {
      throw AppException(_messageFor(error));
    }
  }

  String _messageFor(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'الاتصال أخذ وقتًا طويلًا. تأكد من الإنترنت وحاول مرة أخرى.',
      DioExceptionType.connectionError =>
        'لا يوجد اتصال بالإنترنت. وصّل الشبكة ثم اضغط إعادة المحاولة.',
      DioExceptionType.badResponse => _messageForStatus(
        error.response?.statusCode,
      ),
      DioExceptionType.cancel => 'تم إلغاء الطلب. حاول مرة أخرى.',
      _ => 'حدث خطأ أثناء تحميل النماذج. حاول مرة أخرى.',
    };
  }

  String _messageForStatus(int? statusCode) {
    if (statusCode == 404) return 'لم نجد هذا النموذج على Hugging Face.';
    if (statusCode == 429) {
      return 'طلبات كثيرة في وقت قصير. انتظر قليلًا ثم حاول مرة أخرى.';
    }
    if (statusCode != null && statusCode >= 500) {
      return 'خادم Hugging Face غير متاح حاليًا. حاول بعد قليل.';
    }
    return 'رفض الخادم الطلب. غيّر البحث أو الفلاتر وحاول مرة أخرى.';
  }
}
