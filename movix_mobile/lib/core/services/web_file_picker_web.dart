import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'web_file_picker_model.dart';

Future<PickedWebFile?> pickPosterFile() {
  final completer = Completer<PickedWebFile?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/jpeg,image/png,image/webp'
    ..style.display = 'none';

  web.document.body?.append(input);

  void finish(PickedWebFile? file) {
    if (!completer.isCompleted) completer.complete(file);
    input.remove();
  }

  input.addEventListener(
    'change',
    ((web.Event event) {
      final file = input.files?.item(0);
      if (file == null) {
        finish(null);
        return;
      }

      file
          .arrayBuffer()
          .toDart
          .then((buffer) {
            finish(
              PickedWebFile(
                name: file.name,
                bytes: Uint8List.view(buffer.toDart),
              ),
            );
          })
          .catchError((_) {
            finish(null);
          });
    }).toJS,
  );

  input.click();
  return completer.future;
}
