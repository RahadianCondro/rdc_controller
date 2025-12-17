import 'package:flutter/material.dart';
import '../models/controller_state.dart';
import 'package:provider/provider.dart';

class ActionButton extends StatefulWidget {
  final String label;
  final int bit;
  final bool isButton1;
  final VoidCallback? onPressed;
  final IconData? icon;

  const ActionButton({
    super.key,
    required this.label,
    this.bit = 0,
    this.isButton1 = true,
    this.onPressed,
    this.icon,
  });

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<ControllerState>(context, listen: false);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
        child: Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isPressed
                  ? [Colors.cyan[700]!, Colors.blue[800]!]
                  : [Colors.cyan[600]!, Colors.blue[700]!],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isPressed ? Colors.cyan[300]! : Colors.cyan[700]!.withOpacity(0.5),
              width: 2,
            ),
            boxShadow: _isPressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.cyan[900]!.withOpacity(0.5),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: ElevatedButton(
            onPressed: widget.onPressed ??
                () {
                  state.toggleButton(widget.bit, true, isButton1: widget.isButton1);
                },
            onLongPress: () {
              state.toggleButton(widget.bit, false, isButton1: widget.isButton1);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null)
                  Icon(
                    widget.icon,
                    color: Colors.white,
                    size: 36,
                  ),
                if (widget.icon != null) const SizedBox(height: 8),
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}