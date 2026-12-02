import 'package:flutter/material.dart';
import '../screens/cus_list_screen.dart';

class DisclaimerScreen extends StatefulWidget {
  const DisclaimerScreen({super.key});

  @override
  State<DisclaimerScreen> createState() => _DisclaimerScreenState();
}

class _DisclaimerScreenState extends State<DisclaimerScreen> {
  String imageGet = "assets/images (2).jpeg";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF071A2E), Color(0xFF0B3954), Color(0xFF0AA3C2)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                /// LOGO
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(.1),
                  ),
                  child: const Icon(
                    Icons.candlestick_chart,
                    color: Colors.white,
                    size: 70,
                  ),
                ),

                const SizedBox(height: 20),

                /// TITLE
                const Text(
                  "CANDLE LOUNGE",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  "Powered by KulStock",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Customer & Trading Management Platform",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),

                const SizedBox(height: 30),

                /// ABOUT
                glassCard(
                  title: "About",
                  child: const Text(
                    "Candle Lounge is a modern customer and trading management platform designed to manage customers, attendance, payments, trade performance and analytics through a single dashboard.",
                    style: TextStyle(color: Colors.white70, height: 1.7),
                  ),
                ),

                const SizedBox(height: 20),

                /// DISCLAIMER
                glassCard(
                  title: "Disclaimer",
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      disclaimerText(
                        "Educational and management purposes only",
                      ),
                      SizedBox(height: 10),
                      disclaimerText("Not financial or investment advice"),
                      SizedBox(height: 10),
                      disclaimerText("Trading involves financial risk"),
                      SizedBox(height: 10),
                      disclaimerText(
                        "Users are responsible for their own decisions",
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                /// FOUNDERS
                const Text(
                  "Our Founders",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 25,
                  runSpacing: 25,
                  children: [
                    FounderCard(image: imageGet, name: "Founder 1"),
                    FounderCard(image: imageGet, name: "Founder 2"),
                    FounderCard(image: imageGet, name: "Founder 3"),
                  ],
                ),

                const SizedBox(height: 40),

                const Divider(color: Colors.white24),

                const SizedBox(height: 10),

                const Text(
                  "Version 1.0.0",
                  style: TextStyle(color: Colors.white60),
                ),

                const SizedBox(height: 5),

                const Text(
                  "© 2026 Candle Lounge Powered By Kulstock",
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CustomerListScreen()),
                    );
                  },
                  child: Text('GO'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget glassCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class disclaimerText extends StatelessWidget {
  final String text;

  const disclaimerText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.white70, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }
}

class FounderCard extends StatelessWidget {
  final String image;
  final String name;

  const FounderCard({super.key, required this.image, required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 95,
          height: 95,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
            boxShadow: const [BoxShadow(color: Colors.white24, blurRadius: 15)],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
