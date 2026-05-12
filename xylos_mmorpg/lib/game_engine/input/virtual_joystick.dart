/// VirtualJoystick — mobile touch joystick widget
/// Reports delta vector to PlayerComponent via callback
library;

import 'package:flutter/material.dart';
import 'package:flame/extensions.dart';

class VirtualJoystick extends StatefulWidget {
  final void Function(Offset delta) onMove;
  final void Function() onRelease;
  final double size;
  final double knobSize;

  const VirtualJoystick({
    super.key,
    required this.onMove,
    required this.onRelease,
    this.size = 120,
    this.knobSize = 50,
  });

  @override
  State<VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<VirtualJoystick> {
  Offset _knobOffset = Offset.zero;
  bool _active = false;

  double get _maxRadius => (widget.size - widget.knobSize) / 2;

  void _onPanStart(DragStartDetails d) {
    setState(() => _active = true);
  }

  void _onPanUpdate(DragUpdateDetails d) {
    Offset raw = _knobOffset + d.delta;
    final dist = raw.distance;
    if (dist > _maxRadius) {
      raw = raw / dist * _maxRadius;
    }
    setState(() => _knobOffset = raw);
    // Normalize to -1..1
    widget.onMove(raw / _maxRadius);
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() {
      _knobOffset = Offset.zero;
      _active = false;
    });
    widget.onRelease();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.08),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: _knobOffset,
              child: Container(
                width: widget.knobSize,
                height: widget.knobSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(
                    alpha: _active ? 0.45 : 0.2,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Action button (Attack / Skill)
class GameActionButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final double size;

  const GameActionButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.size = 60,
  });

  @override
  State<GameActionButton> createState() => _GameActionButtonState();
}

class _GameActionButtonState extends State<GameActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) { setState(() => _pressed = true); widget.onTap(); },
      onTapUp: (_)   => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withValues(alpha: _pressed ? 0.8 : 0.25),
          border: Border.all(
            color: widget.color.withValues(alpha: 0.7),
            width: 2,
          ),
          boxShadow: _pressed
              ? [BoxShadow(color: widget.color.withValues(alpha: 0.4), blurRadius: 12)]
              : [],
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
