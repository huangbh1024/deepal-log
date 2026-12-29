import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/widget_reading.dart';

/// 小组件读数上报 / 查询。
abstract interface class WidgetReadingRepository {
  Future<WidgetReading> submit(WidgetReading reading);
  Future<WidgetReading?> latest();
}

/// deepal-log-api 实现：`POST / GET /api/vehicle/widget-reading`。
class HttpWidgetReadingRepository implements WidgetReadingRepository {
  HttpWidgetReadingRepository(this._client);

  final ApiClient _client;

  @override
  Future<WidgetReading> submit(WidgetReading reading) async {
    final json = await _client.postJson(
      '/api/vehicle/widget-reading',
      reading.toJson(),
    );
    return decodeResponse(() => parseWidgetReading(json));
  }

  @override
  Future<WidgetReading?> latest() async {
    try {
      final json = await _client.getJson('/api/vehicle/widget-reading');
      return decodeResponse<WidgetReading>(() => parseWidgetReading(json));
    } on ApiException catch (error) {
      // 还没上报过：服务端返回 404，界面按「暂无」处理。
      if (error.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }
}
