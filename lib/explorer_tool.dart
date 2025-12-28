import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';

class ExplorerTool extends StatefulWidget {
  const ExplorerTool({super.key});

  @override
  State<ExplorerTool> createState() => _ExplorerToolState();
}

class _ExplorerToolState extends State<ExplorerTool> {
  String _locationMessage = "Đang lấy vị trí...";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  // Hàm xin quyền và lấy vị trí
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Kiểm tra GPS Hardware có bật không
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationMessage = "❌ Hãy bật GPS (Location Service)!";
        _isLoading = false;
      });
      return;
    }

    // 2. Kiểm tra quyền của Ứng dụng
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationMessage = "❌ Quyền vị trí bị từ chối.";
          _isLoading = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationMessage =
            "❌ Quyền vị trí bị từ chối vĩnh viễn.\nVào Settings để cấp quyền.";
        _isLoading = false;
      });
      return;
    }

    // 3. Lấy tọa độ hiện tại (High Accuracy dùng GPS)
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        _locationMessage =
            "📍 Vị trí hiện tại:\n\n"
            "Vĩ độ (Lat): ${position.latitude.toStringAsFixed(6)}\n"
            "Kinh độ (Long): ${position.longitude.toStringAsFixed(6)}\n"
            "Độ cao (Alt): ${position.altitude.toStringAsFixed(1)} m\n"
            "Độ chính xác: ${position.accuracy.toStringAsFixed(1)} m";
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _locationMessage = "❌ Lỗi: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Explorer Tool"),
        backgroundColor: Colors.grey[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _locationMessage = "Đang lấy vị trí...";
                _isLoading = true;
              });
              _determinePosition();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Phần 1: Hiển thị GPS
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: Colors.blueGrey[900],
            child: _isLoading
                ? const Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(color: Colors.greenAccent),
                        SizedBox(height: 10),
                        Text(
                          "Đang tìm vị trí...",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  )
                : Text(
                    _locationMessage,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 16,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),

          // Phần 2: La bàn (Magnetometer)
          Expanded(
            child: StreamBuilder<MagnetometerEvent>(
              stream: magnetometerEventStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.redAccent),
                        SizedBox(height: 20),
                        Text(
                          "Đang khởi động la bàn...",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  );
                }

                final event = snapshot.data!;
                // Tính góc hướng bắc (Azimuth) dùng hàm atan2
                double heading = atan2(event.y, event.x); // Kết quả là Radian

                // Chuyển sang độ
                double headingDegrees = heading * 180 / pi;
                if (headingDegrees < 0) headingDegrees += 360;

                // Xác định hướng chính
                String direction = _getDirection(headingDegrees);

                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "🧭 LA BÀN",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        "${headingDegrees.toStringAsFixed(0)}°",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 60,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        direction,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 50),
                      // Transform.rotate nhận vào Radian
                      Transform.rotate(
                        angle:
                            -heading, // Xoay ngược chiều kim đồng hồ để bù lại góc xoay của điện thoại
                        child: const Icon(
                          Icons.navigation,
                          size: 150,
                          color: Colors.redAccent,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "X: ${event.x.toStringAsFixed(2)} μT\n"
                          "Y: ${event.y.toStringAsFixed(2)} μT\n"
                          "Z: ${event.z.toStringAsFixed(2)} μT",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getDirection(double degrees) {
    if (degrees >= 337.5 || degrees < 22.5) return "BẮC (N)";
    if (degrees >= 22.5 && degrees < 67.5) return "ĐÔNG BẮC (NE)";
    if (degrees >= 67.5 && degrees < 112.5) return "ĐÔNG (E)";
    if (degrees >= 112.5 && degrees < 157.5) return "ĐÔNG NAM (SE)";
    if (degrees >= 157.5 && degrees < 202.5) return "NAM (S)";
    if (degrees >= 202.5 && degrees < 247.5) return "TÂY NAM (SW)";
    if (degrees >= 247.5 && degrees < 292.5) return "TÂY (W)";
    if (degrees >= 292.5 && degrees < 337.5) return "TÂY BẮC (NW)";
    return "KHÔNG XÁC ĐỊNH";
  }
}
