import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../domain/widget_pack.dart';

/// 已下载适配包的本地缓存：重启 App 后不必每次重新下载。
abstract interface class WidgetPackCache {
  Future<WidgetPack?> read(String id);
  Future<void> save(WidgetPack pack);
  Future<void> clear(String id);
}

/// 存在应用私有目录的 `widget_packs/<id>.json`。
class FileWidgetPackCache implements WidgetPackCache {
  FileWidgetPackCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file(String id) async {
    final root = await _directory();
    final folder = Directory(
      '${root.path}${Platform.pathSeparator}widget_packs',
    );
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return File('${folder.path}${Platform.pathSeparator}$id.json');
  }

  @override
  Future<WidgetPack?> read(String id) async {
    try {
      final file = await _file(id);
      if (!await file.exists()) {
        return null;
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return parseWidgetPack(decoded);
    } on Exception {
      // 缓存损坏 / 旧格式：当没下载过，让用户重新下载。
      return null;
    }
  }

  @override
  Future<void> save(WidgetPack pack) async {
    final file = await _file(pack.id);
    await file.writeAsString(jsonEncode(pack.toJson()), flush: true);
  }

  @override
  Future<void> clear(String id) async {
    final file = await _file(id);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
