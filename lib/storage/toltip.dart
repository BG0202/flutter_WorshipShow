import 'package:flutter/material.dart';

class CursorTooltip extends StatefulWidget {
  final Widget child;
  final String message;


  const CursorTooltip({super.key, required this.child, required this.message});


  @override
  State<CursorTooltip> createState() => _CursorTooltipState();
}


class _CursorTooltipState extends State<CursorTooltip> {
  OverlayEntry? _overlayEntry;


  void _showTooltip(Offset position) {
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: position.dx + 12, // сдвигаем чуть вправо от курсора
        top: position.dy - 30,   // и выше курсора
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              widget.message,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }


  void _hideTooltip() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }


  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        _overlayEntry?.remove();
        _showTooltip(event.position);
      },
      onExit: (_) => _hideTooltip(),
      child: widget.child,
    );
  }
}


