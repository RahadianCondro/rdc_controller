int mapJoystick(double v) {
  // v from -1.0 to 1.0 -> 0 to 255
  return ((v + 1.0) * 127.5).clamp(0, 255).toInt();
}