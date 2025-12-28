import 'dart:async';
import 'package:flutter/material.dart';
import 'package:light_sensor/light_sensor.dart';

class LightMeter extends StatefulWidget {
  const LightMeter({super.key});

  @override
  State<LightMeter> createState() => _LightMeterState();
}

class _LightMeterState extends State<LightMeter> {
  int _luxValue = 0;
  StreamSubscription? _subscription;
  bool _hasSensor = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() async {
    try {
      final hasSensor = await LightSensor.hasSensor();
      setState(() {
        _hasSensor = hasSensor;
        _isLoading = false;
      });

      if (hasSensor) {
        _subscription = LightSensor.luxStream().listen((lux) {
          setState(() => _luxValue = lux);
        });
      }
    } catch (e) {
      setState(() {
        _hasSensor = false;
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  // Phân loại độ sáng
  String getLightStatus(int lux) {
    if (lux < 10) return "TỐI OM (Phòng kín)";
    if (lux < 50) return "TỐI (Ánh sáng yếu)";
    if (lux < 200) return "MỜ (Đèn trong nhà)";
    if (lux < 500) return "SÁNG VỪA (Trong nhà)";
    if (lux < 1000) return "SÁNG (Gần cửa sổ)";
    if (lux < 10000) return "RẤT SÁNG (Ngoài trời râm)";
    return "CỰC SÁNG (Ngoài trời nắng)";
  }

  IconData getLightIcon(int lux) {
    if (lux < 10) return Icons.brightness_1;
    if (lux < 50) return Icons.brightness_2;
    if (lux < 200) return Icons.brightness_3;
    if (lux < 500) return Icons.brightness_4;
    if (lux < 1000) return Icons.brightness_5;
    if (lux < 10000) return Icons.brightness_6;
    return Icons.brightness_7;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black87,
        body: Center(
          child: CircularProgressIndicator(color: Colors.orangeAccent),
        ),
      );
    }

    if (!_hasSensor) {
      return Scaffold(
        backgroundColor: Colors.black87,
        appBar: AppBar(
          title: const Text("Light Meter"),
          backgroundColor: Colors.grey[900],
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red),
              SizedBox(height: 20),
              Text(
                "❌ Thiết bị không có cảm biến ánh sáng!",
                style: TextStyle(color: Colors.white, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "Một số điện thoại không có cảm biến ánh sáng riêng biệt.\n"
                  "Vui lòng thử trên thiết bị khác.",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Tự động thay đổi theme app theo ánh sáng môi trường
    final bool isDark = _luxValue < 50;

    return Scaffold(
      backgroundColor: isDark ? Colors.black87 : Colors.white,
      appBar: AppBar(
        title: const Text("Light Meter"),
        backgroundColor: isDark ? Colors.grey[900] : Colors.blue,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Icon(
                getLightIcon(_luxValue),
                size: 120,
                color: isDark ? Colors.grey[600] : Colors.orangeAccent,
              ),
              const SizedBox(height: 30),
              Text(
                "$_luxValue",
                style: TextStyle(
                  fontSize: 80,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                "LUX",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w300,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  getLightStatus(_luxValue),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.orangeAccent : Colors.orange[800],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "📊 Thang đo Lux:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildLuxScale("0-10", "Tối om, phòng kín", isDark),
                    _buildLuxScale("10-50", "Tối, ánh sáng yếu", isDark),
                    _buildLuxScale("50-200", "Mờ, đèn trong nhà", isDark),
                    _buildLuxScale("200-500", "Sáng vừa, trong nhà", isDark),
                    _buildLuxScale("500-1000", "Sáng, gần cửa sổ", isDark),
                    _buildLuxScale(
                      "1000-10000",
                      "Rất sáng, ngoài trời râm",
                      isDark,
                    ),
                    _buildLuxScale(
                      "10000+",
                      "Cực sáng, ngoài trời nắng",
                      isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Mẹo: Che cảm biến bằng tay để xem số thay đổi. Cảm biến thường ở mép trên điện thoại.",
                        style: TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLuxScale(String range, String description, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              range,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
