import 'package:flutter/material.dart';
import '../models/block.dart';
import '../utils/on_right_click.dart';
import '../utils/color_picker.dart';
import '../utils/resolution_manager.dart';


class PolaroidBlock extends StatelessWidget {
  final int index;
  final Block block;
  final List<Block> allBlocks; // ← добавили
  final bool isSelected;
  final VoidCallback onTap;
  final ValueChanged<int> onDelete;
  final ValueChanged<int> onBlockUpdated;
  final double polaroidHeight;


  const PolaroidBlock({
    super.key,
    required this.index,
    required this.block,
    required this.allBlocks, // ← добавили
    required this.isSelected,
    required this.onTap,
    required this.onDelete,
    required this.onBlockUpdated,
    this.polaroidHeight = 120.0,
  });


  @override
  Widget build(BuildContext context) {
    final resolutionManager = ResolutionManager();


    return ValueListenableBuilder<Size>(
      valueListenable: resolutionManager.resolutionNotifier,
      builder: (context, currentSize, _) {
        final aspectRatio = currentSize.width / currentSize.height;
        final polaroidWidth = polaroidHeight * aspectRatio;
        final scaleFactor = polaroidHeight / currentSize.height;


        return Material(
          color: Colors.transparent,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            onSecondaryTapDown: (details) =>
                _handleRightClick(context, details.globalPosition),
            child: Container(
              width: polaroidWidth,
              height: polaroidHeight,
              decoration: _buildPolaroidDecoration(isSelected).copyWith(
                color: block.backgroundColor,
              ),
              child: Stack(
                children: [
                  ..._buildTextElements(block, scaleFactor),
                  _buildTitleBar(block, polaroidHeight),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  Future<void> _handleRightClick(BuildContext context, Offset position) async {
    debugPrint('Right click on block $index at $position');
    await onRightClick(
      context: context,
      index: index,
      position: position,
      blocks: allBlocks, // ← теперь передаём полный список
      onBlockUpdated: onBlockUpdated,
      selectedBlockIndex: isSelected ? index : -1,
      pickColor: pickColor,
      onDelete: onDelete,
    );
  }


  BoxDecoration _buildPolaroidDecoration(bool isSelected) {
    return BoxDecoration(
      color: Colors.white,
      boxShadow: const [
        BoxShadow(color: Colors.black26, offset: Offset(4, 4), blurRadius: 6),
      ],
      border: Border.all(
        color: isSelected ? Colors.blueAccent : Colors.grey.shade300,
        width: 3,
      ),
    );
  }


  List<Widget> _buildTextElements(Block block, double scaleFactor) {
    return block.texts.asMap().entries.map((entry) {
      final i = entry.key;
      return Positioned(
        left: block.textPositions[i].dx * scaleFactor,
        top: block.textPositions[i].dy * scaleFactor,
        child: Text(
          block.texts[i],
          style: TextStyle(
            color: block.textColor,
            fontSize: 16 * scaleFactor,
          ),
        ),
      );
    }).toList();
  }


  Widget _buildTitleBar(Block block, double height) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: height * 0.16,
        width: double.infinity,
        color: Colors.grey.shade900,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          block.title,
          style: TextStyle(
            fontSize: height * 0.10,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
