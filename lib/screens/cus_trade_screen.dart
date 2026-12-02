import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import 'dart:io';
import 'package:provider/provider.dart';
import '../provider/candle_provider.dart';
// import '../screens/cus_add_screen.dart';/
// import '../screens/cus_detail_screen.dart';
import '../ui/app_colors.dart';
import '../provider/trade_provider.dart';
import '../models/trade.dart';
import 'package:uuid/uuid.dart';
import 'package:custom_date_range_picker/custom_date_range_picker.dart';

class TradeScreen extends StatefulWidget {
  const TradeScreen({required this.cusId, super.key});

  final String cusId;

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> {
  String selectedFilter = "All";
  DateTimeRange? selectedRange;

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
  }

  bool showSummary = false;
  @override
  Widget build(BuildContext context) {
    final tradeProvider = context.watch<TradeProvider>();

    // final paymentProvider = context.watch<PaymentProvider>();

    List<TradeModel> filteredList = tradeProvider.trade
        .where((e) => e.customerId == widget.cusId)
        .toList();

    if (selectedFilter != "All") {
      filteredList = filteredList
          .where((e) => e.profitLoss == selectedFilter)
          .toList();
    }
    if (selectedRange != null) {
      filteredList = filteredList.where((trade) {
        final tradeDate = DateFormat('dd-MM-yyyy').parse(trade.date!);

        return tradeDate.isAfter(
              selectedRange!.start.subtract(const Duration(days: 1)),
            ) &&
            tradeDate.isBefore(selectedRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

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
        actions: [
          IconButton(
            tooltip: 'Filter by date',
            icon: const Icon(Icons.date_range_outlined, color: Colors.white),
            onPressed: () {
              showCustomDateRangePicker(
                context,
                dismissible: true,
                minimumDate: DateTime.utc(2010, 1, 1),
                maximumDate: DateTime.utc(2050, 1, 1),

                startDate: selectedRange?.start,
                endDate: selectedRange?.end,

                backgroundColor: Colors.white,
                primaryColor: primaryColor,

                onApplyClick: (start, end) {
                  setState(() {
                    selectedRange = DateTimeRange(start: start, end: end);
                  });
                },

                onCancelClick: () {
                  setState(() {
                    selectedRange = null;
                  });
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Column(
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    showSummary = !showSummary;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: primaryColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Trade Summary",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        showSummary
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),

              AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                crossFadeState: showSummary
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox(),
                secondChild: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0AA3C2), Color(0xFF087E98)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // const Text(
                      //   "Trade Summary",
                      //   style: TextStyle(color: Colors.white70, fontSize: 15),
                      // ),

                      // const SizedBox(height: 8),
                      Consumer<CandleProvider>(
                        builder: (context, provider, child) {
                          final customer = provider.customer
                              .where((c) => c.id == widget.cusId)
                              .firstOrNull;

                          if (customer == null) {
                            return const CircularProgressIndicator(
                              color: Colors.white,
                            );
                          }

                          return Text(
                            customer.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 25),

                      Row(
                        children: [
                          Expanded(
                            child: _tradeCard(
                              "Trades",
                              tradeProvider.trade.length.toString(),
                              Icons.candlestick_chart,
                              Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _tradeCard(
                              "Profit",
                              tradeProvider.profitCount.toString(),
                              Icons.trending_up,
                              Colors.green,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _tradeCard(
                              "Loss",
                              tradeProvider.lossCount.toString(),
                              Icons.trending_down,
                              Colors.red,
                            ),
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: _tradeCard(
                              "Win Ratio",
                              tradeProvider.trade.isEmpty
                                  ? "0%"
                                  : "${((tradeProvider.profitCount / tradeProvider.trade.length) * 100).toStringAsFixed(1)}%",
                              Icons.emoji_events,
                              Colors.amber,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // if (selectedRange != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    selectedRange == null
                        ? "No Date Selected"
                        : "${DateFormat('dd MMM yyyy').format(selectedRange!.start)} - "
                              "${DateFormat('dd MMM yyyy').format(selectedRange!.end)}",
                  ),

                  const SizedBox(width: 8),

                  InkWell(
                    onTap: () {
                      setState(() {
                        selectedRange = null;
                      });
                    },
                    child: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
          ),
          //     ///....FILTER CHIPS FOR FILTER PAYMENT BY ALL,PAID,PENDING......
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                filterChip("All"),
                const SizedBox(width: 8),

                filterChip("Profit"),
                const SizedBox(width: 8),

                filterChip("Loss"),
              ],
            ),
          ),

          //     /////.........FILTER CHIP END HERE......
          Expanded(
            child: ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final trade = filteredList[index];
                return Card(
                  elevation: 3,
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trade.date.toString(),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Text(
                              "${trade.tradeTaken} ${trade.tradeType}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            IconButton(
                              tooltip: 'edit entries',
                              onPressed: () {
                                addTradeSheet(
                                  context,
                                  widget.cusId,
                                  trade: trade,
                                );
                              },
                              icon: Icon(Icons.edit, color: primaryColor),
                            ),
                          ],
                        ),

                        const Divider(),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Entry : ₹${trade.entry}"),
                            Text("Exit : ₹${trade.exit}"),
                          ],
                        ),

                        const SizedBox(height: 5),

                        Text("Qty : ${trade.qty}"),

                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Invested : ₹${trade.amountInvested}"),
                            Text(
                              "Output : ₹${trade.output}",
                              style: TextStyle(
                                color: trade.output! >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: trade.profitLoss == "Profit"
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            trade.profitLoss == "Profit"
                                ? "🟢 Profit"
                                : "🔴 Loss",
                            style: TextStyle(
                              color: trade.profitLoss == "Profit"
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      ///....PAYMENT ADDING BUTTON START..........
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Add Trade",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          // final AttendenceModel attendence=AttendenceModel
          addTradeSheet(context, widget.cusId.toString());
        },
      ),

      ///..PAYMENT ADDING BUTTON END HERE...
    );
  }

  Widget _tradeCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  ///..USED FOR PAYMENT TYPE.....
  Widget filterChip(String title) {
    return ChoiceChip(
      label: Text(title),
      selected: selectedFilter == title,
      selectedColor: primaryColor,
      labelStyle: TextStyle(
        color: selectedFilter == title ? Colors.white : Colors.black,
      ),
      onSelected: (_) {
        setState(() {
          selectedFilter = title;
        });
      },
    );
  }
}

///....ADD BOOTOM SHEET AND INSERT LOGIC HERE....
void addTradeSheet(BuildContext context, String cusId, {TradeModel? trade}) {
  final dateController = TextEditingController();
  final strikeController = TextEditingController();
  final entryController = TextEditingController();
  final slController = TextEditingController();
  final exitController = TextEditingController();
  final qtyController = TextEditingController();
  final amountInvestedController = TextEditingController();
  final outputController = TextEditingController();
  final typeController = TextEditingController();
  String selectedValue = '';
  // PaymentMethod? selectedValue;
  // final paymentType = PaymentMethod.values;
  void calculatedField() {
    final entry = double.tryParse(entryController.text) ?? 0;
    final exit = double.tryParse(exitController.text) ?? 0;
    final qty = int.tryParse(qtyController.text) ?? 0;

    double amountInvested = entry * qty;
    double outputGet = exit * qty;
    double outputValue = outputGet - amountInvested;

    amountInvestedController.text = amountInvested.toStringAsFixed(2);
    outputController.text = outputValue.toStringAsFixed(2);
    String profitLoss = outputValue >= 0 ? "Profit" : "Loss";
    typeController.text = profitLoss.toString();
  }

  // final List<String> paymentType = ['Cash', 'Upi', 'NetBanking', 'Other'];
  // String? selectedOption = '';
  bool isSaving = false;
  var _formKey = GlobalKey<FormState>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.90,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            // padding: const EdgeInsets.all(16),
            padding: EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 25,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, primaryColor.withOpacity(.8)],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Icon(
                          Icons.candlestick_chart,
                          size: 50,
                          color: Colors.white,
                        ),

                        const SizedBox(height: 10),

                        Text(
                          trade == null ? "Add Trade" : "Update Trade",
                          // "Add Trade",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          "Record customer trade details",
                          style: TextStyle(color: Colors.white.withOpacity(.8)),
                        ),
                      ],
                    ),
                  ),
                  // Container(
                  //   width: 50,
                  //   height: 5,
                  //   decoration: BoxDecoration(
                  //     color: Colors.grey.shade300,
                  //     borderRadius: BorderRadius.circular(20),
                  //   ),
                  // ),
                  // const SizedBox(height: 15),

                  // const Text(
                  //   "Add Trade",
                  //   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  // ),

                  // const SizedBox(height: 4),

                  // Text(
                  //   "Record customer trade details",
                  //   style: TextStyle(color: Colors.grey.shade600),
                  // ),
                  SizedBox(height: 15),

                  Form(
                    key: _formKey,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 10),
                        ],
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextFormField(
                              controller: dateController,
                              readOnly: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please select a date";
                                }
                                return null;
                              },

                              decoration: InputDecoration(
                                labelText: "Select Date",

                                prefixIcon: Icon(
                                  Icons.calendar_today,
                                  color: primaryColor,
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),

                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: primaryColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                              onTap: () async {
                                DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );

                                if (pickedDate != null) {
                                  /// 🔥 FORMAT DATE HERE
                                  String formattedDate = DateFormat(
                                    'dd-MM-yyyy',
                                  ).format(pickedDate);

                                  dateController.text = formattedDate;
                                }
                              },
                            ),
                          ),

                          SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: strikeController,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return "Enter Strike Price";
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    labelText: "Strike Price",

                                    prefixIcon: Icon(
                                      Icons.track_changes,
                                      color: primaryColor,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),

                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  value: selectedValue.isEmpty
                                      ? null
                                      : selectedValue,

                                  decoration: InputDecoration(
                                    labelText: "Trade Type",
                                    prefixIcon: Icon(
                                      Icons.candlestick_chart,
                                      color: primaryColor,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 16,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),

                                  items: const [
                                    DropdownMenuItem(
                                      value: "Call",
                                      child: Text(
                                        "Call",
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: "Put",
                                      child: Text(
                                        "Put",
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],

                                  onChanged: (value) {
                                    setModalState(() {
                                      selectedValue = value!;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 8),

                          // Row(
                          //   children: [
                          TextFormField(
                            controller: entryController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Enter entry price";
                              }

                              if (double.tryParse(value) == null) {
                                return "Enter valid number";
                              }

                              return null;
                            },
                            onChanged: (_) {
                              calculatedField();
                              setModalState(() {});
                            },
                            // readOnly: true,
                            decoration: InputDecoration(
                              labelText: "Entry Price",

                              prefixIcon: Icon(
                                Icons.login,
                                color: primaryColor,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          TextFormField(
                            controller: slController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Enter Stoploss";
                              }

                              if (double.tryParse(value) == null) {
                                return "Enter valid number";
                              }

                              return null;
                            },
                            //      onChanged: (_) {
                            //   calculatedField();
                            //   setModalState(() {});
                            // },
                            // readOnly: true,
                            decoration: InputDecoration(
                              labelText: "Enter StopLoss",

                              prefixIcon: Icon(
                                Icons.security,
                                color: primaryColor,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          TextFormField(
                            controller: exitController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Enter exit price";
                              }

                              if (double.tryParse(value) == null) {
                                return "Enter valid number";
                              }

                              return null;
                            },
                            onChanged: (_) {
                              calculatedField();
                              setModalState(() {});
                            },
                            // readOnly: true,
                            decoration: InputDecoration(
                              labelText: "Exit Price",

                              prefixIcon: Icon(
                                Icons.logout,
                                color: primaryColor,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          TextFormField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            validator: (value) =>
                                value!.isEmpty ? "Enter quantity taken" : null,
                            onChanged: (_) {
                              calculatedField();
                              setModalState(() {});
                            },
                            // decoration: customDecoration,
                            // readOnly: true,
                            decoration: InputDecoration(
                              labelText: "Enter Quantity",

                              prefixIcon: Icon(
                                Icons.inventory_2_outlined,
                                color: primaryColor,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(
                                  color: primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: amountInvestedController,
                                  readOnly: true,
                                  decoration: InputDecoration(
                                    labelText: "Invested ",
                                    prefixIcon: Icon(
                                      Icons.account_balance_wallet_outlined,
                                      color: primaryColor,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),

                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: TextFormField(
                                  controller: outputController,
                                  readOnly: true,
                                  decoration: InputDecoration(
                                    labelText: "Output",
                                    prefixIcon: Icon(
                                      Icons.analytics_outlined,
                                      color: primaryColor,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),

                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 25),

                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.save, color: Colors.white),
                              label: Text(
                                trade == null ? "SAVE TRADE" : "UPDATE TRADE",
                                // "SAVE TRADE",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                elevation: 5,
                                backgroundColor: primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () async {
                                if (!_formKey.currentState!.validate()) {
                                  return;
                                }

                                // Save Data

                                final tradesModel = TradeModel(
                                  id: trade?.id ?? const Uuid().v4(),
                                  customerId: cusId,
                                  date: dateController.text,
                                  tradeTaken: strikeController.text,
                                  tradeType: selectedValue,
                                  entry:
                                      double.tryParse(entryController.text) ??
                                      0,
                                  sl: double.tryParse(slController.text) ?? 0,
                                  exit:
                                      double.tryParse(exitController.text) ?? 0,
                                  qty: int.tryParse(qtyController.text) ?? 0,
                                  amountInvested: double.tryParse(
                                    amountInvestedController.text,
                                  ),
                                  output: double.tryParse(
                                    outputController.text,
                                  ),
                                  profitLoss: typeController.text,
                                );

                                // final fine = double.tryParse(controller.text) ?? 0;
                                if (isSaving) return;

                                isSaving = true;

                                try {
                                  if (trade == null) {
                                    await context
                                        .read<TradeProvider>()
                                        .addTrade(tradesModel);
                                  } else {
                                    await context
                                        .read<TradeProvider>()
                                        .updateTrade(tradesModel);
                                  }
                                  String jsonData = jsonEncode(tradesModel);
                                  print(jsonData);
                                  Navigator.pop(context);
                                } finally {
                                  isSaving = false;
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ), // final status = context
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
