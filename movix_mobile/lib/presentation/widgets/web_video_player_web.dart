import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

var _webVideoViewId = 0;

Widget buildWebVideoPlayer({
  required String url,
  required Duration startAt,
  ValueChanged<Duration>? onPositionChanged,
}) {
  final viewType = 'movix-video-${_webVideoViewId++}';

  ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
    final video = web.HTMLVideoElement()
      ..src = url
      ..controls = true
      ..autoplay = false
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.backgroundColor = '#000'
      ..setAttribute('playsinline', 'true');

    if (startAt > Duration.zero) {
      video.currentTime = startAt.inSeconds.toDouble();
    }

    if (onPositionChanged != null) {
      video.addEventListener(
        'timeupdate',
        ((web.Event event) {
          onPositionChanged(Duration(seconds: video.currentTime.floor()));
        }).toJS,
      );
    }

    return video;
  });

  return HtmlElementView(viewType: viewType);
}
