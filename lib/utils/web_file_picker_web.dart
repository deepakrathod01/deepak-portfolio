import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'attachment_model.dart';

Future<List<PickedAttachment>> pickWebAttachments() async {
  final completer = Completer<List<PickedAttachment>>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..multiple = true
    ..accept = 'image/*,.pdf,.doc,.docx,.txt,.zip';

  input.onChange.listen((_) async {
    final fileList = input.files;
    if (fileList == null || fileList.length == 0) {
      if (!completer.isCompleted) completer.complete(const []);
      return;
    }

    final results = <PickedAttachment>[];
    for (int i = 0; i < fileList.length; i++) {
      final file = fileList.item(i);
      if (file == null) continue;
      final buffer = await file.arrayBuffer().toDart;
      final bytes = buffer.toDart.asUint8List();
      results.add(
        PickedAttachment(
          name: file.name,
          bytes: bytes,
          sizeBytes: bytes.length,
        ),
      );
    }

    if (!completer.isCompleted) completer.complete(results);
  });

  input.click();
  return completer.future;
}
