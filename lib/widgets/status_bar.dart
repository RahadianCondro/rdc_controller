import 'package:flutter/material.dart';
import '../ble/ble_manager.dart';
import 'package:provider/provider.dart';

class StatusBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bleManager = Provider.of<BleManager>(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bleManager.isConnected
              ? [Colors.green[700]!, Colors.green[900]!]
              : [Colors.red[700]!, Colors.red[900]!],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: bleManager.isConnected
              ? Colors.green[400]!.withOpacity(0.5)
              : Colors.red[400]!.withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (bleManager.isConnected ? Colors.green[900]! : Colors.red[900]!)
                .withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: bleManager.isConnected ? Colors.greenAccent : Colors.redAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (bleManager.isConnected ? Colors.greenAccent : Colors.redAccent)
                          .withOpacity(0.6),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bleManager.isConnected ? 'CONNECTED' : 'DISCONNECTED',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bleManager.isConnected ? 'ESP32 Robot' : 'No Connection',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (bleManager.isConnected)
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.power_settings_new, color: Colors.white),
                iconSize: 22,
                onPressed: () async {
                  await bleManager.disconnect();
                  Navigator.pop(context);
                },
                tooltip: 'Disconnect',
              ),
            ),
        ],
      ),
    );
  }
}