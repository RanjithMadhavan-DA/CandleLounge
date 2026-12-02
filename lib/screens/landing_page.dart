import 'package:flutter/material.dart';
// import '../screens/cus_list_screen.dart';
import '../screens/disclaimer_page.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF081B33), Color(0xFF0AA3C2)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),

              Icon(Icons.candlestick_chart, size: 120, color: Colors.white),

              const SizedBox(height: 30),

              const Text(
                "Candle Lounge",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),

              Text(
                "Powered by KulStock",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                  letterSpacing: 1.2,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                "Smart Trading Management",
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Track trades, payments, attendance and customer performance from one powerful dashboard.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, height: 1.6),
                ),
              ),

              const Spacer(),

              Padding(
                padding: EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(builder: (_) => CustomerListScreen()),
                      // );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DisclaimerScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Color(0xFF081B33),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      "GET STARTED",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
