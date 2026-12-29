import '../../../core/network/api_client.dart';
import '../../../core/network/json_decode.dart';
import '../domain/widget_pack.dart';

/// 小组件适配包仓库：列表 + 下载。
abstract interface class WidgetPackRepository {
  Future<List<WidgetPackSummary>> listPacks();
  Future<WidgetPack> downloadPack(String id);
}

/// deepal-log-api 实现：`GET /api/widget-packs` 与 `GET /api/widget-packs/{id}`。
class HttpWidgetPackRepository implements WidgetPackRepository {
  HttpWidgetPackRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<WidgetPackSummary>> listPacks() async {
    final json = await _client.getJson('/api/widget-packs');
    return decodeResponse(
      () => [
        for (final raw in jsonArray(json['packs'], 'packs'))
          parseWidgetPackSummary(raw),
      ],
    );
  }

  @override
  Future<WidgetPack> downloadPack(String id) async {
    final json = await _client.getJson('/api/widget-packs/$id');
    return decodeResponse(() => parseWidgetPack(json));
  }
}
