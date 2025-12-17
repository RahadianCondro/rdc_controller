import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../core/constants.dart';
import 'dart:typed_data';

class BleManager extends ChangeNotifier {
  static final BleManager _instance = BleManager._internal();
  factory BleManager() => _instance;
  BleManager._internal();

  BluetoothDevice? connectedDevice;
  BluetoothCharacteristic? writeChar;
  StreamSubscription? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  bool _isConnected = false;
  int reconnectAttempts = 0;
  final int maxReconnectAttempts = 3;

  bool get isConnected => _isConnected;
  set isConnected(bool value) {
    _isConnected = value;
    notifyListeners();
  }

  // Scan for devices
  Future<void> startScan(Function(BluetoothDevice) onDeviceFound) async {
    if (await FlutterBluePlus.isAvailable == false) {
      throw Exception('Bluetooth not available');
    }
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult r in results) {
        if (r.device.platformName.contains('ESP32')) {
          onDeviceFound(r.device);
        }
      }
    });
    await FlutterBluePlus.startScan(withServices: [Guid(BLE_SERVICE_UUID)], timeout: const Duration(seconds: 10));
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
  }

  // Connect to device
  Future<bool> connect(BluetoothDevice device, {bool autoReconnect = false}) async {
    try {
      await device.connect();
      connectedDevice = device;
      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        if (service.uuid.toString() == BLE_SERVICE_UUID) {
          for (var char in service.characteristics) {
            if (char.uuid.toString() == BLE_CHAR_UUID) {
              writeChar = char;
              break;
            }
          }
        }
      }
      isConnected = (writeChar != null);

      // Listen connection state for auto-reconnect
      _connectionSubscription = device.connectionState.listen((BluetoothConnectionState state) {
        if (state == BluetoothConnectionState.disconnected) {
          isConnected = false;
          if (autoReconnect && reconnectAttempts < maxReconnectAttempts) {
            reconnectAttempts++;
            Future.delayed(const Duration(seconds: 5), () => connect(device, autoReconnect: true));
          }
        } else if (state == BluetoothConnectionState.connected) {
          reconnectAttempts = 0;
        }
      });

      return isConnected;
    } catch (e) {
      isConnected = false;
      return false;
    }
  }

  // Disconnect
  Future<void> disconnect() async {
    _connectionSubscription?.cancel();
    await connectedDevice?.disconnect();
    connectedDevice = null;
    writeChar = null;
    isConnected = false;
    reconnectAttempts = 0;
  }

  // Write data realtime
  Future<void> write(Uint8List data) async {
    if (isConnected && writeChar != null) {
      await writeChar!.write(data, withoutResponse: true);
    }
  }
}