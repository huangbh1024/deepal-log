/// 联调 `POST /api/ocr/receipt` 用的内置票据图片。
///
/// 后端 OCR 目前是 DemoRecognizer：按图片内容哈希稳定返回三张示例票据。
/// 客户端还没接系统选图器，这里内置三张内容不同的 1×1 PNG 模拟「选图识别」，
/// 让「选图识别 / 换一张测试」真正走接口拿到识别结果；
/// 接入真实 OCR 与选图器后删除本文件。
class OcrDemoReceipt {
  const OcrDemoReceipt({required this.filename, required this.base64Png});

  final String filename;

  /// PNG 图片的 base64；三张内容不同，分别命中服务端三张示例票据（下标 0/1/2）。
  final String base64Png;
}

const List<OcrDemoReceipt> ocrDemoReceipts = [
  OcrDemoReceipt(
    filename: 'receipt-demo-charge.png',
    base64Png: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  ),
  OcrDemoReceipt(
    filename: 'receipt-demo-catl.png',
    base64Png: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYIJkZWVwYWwtbG9nLWRlbW8tNQ==',
  ),
  OcrDemoReceipt(
    filename: 'receipt-demo-parking.png',
    base64Png: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYIJkZWVwYWwtbG9nLWRlbW8tMQ==',
  ),
];
