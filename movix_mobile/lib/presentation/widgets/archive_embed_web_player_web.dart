import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

var _archiveEmbedViewId = 0;

Widget buildArchiveEmbedWebPlayer(String embedUrl) {
  final viewType = 'archive-embed-${_archiveEmbedViewId++}';

  ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
    return web.HTMLIFrameElement()
      ..src = embedUrl
      ..style.border = '0'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.backgroundColor = '#000'
      ..allow = 'autoplay; fullscreen; picture-in-picture'
      ..allowFullscreen = true
      ..setAttribute('allowfullscreen', 'true')
      ..setAttribute('webkitallowfullscreen', 'true')
      ..setAttribute('mozallowfullscreen', 'true');
  });

  return HtmlElementView(viewType: viewType);
}
