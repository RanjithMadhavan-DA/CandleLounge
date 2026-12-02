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
import '../provider/candle_provider.dart';
import '../provider/attendence_provider.dart';
import '../provider/payment_provider.dart';
import '../provider/trade_provider.dart';
import 'package:custom_date_range_picker/custom_date_range_picker.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({required this.cusId, super.key});
  final cusId;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  void initState() {
    super.initState();
    // Customer loading........
    Future.microtask(() {
      context.read<CandleProvider>().loadCustomerById(widget.cusId);
    });
    //Trade loading...............
    Future.microtask(() {
      context.read<TradeProvider>().loadTradeById(widget.cusId);
    });
    //Payment loading.....
    Future.microtask(() {
      context.read<PaymentProvider>().loadPaymentById(widget.cusId);
    });
    //Attendence loading......
    //Attendence loading...............
    Future.microtask(() {
      context.read<AttendenceProvider>().loadAttendenceByCustomerId(
        widget.cusId,
      );
    });
  }

  DateTimeRange? selectedRange;

  @override
  Widget build(BuildContext context) {
    // final provider = context.watch<CandleProvider>();
    return Scaffold(
      backgroundColor: scaffoldColor,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0AA3C2), Color(0xFF087E98)],
            ),
          ),
        ),
        title: const Text(
          "Candle Lounge",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        // actions: [
        //   IconButton(
        //     tooltip: 'Filter by date',
        //     icon: const Icon(Icons.date_range_outlined, color: Colors.white),
        //     onPressed: () {
        //       showCustomDateRangePicker(
        //         context,
        //         dismissible: true,
        //         minimumDate: DateTime.utc(2010, 1, 1),
        //         maximumDate: DateTime.utc(2050, 1, 1),

        //         startDate: selectedRange?.start,
        //         endDate: selectedRange?.end,

        //         backgroundColor: Colors.white,
        //         primaryColor: primaryColor,

        //         onApplyClick: (start, end) {
        //           setState(() {
        //             selectedRange = DateTimeRange(start: start, end: end);
        //           });
        //         },

        //         onCancelClick: () {
        //           setState(() {
        //             selectedRange = null;
        //           });
        //         },
        //       );
        //     },
        //   ),
        // ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Consumer<CandleProvider>(
                builder: (context, provider, child) {
                  final customer = provider.customer
                      .where((c) => c.id == widget.cusId)
                      .firstOrNull;
                  if (customer == null) {
                    return const CircularProgressIndicator();
                  }

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, primaryColor.withOpacity(.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(.30),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person,
                            size: 45,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 15),

                        Text(
                          customer.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "Active Member",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              sectionTitle("Trade Overview"),

              // Text('TRADE'),
              Consumer<TradeProvider>(
                builder: (context, tradeProvider, child) {
                  // This subtree rebuilds when counterProvider changes
                  // return Container(
                  //   child: Column(
                  //     children: [
                  //       Text("Total Trade count:${tradeProvider.trade.length}"),
                  //       Text("Total profit count:${tradeProvider.profitCount}"),
                  //       Text("Total lodd count:${tradeProvider.lossCount}"),
                  //       // Text("Total win ratio:${tradeProvider.?}"),
                  //       Text(
                  //         tradeProvider.trade.isEmpty
                  //             ? "WinRatio: 0%"
                  //             : "WinRatio: ${((tradeProvider.profitCount / tradeProvider.trade.length) * 100).toStringAsFixed(1)}%",
                  //       ),
                  //       Text("Total Profit:${tradeProvider.totalProfit}"),
                  //       Text("Total Loss:${tradeProvider.totalLoss}"),
                  //       Text(
                  //         "Total Net:${((tradeProvider.totalProfit) - (tradeProvider.totalLoss)).toStringAsFixed(2)}",
                  //       ),
                  //     ],
                  //   ),
                  // );
                  return GridView.count(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.0,
                    children: [
                      dashboardCard(
                        "Trades",
                        tradeProvider.trade.length.toString(),
                        Icons.candlestick_chart,
                        Colors.blue,
                      ),
                      dashboardCard(
                        "Profit",
                        tradeProvider.profitCount.toString(),
                        Icons.trending_up,
                        Colors.green,
                      ),
                      dashboardCard(
                        "Loss",
                        tradeProvider.lossCount.toString(),
                        Icons.trending_down,
                        Colors.red,
                      ),
                      dashboardCard(
                        "Win Ratio",
                        "${((tradeProvider.profitCount / tradeProvider.trade.length) * 100).toStringAsFixed(1)}%",
                        Icons.emoji_events,
                        Colors.orange,
                      ),
                    ],
                  );
                },
              ),
              Consumer<TradeProvider>(
                builder: (context, tradeProvider, child) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff11998E), Color(0xff38EF7D)],
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet,
                          color: Colors.white,
                          size: 40,
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          "Net Performance",
                          style: TextStyle(color: Colors.white70),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "₹ ${((tradeProvider.totalProfit) - (tradeProvider.totalLoss)).toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              //  Text(
              //             "Total Net:${((tradeProvider.totalProfit) - (tradeProvider.totalLoss)).toStringAsFixed(2)}",
              //           ),
              SizedBox(height: 5),
              Divider(),
              sectionTitle('Attendance Overview'),

              Consumer<AttendenceProvider>(
                builder: (context, attendenceProvider, child) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        /// Total Attendance
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.fact_check_rounded,
                                color: Colors.blue,
                                size: 28,
                              ),
                            ),

                            const SizedBox(width: 15),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Total Attendance",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    attendenceProvider.attendence.length
                                        .toString(),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Divider(color: Colors.grey.shade200),

                        const SizedBox(height: 15),

                        /// Present & Absent Cards
                        Row(
                          children: [
                            Expanded(
                              child: _attendanceMiniCard(
                                title: "Present",
                                value: attendenceProvider.presentCount
                                    .toString(),
                                icon: Icons.check_circle_rounded,
                                color: Colors.green,
                              ),
                            ),

                            const SizedBox(width: 15),

                            Expanded(
                              child: _attendanceMiniCard(
                                title: "Absent",
                                value: attendenceProvider.absentCount
                                    .toString(),
                                icon: Icons.cancel_rounded,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              // sectionTitle('Attendence Overview'),
              // Consumer<AttendenceProvider>(
              //   builder: (context, attendenceProvider, child) {
              //     // This subtree rebuilds when counterProvider changes
              //     return Container(
              //       child: Column(
              //         children: [
              //           Text(
              //             'Total attendence :${attendenceProvider.attendence.length}',
              //           ),
              //           dashboardCard(
              //             "Present",
              //             attendenceProvider.presentCount.toString(),
              //             Icons.check_circle,
              //             Colors.green,
              //           ),

              //           dashboardCard(
              //             "Absent",
              //             attendenceProvider.absentCount.toString(),
              //             Icons.cancel,
              //             Colors.red,
              //           ),
              //         ],
              //       ),
              //     );
              //   },
              // ),
              SizedBox(height: 5),
              Divider(),
              sectionTitle('Payment Overview'),

              Consumer<PaymentProvider>(
                builder: (context, paymentProvider, child) {
                  final tradeProvider = context.read<TradeProvider>();

                  final tradeNetPL =
                      tradeProvider.totalProfit - tradeProvider.totalLoss;
                  final overallAmount =
                      paymentProvider.totalPayment +
                      paymentProvider.totalPending;
                  final overallNetPerformance = tradeNetPL - overallAmount;
                  // final collectionPercentage = overallAmount == 0
                  //     ? 0
                  //     : (paymentProvider.totalPayment / overallAmount) * 100;

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        /// Total Payment Count
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.receipt_long,
                                color: Colors.blue,
                              ),
                            ),

                            const SizedBox(width: 15),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Total Payments",
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                Text(
                                  paymentProvider.payment.length.toString(),
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        Divider(),

                        const SizedBox(height: 15),

                        /// Counts
                        Row(
                          children: [
                            Expanded(
                              child: paymentMiniCard(
                                "Paid Count",
                                paymentProvider.paidCount.toString(),
                                Icons.check_circle,
                                Colors.green,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: paymentMiniCard(
                                "Pending Count",
                                paymentProvider.pendingCount.toString(),
                                Icons.pending_actions,
                                Colors.orange,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        /// Amounts
                        Row(
                          children: [
                            Expanded(
                              child: paymentMiniCard(
                                "Total Paid",
                                "₹${paymentProvider.totalPayment.toStringAsFixed(0)}",
                                Icons.payments,
                                Colors.green,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: paymentMiniCard(
                                "Total Due",
                                "₹${paymentProvider.totalPending.toStringAsFixed(0)}",
                                Icons.account_balance_wallet,
                                Colors.red,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        /// Overall Fee
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xff667eea), Color(0xff764ba2)],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                "Overall Fee",
                                style: TextStyle(color: Colors.white70),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                "₹${overallAmount.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15),

                        /// Collection Performance
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(.08),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            children: [
                              const Text("Overall Net Performance"),

                              const SizedBox(height: 8),

                              Text(
                                "₹${overallNetPerformance.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  Widget paymentMiniCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(title),
        ],
      ),
    );
  }

  Widget _attendanceMiniCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget dashboardCard(String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),

          const SizedBox(height: 12),

          FittedBox(
            child: Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
