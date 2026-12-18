import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/network/network_info.dart';
import '../../../app/services/dio_factory.dart';
import 'web_tool_models.dart';

class WebToolException implements Exception {
  const WebToolException(this.failure);
  final WebToolFailure failure;
}

abstract class WebToolsRepository {
  /// One-time code for a tool, by [tool] key or by [path] (`/tools/...`).
  /// Throws [WebToolException].
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  });

  /// Active tools the app may show. Throws [WebToolException].
  Future<List<SiteTool>> siteTools();
}

class DioWebToolsRepository implements WebToolsRepository {
  DioWebToolsRepository(this._dioFactory, this._networkInfo);

  final DioFactory _dioFactory;
  final NetworkInfo _networkInfo;

  @override
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  }) async {
    final body = <String, dynamic>{
      if (tool != null) 'tool': tool,
      if (tool == null && path != null) 'to': path,
      if (theme != null) 'theme': theme,
      if (locale != null) 'locale': locale,
    };
    final response = await _send(
      (dio) => dio.post<dynamic>(ApiEndPoint.webToolsCode, data: body),
    );
    final code = WebToolCode.fromResponse(response);
    if (code == null) throw const WebToolException(WebToolFailure.failed);
    return code;
  }

  @override
  Future<List<SiteTool>> siteTools() async {
    final response = await _send(
      (dio) => dio.get<dynamic>(ApiEndPoint.siteTools),
    );
    return SiteTool.listFromResponse(response);
  }

  Future<dynamic> _send(
    Future<Response<dynamic>> Function(Dio dio) call,
  ) async {
    if (!await _networkInfo.isConnected) {
      throw const WebToolException(WebToolFailure.offline);
    }
    try {
      final dio = await _dioFactory.getDio();
      return (await call(dio)).data;
    } on DioException catch (error) {
      throw WebToolException(failureForDioError(error));
    } catch (_) {
      throw const WebToolException(WebToolFailure.failed);
    }
  }

  static WebToolFailure failureForDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return WebToolFailure.offline;
      default:
        break;
    }
    return switch (error.response?.statusCode) {
      401 => WebToolFailure.signedOut,
      403 => WebToolFailure.forbidden,
      404 => WebToolFailure.notFound,
      _ => WebToolFailure.failed,
    };
  }
}
