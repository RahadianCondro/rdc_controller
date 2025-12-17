import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/controller_state.dart';
import '../widgets/joystick_widget.dart';
import '../widgets/action_button.dart';
import '../widgets/status_bar.dart';
import '../ble/ble_manager.dart';
import '../ble/ble_packet.dart';
import 'home_screen.dart';

class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key});

  @override
  _ControllerScreenState createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  Timer? _sendTimer;
  late final VoidCallback _connectionListener;

  @override
  void initState() {
    super.initState();
    final bleManager = Provider.of<BleManager>(context, listen: false);
    final state = Provider.of<ControllerState>(context, listen: false);

    _sendTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (bleManager.isConnected) {
        final packet = buildPacket(state);
        bleManager.write(packet);
      }
    });

    _connectionListener = () {
      if (!bleManager.isConnected && mounted) {
        _showDisconnectDialog();
      }
    };
    bleManager.addListener(_connectionListener);
  }

  void _showDisconnectDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1D1E33),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.signal_wifi_off, color: Colors.red[400]),
            const SizedBox(width: 12),
            const Text('Connection Lost', style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
        content: Text(
          'BLE connection to ESP32 has been lost.',
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Provider.of<ControllerState>(context, listen: false).reset();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
            },
            child: Text('Back to Home', style: TextStyle(color: Colors.grey[400])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan[600],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              final bleManager = Provider.of<BleManager>(context, listen: false);
              if (bleManager.connectedDevice != null) {
                bleManager.connect(bleManager.connectedDevice!, autoReconnect: true);
              }
            },
            child: const Text('Reconnect', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    Provider.of<BleManager>(context, listen: false).removeListener(_connectionListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<ControllerState>(context);
    
    String modeText = state.mode == 0 ? 'Normal' : (state.mode == 1 ? 'Slow' : 'Fast');
    Color modeColor = state.mode == 0 ? Colors.cyan : (state.mode == 1 ? Colors.orange : Colors.red);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      body: SafeArea(
        child: Row(
          children: [
            // Kiri: Joystick Section
            Expanded(
              flex: 5,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF0A0E21),
                      const Color(0xFF1D1E33).withOpacity(0.5),
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D1E33),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.cyan[700]!.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan[900]!.withOpacity(0.2),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: JoystickWidget(),
                  ),
                ),
              ),
            ),

            // Kanan: Controls Section
            Expanded(
              flex: 5,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF1D1E33),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Column(
                          children: [
                            // Status Bar & Joystick Values - Combined Top Row
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Transform.scale(
                                    scale: 0.88,
                                    child: StatusBar(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Joystick Values - Compact Vertical
                                Column(
                                  children: [
                                    _buildCompactValueCard('X', state.joyX, Colors.cyan),
                                    const SizedBox(height: 6),
                                    _buildCompactValueCard('Y', state.joyY, Colors.blue),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Mode & Speed Display - Inline
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    'MODE',
                                    modeText,
                                    modeColor,
                                    Icons.speed,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoCard(
                                    'SPEED',
                                    '${state.speed}',
                                    Colors.cyan,
                                    Icons.dashboard,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Action Buttons - Ergonomic Layout (Cross Pattern)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A0E21),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.cyan[700]!.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.control_camera, color: Colors.cyan[400], size: 14),
                                      const SizedBox(width: 5),
                                      Text(
                                        'GRIPPER & TILT',
                                        style: TextStyle(
                                          color: Colors.cyan[400],
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Cross/Diamond pattern - ergonomic for thumb reach
                                  Column(
                                    children: [
                                      // Top button (Tilt Up)
                                      _buildCompactActionButton('Tilt Up', Icons.arrow_upward, 4),
                                      const SizedBox(height: 6),
                                      // Middle row (Open & Close)
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          _buildCompactActionButton('Open', Icons.open_in_full, 2),
                                          const SizedBox(width: 20),
                                          _buildCompactActionButton('Close', Icons.close_fullscreen, 3),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      // Bottom button (Tilt Down)
                                      _buildCompactActionButton('Tilt Down', Icons.arrow_downward, 5),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Mode Toggle - Compact
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A0E21),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.cyan[700]!.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.tune, color: Colors.cyan[400], size: 14),
                                      const SizedBox(width: 5),
                                      Text(
                                        'CONTROL MODE',
                                        style: TextStyle(
                                          color: Colors.cyan[400],
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ToggleButtons(
                                    isSelected: [state.mode == 0, state.mode == 1, state.mode == 2],
                                    onPressed: (index) => state.setMode(index),
                                    borderRadius: BorderRadius.circular(8),
                                    selectedColor: Colors.white,
                                    color: Colors.grey[400],
                                    fillColor: state.mode == 0
                                        ? Colors.cyan[600]
                                        : (state.mode == 1 ? Colors.orange[600] : Colors.red[600]),
                                    borderColor: Colors.cyan[700]!.withOpacity(0.3),
                                    selectedBorderColor: Colors.cyan[400],
                                    constraints: const BoxConstraints(minWidth: 78, minHeight: 38),
                                    children: [
                                      _buildModeButton('Normal', Icons.directions_walk),
                                      _buildModeButton('Slow', Icons.accessibility),
                                      _buildModeButton('Fast', Icons.directions_run),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Speed Slider - Compact
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A0E21),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.cyan[700]!.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.speed, color: Colors.cyan[400], size: 14),
                                      const SizedBox(width: 5),
                                      Text(
                                        'SPEED CONTROL',
                                        style: TextStyle(
                                          color: Colors.cyan[400],
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  SliderTheme(
                                    data: SliderThemeData(
                                      activeTrackColor: Colors.cyan[400],
                                      inactiveTrackColor: Colors.cyan[900],
                                      thumbColor: Colors.cyan[300],
                                      overlayColor: Colors.cyan[400]!.withOpacity(0.3),
                                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
                                      trackHeight: 5,
                                    ),
                                    child: Slider(
                                      value: state.speed.toDouble(),
                                      min: 0,
                                      max: 255,
                                      divisions: 10,
                                      label: state.speed.toString(),
                                      onChanged: (v) => state.setSpeed(v.toInt()),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Colors.cyan[600]!, Colors.blue[700]!],
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${state.speed}',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactActionButton(String label, IconData icon, int bit) {
    final state = Provider.of<ControllerState>(context, listen: false);
    
    return Container(
      width: 85,
      height: 85,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.cyan[600]!, Colors.blue[700]!],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.cyan[700]!.withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan[900]!.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            state.toggleButton(bit, true, isButton1: true);
          },
          onLongPress: () {
            state.toggleButton(bit, false, isButton1: true);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactValueCard(String label, int value, Color color) {
    return Container(
      width: 65,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1E33),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.6), color],
              ),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              value.toString().padLeft(3, '0'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValueCard(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.6), color],
            ),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            value.toString().padLeft(3, '0'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E21),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton(String text, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 13),
        const SizedBox(width: 3),
        Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ],
    );
  }
}