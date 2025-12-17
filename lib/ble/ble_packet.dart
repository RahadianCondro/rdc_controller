import 'dart:typed_data';
import '../core/constants.dart';
import '../models/controller_state.dart';

Uint8List buildPacket(ControllerState state) {
  final data = Uint8List(12);
  data[0] = PACKET_HEADER;
  data[1] = state.joyX;
  data[2] = state.joyY;
  data[3] = 0;  // Reserved
  data[4] = 0;  // Reserved
  data[5] = state.button1;
  data[6] = state.button2;
  data[7] = 0;  // D-Pad/reserved
  data[8] = state.speed;
  data[9] = state.mode;

  int checksum = 0;
  for (int i = 1; i <= 9; i++) {
    checksum ^= data[i];
  }
  data[10] = checksum;
  data[11] = PACKET_FOOTER;

  return data;
}