import 'package:flutter/material.dart';
import 'package:flutter_joystick/flutter_joystick.dart';
import '../core/utils.dart';
import '../models/controller_state.dart';
import 'package:provider/provider.dart';

class JoystickWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<ControllerState>(context);
    
    // Ukuran joystick yang lebih kecil untuk landscape
    return SizedBox(
      width: 220,  // Dikurangi dari 250
      height: 220, // Dikurangi dari 250
      child: Joystick(
        mode: JoystickMode.all,
        listener: (details) {
          final x = mapJoystick(details.x);
          final y = mapJoystick(-details.y);  // Invert Y untuk maju/mundur
          state.updateJoystick(x, y);
        },
      ),
    );
  }
}