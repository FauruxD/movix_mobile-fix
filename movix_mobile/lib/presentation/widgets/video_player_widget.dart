import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/video_source_model.dart';
import 'archive_embed_web_player.dart';
import 'web_video_player.dart';

class VideoPlayerWidget extends StatelessWidget {
  const VideoPlayerWidget({
    super.key,
    required this.source,
    this.startAt = Duration.zero,
    this.onPositionChanged,
  });

  final VideoSource source;
  final Duration startAt;
  final ValueChanged<Duration>? onPositionChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final player = source.isArchiveEmbed
            ? buildArchiveEmbedWebPlayer(source.url)
            : buildWebVideoPlayer(
                url: source.url,
                startAt: startAt,
                onPositionChanged: onPositionChanged,
              );

        final content = Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Colors.black, child: player),
            if (source.url.isEmpty)
              Container(
                color: Colors.black,
                alignment: Alignment.center,
                child: Text(
                  'Video belum tersedia.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ),
          ],
        );

        if (constraints.hasBoundedHeight) return content;
        return AspectRatio(aspectRatio: 16 / 9, child: content);
      },
    );
  }
}
