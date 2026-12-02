import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../provider/candle_provider.dart';
import '../screens/cus_add_screen.dart';
import '../screens/cus_detail_screen.dart';
import '../ui/app_colors.dart';
import '../provider/payment_provider.dart';
import '../models/payments.dart';
import 'package:uuid/uuid.dart';
import 'package:custom_date_range_picker/custom_date_range_picker.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({required this.cusId, super.key});

  final String cusId;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedFilter = "All";
  DateTimeRange? selectedRange;

  void initState() {
    super.initState();
    // Customer loading........
    Future.microtask(() {
      context.read<CandleProvider>().loadCustomerById(widget.cusId);
    });
    //Attendence loading...............
    Future.microtask(() {
      context.read<PaymentProvider>().loadPaymentById(widget.cusId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();

    List<PaymentModel> filteredList = paymentProvider.payment
        .where((e) => e.customerId == widget.cusId)
        .toList();

    if (selectedFilter != "All") {
      filteredList = filteredList
          .where((e) => e.category == selectedFilter)
          .toList();
    }
    if (selectedRange != null) {
      filteredList = filteredList.where((payment) {
        final paymentDate = DateFormat('dd-MM-yyyy').parse(payment.date!);

        return paymentDate.isAfter(
              selectedRange!.start.subtract(const Duration(days: 1)),
            ) &&
            paymentDate.isBefore(
              selectedRange!.end.add(const Duration(days: 1)),
            );
      }).toList();
      // // Sort latest payment first
      // filteredList.sort((a, b) {
      //   final dateA = DateFormat('dd-MM-yyyy').parse(a.date!);
      //   final dateB = DateFormat('dd-MM-yyyy').parse(b.date!);

      //   return dateB.compareTo(dateA);
      // });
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
          ///.....CONTAINER FOR NAME,TOTAL PAYMENTS,PAID,PENDING START HERE...........
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0AA3C2), Color(0xFF087E98)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  "Payment Summary",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),

                const SizedBox(height: 8),
                Consumer<CandleProvider>(
                  builder: (context, provider, child) {
                    final customer = provider.customer
                        .where((c) => c.id == widget.cusId)
                        .firstOrNull;
                    if (customer == null) {
                      return const CircularProgressIndicator();
                    }

                    return Text(
                      customer.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                //
                const SizedBox(height: 18),
                // Consumer<PaymentProvider>(
                //   builder: (context, value, child) {
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryItem(
                      "Total",
                      paymentProvider.payment.length.toString(),
                      Icons.receipt_long,
                    ),

                    _summaryItem(
                      "Paid",
                      paymentProvider.paidCount.toString(),
                      Icons.check_circle,
                    ),

                    _summaryItem(
                      "Pending",
                      paymentProvider.pendingCount.toString(),
                      Icons.pending,
                    ),
                  ],
                ),
                // },
                // )
              ],
            ),
          ),

          ////..........CONTAINER END HERE..........

          ///....FILTER CHIPS FOR FILTER PAYMENT BY ALL,PAID,PENDING......
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                filterChip("All"),
                const SizedBox(width: 8),

                filterChip("Paid"),
                const SizedBox(width: 8),

                filterChip("Pending"),
              ],
            ),
          ),

          /////.........FILTER CHIP END HERE......

          ///.......SELECTED DATE FILTER TEXT HERE.......
          if (selectedRange != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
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
                      "${DateFormat('dd MMM yyyy').format(selectedRange!.start)}"
                      " - "
                      "${DateFormat('dd MMM yyyy').format(selectedRange!.end)}",
                      style: const TextStyle(fontWeight: FontWeight.w600),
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

          ///...SELECTED DATE TEXT END HERE.....

          ///.....LIST VIEW CARD START HERE.....
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final tx = filteredList[index];

                      return Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              // offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                /// LEFT ICON
                                CircleAvatar(
                                  backgroundColor: tx.category == "Paid"
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,
                                  child: Icon(
                                    tx.category == "Paid"
                                        ? Icons.check_circle
                                        : Icons.pending,
                                    color: tx.category == "Paid"
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),

                                SizedBox(width: 12),

                                /// TEXT SECTION
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.category == "Paid"
                                            ? "Payment Received"
                                            : "Payment Pending",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),

                                      // SizedBox(height: 4),
                                      Text(
                                        (tx.date),
                                        style: TextStyle(
                                          color: Colors.grey,
                                          // fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tx.category == "Paid"
                                        ? Colors.green.shade50
                                        : Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    tx.category,
                                    style: TextStyle(
                                      color: tx.category == "Paid"
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            Row(
                              children: [
                                Icon(
                                  Icons.payments,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tx.type == PaymentMethod.NotPaid
                                      ? "Not Paid"
                                      : tx.type.name,
                                ),

                                // Text(tx.type.name),
                                const Spacer(),

                                Text(
                                  "₹${tx.amount}",
                                  style: TextStyle(
                                    color: tx.category == "Paid"
                                        ? Colors.green
                                        : Colors.red,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (tx.category == "Pending") ...[
                              const SizedBox(height: 15),
                              //...UPDATE PAIYMENT SCREEN  START HERE  . ..
                              InkWell(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      final amountController =
                                          TextEditingController();
                                      // String? selectedType;
                                      PaymentMethod? selectedValue1;
                                      final paymentType1 = PaymentMethod.values;

                                      return StatefulBuilder(
                                        builder: (context, setDialogState) {
                                          return AlertDialog(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            title: const Text("Update Payment"),

                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                TextFormField(
                                                  controller: amountController,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  decoration: InputDecoration(
                                                    labelText: "Amount",
                                                    fillColor: Colors.white,
                                                    filled: true,
                                                    prefixIcon: const Icon(
                                                      Icons.currency_rupee,
                                                      color: primaryColor,
                                                    ),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                  ),
                                                ),

                                                const SizedBox(height: 20),

                                                Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    "Payment Method",
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          Colors.grey.shade700,
                                                    ),
                                                  ),
                                                ),

                                                const SizedBox(height: 10),

                                                Wrap(
                                                  spacing: 10,
                                                  runSpacing: 10,
                                                  // children:
                                                  children: paymentType1.map((
                                                    type,
                                                  ) {
                                                    final selected =
                                                        selectedValue1 == type;

                                                    return ChoiceChip(
                                                      label: Text(type.name),
                                                      selected: selected,
                                                      selectedColor:
                                                          primaryColor,
                                                      backgroundColor:
                                                          Colors.grey.shade100,
                                                      labelStyle: TextStyle(
                                                        color: selected
                                                            ? Colors.white
                                                            : Colors.black87,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadiusGeometry.circular(
                                                              12,
                                                            ),
                                                      ),
                                                      onSelected: (_) {
                                                        setDialogState(() {
                                                          selectedValue1 = type;
                                                        });
                                                      },
                                                    );
                                                  }).toList(),
                                                ),
                                              ],
                                            ),

                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text("Cancel"),
                                              ),

                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: primaryColor,
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                ),
                                                onPressed: () async {
                                                  if (amountController
                                                          .text
                                                          .isEmpty ||
                                                      selectedValue1 == null) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          "Enter amount and select payment type",
                                                        ),
                                                      ),
                                                    );
                                                    return;
                                                  }

                                                  // Save Payment
                                                  final updatePayment =
                                                      PaymentModel(
                                                        id: tx.id,
                                                        customerId:
                                                            tx.customerId,
                                                        date: tx.date,
                                                        amount:
                                                            double.tryParse(
                                                              amountController
                                                                  .text,
                                                            ) ??
                                                            tx.amount,
                                                        type: selectedValue1!,
                                                        category: 'Paid',
                                                      );
                                                  await context
                                                      .read<PaymentProvider>()
                                                      .updatePayment(
                                                        updatePayment,
                                                      );

                                                  Navigator.pop(context);
                                                },
                                                child: const Text("Submit"),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  );
                                },

                                ////.....UPDATE PAYMENT SECTION END HERE.....
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.red.shade300,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.currency_rupee,
                                        color: Colors.red,
                                        size: 18,
                                      ),

                                      SizedBox(width: 6),
                                      Text(
                                        "Update Pending Payment",
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              ////.....UPDATE PAYMENT SECTION END HERE.....
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            //   },
            // ),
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
          "Add Payment",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          // final AttendenceModel attendence=AttendenceModel
          addAttendenceSheet(context, widget.cusId.toString());
        },
      ),

      ///..PAYMENT ADDING BUTTON END HERE...
    );
  }

  //USED FOR HEAD OF THIS SCREEN CUSTOMER PAYMENT
  Widget _summaryItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(title, style: const TextStyle(color: Colors.white70)),
      ],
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
void addAttendenceSheet(BuildContext context, String cusId) {
  final dateController = TextEditingController();
  final amountController = TextEditingController();
  PaymentMethod? selectedValue;
  final paymentType = PaymentMethod.values;

  // final List<String> paymentType = ['Cash', 'Upi', 'NetBanking', 'Other'];
  String? selectedOption = '';
  bool isSaving = false;
  var _formKey = GlobalKey<FormState>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            // padding: const EdgeInsets.all(16),
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 15),

                const Text(
                  "Add Payment",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 4),

                Text(
                  "Record customer payment details",
                  style: TextStyle(color: Colors.grey.shade600),
                ),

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
                              // filled: true,
                              // fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                // borderSide: BorderSide.none,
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
                        // Row(
                        //   children: [
                        TextFormField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              value!.isEmpty ? "Enter amount" : null,
                          // readOnly: true,
                          decoration: InputDecoration(
                            labelText: "Payment Amount",

                            prefixIcon: Icon(
                              Icons.currency_rupee,
                              color: primaryColor,
                            ),
                            // filled: true,
                            // fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              // borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        if (selectedOption == "Paid") ...[
                          SizedBox(height: 8),
                          Text(
                            "Payment Method",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),

                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: paymentType.map((type) {
                              final selected = selectedValue == type;

                              return ChoiceChip(
                                label: Text(type.name),
                                selected: selected,
                                selectedColor: primaryColor,
                                backgroundColor: Colors.grey.shade100,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    12,
                                  ),
                                ),
                                onSelected: (_) {
                                  setModalState(() {
                                    selectedValue = type;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                        SizedBox(height: 12),
                        Text(
                          "Payment category",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),

                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setModalState(() {
                                    selectedOption = "Paid";
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: selectedOption == "Paid"
                                        ? Colors.green
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.green),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: selectedOption == "Paid"
                                            ? Colors.white
                                            : Colors.green,
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        "Paid",
                                        style: TextStyle(
                                          color: selectedOption == "Paid"
                                              ? Colors.white
                                              : Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 5),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setModalState(() {
                                    selectedOption = "Pending";
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: selectedOption == "Pending"
                                        ? Colors.red
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.red),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: selectedOption == "Pending"
                                            ? Colors.white
                                            : Colors.red,
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        "Pending",
                                        style: TextStyle(
                                          color: selectedOption == "Pending"
                                              ? Colors.white
                                              : Colors.red,
                                        ),
                                      ),
                                    ],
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
                            label: const Text(
                              "SAVE PAYMENT",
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

                              // category required
                              if (selectedOption == null ||
                                  selectedOption!.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please select payment category",
                                    ),
                                  ),
                                );
                                return;
                              }

                              // Payment type required only for Paid
                              if (selectedOption == "Paid" &&
                                  selectedValue == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please select payment method",
                                    ),
                                  ),
                                );
                                return;
                              }

                              // Save Data

                              final payments = PaymentModel(
                                id: Uuid().v4(),
                                customerId: cusId,
                                date: dateController.text,
                                amount:
                                    double.tryParse(amountController.text) ?? 0,
                                category: selectedOption.toString(),
                                type: selectedOption == "Paid"
                                    ? selectedValue!
                                    : PaymentMethod.NotPaid,
                              );
                              // final fine = double.tryParse(controller.text) ?? 0;
                              if (isSaving) return;

                              isSaving = true;

                              try {
                                await context
                                    .read<PaymentProvider>()
                                    .addPayment(payments);
                                String jsonData = jsonEncode(payments);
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
          );
        },
      );
    },
  );
}
