// import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';
import '../models/customer.dart';
import '../ui/app_colors.dart';
import '../screens/cus_attendence_screen.dart';
import '../screens/cus_payment_screen.dart';
import '../screens/cus_trade_screen.dart';
import '../screens/cus_dashboard_screen.dart';
import '../screens/cus_edit_screen.dart';
import '../provider/candle_provider.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({required this.customer, super.key});
  final CustomerModel customer;
  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final customer = context.watch<CandleProvider>().customer.firstWhere(
      (e) => e.id == widget.customer.id,
    );

    // final provider = context.watch<CandleProvider>();
    return Scaffold(
      backgroundColor: scaffoldColor,
      // appBar: AppBar(
      //   backgroundColor: appbarColor,
      //   surfaceTintColor: appbarColor,
      //   elevation: 0,
      //   title: Text('Profile', style: TextStyle(fontWeight: FontWeight.w600)),
      appBar: AppBar(
        backgroundColor: appbarColor,
        title: const Text("Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomerEditScreen(customer: widget.customer),
                ),
              );
            },
          ),
        ],
        // ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.all(16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundImage: FileImage(File(customer.imagePath)),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      customer.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      customer.phone,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Divider(),

                    detailTile(Icons.location_on, "Address", customer.address),

                    const Divider(),

                    detailTile(
                      Icons.calendar_month,
                      "Join Date",
                      customer.joinDate,
                    ),

                    const Divider(),

                    detailTile(
                      Icons.verified_user,
                      "Status",
                      customer.isActive ? "Active" : "Inactive",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.6,
                children: [
                  featureCard(Icons.event_available, "Attendance", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AttendenceScreen(cusId: customer.id),
                      ),
                    );
                  }),
                  featureCard(Icons.payments, "Payments", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentScreen(cusId: customer.id),
                      ),
                    );
                  }),
                  featureCard(Icons.candlestick_chart, "Trades", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TradeScreen(cusId: customer.id),
                      ),
                    );
                  }),
                  featureCard(Icons.dashboard, "Dashboard", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DashboardScreen(cusId: customer.id),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
      // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  Widget detailTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: primaryColor),
      title: Text(title),
      subtitle: Text(value),
    );
  }

  Widget buttonCard(IconData icon, String title) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white),
          SizedBox(width: 10),
          Text(title, style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget featureCard(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),

            const SizedBox(height: 8),

            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
