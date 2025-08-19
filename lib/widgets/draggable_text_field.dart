import 'package:flutter/material.dart';

class DraggableTextField extends StatefulWidget {
  final TextEditingController controller;
  final Offset position;
  final double minWidth;
  final double minHeight;
  final double maxWidth;
  final Color textColor;
  final bool moveMode;
  final Function(Offset) onUpdatePosition;
  final VoidCallback onTapCreateText;


  const DraggableTextField({
    super.key,
    required this.controller,
    required this.position,
    required this.maxWidth,
    this.minWidth = 100,
    this.minHeight = 40,
    required this.textColor,
    required this.moveMode,
    required this.onUpdatePosition,
    required this.onTapCreateText,
  });


  @override
  State<DraggableTextField> createState() => _DraggableTextFieldState();
}


class _DraggableTextFieldState extends State<DraggableTextField> {
  late Offset _offset;
  late FocusNode _focusNode;


  @override
  void initState() {
    super.initState();
    _offset = widget.position;
    _focusNode = FocusNode();
    if (widget.controller.text.isEmpty && !widget.moveMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
    }
  }


  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _offset.dx,
      top: _offset.dy,
      child: MouseRegion(
        cursor: widget.moveMode ? SystemMouseCursors.move : SystemMouseCursors.text,
        child: Stack(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: widget.minWidth,
                maxWidth: widget.maxWidth,
                minHeight: widget.minHeight,
              ),
              child: AbsorbPointer(
                absorbing: widget.moveMode,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  maxLines: null,
                  style: TextStyle(color: widget.textColor),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.all(8),
                  ),
                ),
              ),
            ),
            if (widget.moveMode)
              Positioned.fill(
                child: GestureDetector(
                  onPanUpdate: (details) => setState(() => _offset += details.delta),
                  onPanEnd: (_) => widget.onUpdatePosition(_offset),
                  behavior: HitTestBehavior.translucent,
                ),
              ),
          ],
        ),
      ),
    );
  }
}