import 'package:flutter/material.dart';
import '../models/block.dart';
import '../utils/on_right_click.dart';
import '../utils/color_picker.dart';
import 'song_slide.dart';

class PolaroidBlock extends StatelessWidget {
  final int index;
  final Block block;
  final List<Block> allBlocks;
  final bool isSelected;
  final VoidCallback onTap;
  final ValueChanged<int> onDelete;
  final ValueChanged<int> onBlockUpdated;
  final double polaroidHeight;

  const PolaroidBlock({
    super.key, required this.index, required this.block,
    required this.allBlocks, required this.isSelected, required this.onTap,
    required this.onDelete, required this.onBlockUpdated,
    this.polaroidHeight = 120,
  });

  @override
  Widget build(BuildContext context) {
    final width = polaroidHeight * block.resolutionWidth / block.resolutionHeight;
    return GestureDetector(
      onTap: onTap,
      onSecondaryTapDown: (details) => onRightClick(
        context: context, index: index, position: details.globalPosition,
        blocks: allBlocks, onBlockUpdated: onBlockUpdated,
        selectedBlockIndex: isSelected ? index : -1,
        pickColor: pickColor, onDelete: onDelete,
      ),
      child: Container(
        width: width,
        decoration: BoxDecoration(border: Border.all(
          color: isSelected ? Colors.blueAccent : Colors.grey, width: 2)),
        child: Column(children: [
          SizedBox(height: polaroidHeight, child: SongSlide(block: block)),
          Container(color: Colors.grey.shade900, width: double.infinity,
            padding: const EdgeInsets.all(6),
            child: Text(block.title, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}
