import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'login_page.dart';

void main() {
  runApp(const PurisenseApp());
}

class PurisenseApp extends StatelessWidget {
  const PurisenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Georgia'),
      home: const LoginPage(),
    );
  }
}

class AirScoreScreen extends StatefulWidget {
  const AirScoreScreen({super.key});

  @override
  State<AirScoreScreen> createState() => _AirScoreScreenState();
}

class _AirScoreScreenState extends State<AirScoreScreen> {
  // --- APP STATE ---
  bool isAutoMode = true; // Tracks if Auto or Manual is selected
  bool isPowerOn = true;  // Tracks the power state
  int fanSpeed = 1;       // Tracks fan speed level
  
  final dbHelper = DatabaseHelper();

  // --- BUTTON ACTIONS ---
  void _togglePower() async {
    setState(() => isPowerOn = !isPowerOn);
    
    if (isPowerOn) {
      // Log data when turning on as an example
      await dbHelper.insertLog({
        'pm25': 201.0,
        'pm10': 207.0,
        'timestamp': DateTime.now().toIso8601String(),
      });
      _showSnackBar("Power ON - Data Logged");
    } else {
      _showSnackBar("Power OFF");
    }
  }

  void _setMode(bool auto) {
    setState(() => isAutoMode = auto);
  }

  void _adjustFanSpeed() {
    setState(() {
      fanSpeed = (fanSpeed % 3) + 1; // Cycles 1 -> 2 -> 3 -> 1
    });
    _showSnackBar("Fan Speed set to $fanSpeed");
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(milliseconds: 500)),
    );
  }
  
  void _viewLogs() async {
    final logs = await dbHelper.queryAllLogs();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: logs.length,
          itemBuilder: (context, index) {
            final log = logs[index];
            return ListTile(
              title: Text("PM 2.5: ${log['pm25']}, PM 10: ${log['pm10']}"),
              subtitle: Text(log['timestamp']),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD1E4F3), Color(0xFFE8F1F8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _iconButton(Icons.history, "Logs", onTap: _viewLogs),
                    const SizedBox(width: 10),
                    _iconButton(Icons.notifications_none_rounded, "Notifications"),
                    const SizedBox(width: 10),
                    _iconButton(Icons.settings_outlined, "Settings"),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Air Score", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF001D3D))),
                    Text("Room 1", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF001D3D))),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.4),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(50)),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _pmCard("PM 2.5", "201 µg"),
                          _pmCard("PM 10", "207 µg"),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Text(
                        isPowerOn ? "Air’s looking a little dusty\n– time to clean it up!" : "System is currently Standby",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                      const Spacer(),

                      // Power Button
                      GestureDetector(
                        onTap: _togglePower,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isPowerOn ? Colors.transparent : Colors.grey.withValues(alpha: 0.2),
                                border: Border.all(
                                    color: isPowerOn ? const Color(0xFF004B87) : Colors.grey,
                                    width: 2
                                ),
                              ),
                              child: Icon(
                                  Icons.power_settings_new,
                                  size: 40,
                                  color: isPowerOn ? const Color(0xFF004B87) : Colors.grey
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text("Power", style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isPowerOn ? const Color(0xFF004B87) : Colors.grey)
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Grid of Control Buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _controlButton("Auto",
                                    isActive: isAutoMode,
                                    onTap: () => _setMode(true)
                                ),
                                const SizedBox(width: 15),
                                _controlButton("Manual",
                                    isActive: !isAutoMode,
                                    onTap: () => _setMode(false)
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                _controlButton("Fan Speed", onTap: _adjustFanSpeed),
                                const SizedBox(width: 15),
                                _controlButton("Fan Timer", onTap: () => _showSnackBar("Timer set for 1 hour")),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper for Top Interactive Icons
  Widget _iconButton(IconData icon, String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () => _showSnackBar("Opening $label..."),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color: Color(0xFF5A7C9F), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _pmCard(String label, String value) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // Helper for Toggleable/Interactive Buttons
  Widget _controlButton(String text, {bool isActive = false, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF004B87).withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
                color: isActive ? const Color(0xFF004B87) : const Color(0xFF004B87).withValues(alpha: 0.5),
                width: isActive ? 2 : 1.5
            ),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: const Color(0xFF004B87),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
