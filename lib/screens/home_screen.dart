import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../ble/ble_manager.dart';
import 'controller_screen.dart';
import '../core/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  List<BluetoothDevice> devices = [];
  bool isScanning = false;
  bool isConnecting = false;
  String errorMessage = '';
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _animController.forward();
    _checkBluetooth();
  }

  @override
  void dispose() {
    _animController.dispose();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  Future<void> _checkBluetooth() async {
    if (await FlutterBluePlus.isAvailable == false) {
      setState(() => errorMessage = 'Bluetooth not available on this device');
    } else {
      _startScan();
    }
  }

  Future<void> _startScan() async {
    setState(() {
      isScanning = true;
      devices.clear();
      errorMessage = '';
    });
    
    try {
      // Stop scan dulu kalau masih jalan
      await FlutterBluePlus.stopScan();
      
      await FlutterBluePlus.startScan(
        withServices: [Guid(BLE_SERVICE_UUID)],
        timeout: const Duration(seconds: 10),
      );

      FlutterBluePlus.scanResults.listen((results) {
        if (!mounted) return;
        
        List<BluetoothDevice> foundDevices = [];
        for (ScanResult r in results) {
          if (r.device.platformName.isNotEmpty && 
              r.device.platformName.contains('ESP32') &&
              !foundDevices.any((d) => d.remoteId == r.device.remoteId)) {
            foundDevices.add(r.device);
          }
        }
        
        if (mounted) {
          setState(() => devices = foundDevices);
        }
      });

      await Future.delayed(const Duration(seconds: 10));
    } catch (e) {
      if (mounted) {
        setState(() => errorMessage = 'Scan failed: $e');
      }
    } finally {
      await FlutterBluePlus.stopScan();
      if (mounted) {
        setState(() => isScanning = false);
      }
    }
  }

  Future<void> _connect(BluetoothDevice device) async {
    if (isConnecting) return;
    
    setState(() => isConnecting = true);
    
    // Stop scan saat connecting
    await FlutterBluePlus.stopScan();
    
    try {
      bool success = await BleManager().connect(device);
      
      if (!mounted) return;
      
      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ControllerScreen()),
        );
      } else {
        setState(() => isConnecting = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Connection failed. Check UUID or ESP32'),
              backgroundColor: Colors.red[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isConnecting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dapatkan ukuran layar untuk responsif
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape = screenWidth > screenHeight;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isLandscape ? 40.0 : 24.0,
                      vertical: 20.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header Section
                        _buildHeader(isLandscape),
                        SizedBox(height: isLandscape ? 24 : 30),

                        // Status Messages
                        if (isScanning) _buildScanningIndicator(),
                        if (isConnecting) _buildConnectingIndicator(),
                        if (errorMessage.isNotEmpty) _buildErrorMessage(),
                        if (isScanning || isConnecting || errorMessage.isNotEmpty)
                          const SizedBox(height: 16),

                        // Devices List
                        _buildDevicesList(constraints, isLandscape),

                        // Scan Button
                        const SizedBox(height: 16),
                        _buildScanButton(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isLandscape) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.cyan[400]!, Colors.blue[600]!],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'KELOMPOK 1',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Robot Controller',
          style: TextStyle(
            color: Colors.white,
            fontSize: isLandscape ? 32 : 38,
            fontWeight: FontWeight.bold,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Connect to your ESP32 robot',
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: isLandscape ? 14 : 16,
          ),
        ),
      ],
    );
  }

  Widget _buildScanningIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[900]?.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue[700]!, width: 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan[400]!),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Scanning for devices...',
              style: TextStyle(color: Colors.cyan[300], fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[900]?.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green[700]!, width: 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green[400]!),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Connecting to device...',
              style: TextStyle(color: Colors.green[300], fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[900]?.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red[700]!, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: Colors.red[400]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(color: Colors.red[300]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDevicesList(BoxConstraints constraints, bool isLandscape) {
    // Hitung tinggi yang tersisa untuk list
    final listHeight = constraints.maxHeight * (isLandscape ? 0.4 : 0.45);
    
    return Container(
      height: listHeight,
      child: devices.isEmpty && !isScanning
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bluetooth_disabled, 
                    size: isLandscape ? 60 : 80, 
                    color: Colors.grey[700],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No devices found',
                    style: TextStyle(
                      color: Colors.grey[400], 
                      fontSize: isLandscape ? 16 : 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap scan button below',
                    style: TextStyle(
                      color: Colors.grey[600], 
                      fontSize: isLandscape ? 12 : 14,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _startScan,
              color: Colors.cyan[400],
              backgroundColor: const Color(0xFF1D1E33),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  final device = devices[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF1D1E33),
                          const Color(0xFF1D1E33).withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.cyan[700]!.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: ListTile(
                      enabled: !isConnecting,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isLandscape ? 16 : 20, 
                        vertical: isLandscape ? 8 : 12,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.cyan[400]!, Colors.blue[600]!],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.precision_manufacturing, 
                          color: Colors.white, 
                          size: isLandscape ? 24 : 28,
                        ),
                      ),
                      title: Text(
                        device.platformName.isNotEmpty 
                            ? device.platformName 
                            : 'Unknown Device',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isLandscape ? 16 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          device.remoteId.toString(),
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: isLandscape ? 10 : 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isConnecting 
                              ? Colors.grey[700]?.withOpacity(0.2)
                              : Colors.cyan[400]?.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.arrow_forward, 
                          color: isConnecting ? Colors.grey : Colors.cyan[400],
                        ),
                      ),
                      onTap: isConnecting ? null : () => _connect(device),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildScanButton() {
    final isDisabled = isScanning || isConnecting;
    
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: isDisabled
            ? LinearGradient(colors: [Colors.grey[700]!, Colors.grey[800]!])
            : LinearGradient(colors: [Colors.cyan[400]!, Colors.blue[600]!]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDisabled
            ? []
            : [
                BoxShadow(
                  color: Colors.cyan[400]!.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: ElevatedButton(
        onPressed: isDisabled ? null : _startScan,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isScanning 
                  ? Icons.hourglass_empty 
                  : (isConnecting ? Icons.link : Icons.bluetooth_searching),
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              isScanning 
                  ? 'Scanning...' 
                  : (isConnecting ? 'Connecting...' : 'Scan for Devices'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}