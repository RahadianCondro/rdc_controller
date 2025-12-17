import 'package:flutter/foundation.dart';

class ControllerState extends ChangeNotifier {
  int joyX = 128;  // Neutral: 128 (0-255)
  int joyY = 128;
  int button1 = 0;  // Bitmask untuk tombol (e.g., bit 2: open gripper)
  int button2 = 0;
  int speed = 100;  // 0-255, default 100
  int mode = 0;     // 0: normal, 1: slow, 2: fast

  void updateJoystick(int x, int y) {
    joyX = x;
    joyY = y;
    notifyListeners();
  }

  void toggleButton(int bit, bool on, {bool isButton1 = true}) {
    if (isButton1) {
      if (on) {
        button1 |= (1 << bit);
      } else {
        button1 &= ~(1 << bit);
      }
    } else {
      // Sama untuk button2 jika perlu
    }
    notifyListeners();
  }

  void setSpeed(int newSpeed) {
    speed = newSpeed.clamp(0, 255);
    notifyListeners();
  }

  void setMode(int newMode) {
    mode = newMode;
    notifyListeners();
  }

  void reset() {
    joyX = 128;
    joyY = 128;
    button1 = 0;
    button2 = 0;
    speed = 100;
    mode = 0;
    notifyListeners();
  }
}