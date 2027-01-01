import 'package:flutter/material.dart';
import '../models/block.dart';

/// Shared renderer for editor thumbnails and local audience preview.
class SongSlide extends StatelessWidget {
  final Block block;
  const SongSlide({super.key, required this.block});

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.contain,
    child: SizedBox(
      width: block.resolutionWidth,
      height: block.resolutionHeight,
      child: ColoredBox(
        color: block.backgroundColor,
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          for (var i = 0; i < block.texts.length; i++)
            Positioned(
              left: block.textPositions[i].dx,
              top: block.textPositions[i].dy,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: block.resolutionWidth),
                child: Text(block.texts[i], textAlign: block.textAlign,
                  style: TextStyle(color: block.textColor, fontSize: 32)),
              ),
            ),
        ]),
      ),
    ),
  );
}
