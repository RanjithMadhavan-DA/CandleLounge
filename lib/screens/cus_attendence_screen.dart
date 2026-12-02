import 'dart:convert';
// import 'dart:io';

import '../models/attendence.dart';
import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
// import '../models/customer.dart';
import 'package:uuid/uuid.dart';
import '../provider/candle_provider.dart';
import '../provider/attendence_provider.dart';
import 'package:intl/intl.dart';
import '../ui/app_colors.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:custom_date_range_picker/custom_date_range_picker.dart';

class AttendenceScreen extends StatefulWidget {
  const AttendenceScreen({required this.cusId, super.key});

  final String cusId;

  @override
  State<AttendenceScreen> createState() => _AttendenceScreenState();
}

class _AttendenceScreenState extends State<AttendenceScreen> {
  DateTime today = DateTime.now();

  void initState() {
    super.initState();
    // Customer loading........
    Future.microtask(() {
      context.read<CandleProvider>().loadCustomerById(widget.cusId);
    });
    //Attendence loading...............
    Future.microtask(() {
      context.read<AttendenceProvider>().loadAttendenceByCustomerId(
        widget.cusId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        surfaceTintColor: appbarColor,
        elevation: 0,
        centerTitle: true,

        title: Text(
          'Attendance Management',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        // actions: [
        //   IconButton(
        //     tooltip: 'Edit Attendence',
        //     icon: const Icon(Icons.edit, color: Colors.white),
        //     onPressed: () {},
        //   ),
        // ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Consumer<CandleProvider>(
                builder: (context, provider, child) {
                  final customer = provider.customer.firstWhere(
                    (c) => c.id == widget.cusId,
                  );
                  return Column(
                    children: [
                      Text(
                        customer.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        customer.phone,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  );
                },
              ),

              SizedBox(height: 8),

              //....PRESENT/ABSENT CARD  START...... //
              Consumer<AttendenceProvider>(
                builder: (context, provider, child) {
                  return Container(
                    margin: const EdgeInsets.only(top: 15),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: summaryCard(
                            "Present",
                            provider.presentCount.toString(),
                            Colors.green,
                            Icons.check_circle,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: summaryCard(
                            "Absent",
                            provider.absentCount.toString(),
                            Colors.red,
                            Icons.cancel,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              //....CUSTOMER CARD  END...... //
              SizedBox(height: 15),

              //....FILTERING CARD  START...... //
              Consumer<AttendenceProvider>(
                builder: (context, provider, child) {
                  return InkWell(
                    onTap: () async {
                      showCustomDateRangePicker(
                        context,
                        dismissible: true,
                        minimumDate: DateTime.utc(2010, 1, 1),

                        maximumDate: DateTime.utc(2050, 1, 1),
                        startDate: provider.dateRange?.start,
                        endDate: provider.dateRange?.end,

                        backgroundColor: Colors.white,
                        primaryColor: primaryColor,
                        onApplyClick: (start, end) {
                          setState(() {
                            provider.setDateRange(
                              DateTimeRange(start: start, end: end),
                            );
                          });
                        },
                        onCancelClick: () {
                          provider.clearDateRange();
                        },
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 8),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.date_range),
                          SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              provider.dateRange == null
                                  ? "Select Date Range"
                                  : "${DateFormat('dd/MM/yyyy').format(provider.dateRange!.start)}"
                                        " - "
                                        "${DateFormat('dd/MM/yyyy').format(provider.dateRange!.end)}",
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              //....CUSTOMER CARD  END...... //
              SizedBox(height: 10),

              //....CALENDER VIEW CARD  START...... //
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                ),
                child: Consumer<AttendenceProvider>(
                  builder: (context, provider, child) {
                    return TableCalendar(
                      rowHeight: 40,
                      focusedDay: today,
                      firstDay: DateTime.utc(2010, 1, 1),
                      lastDay: DateTime.utc(2035, 12, 31),
                      availableGestures: AvailableGestures.horizontalSwipe,

                      // selectedDayPredicate: (day) {
                      //   return isSameDay(today, day);
                      // },
                      // onDaySelected: _onDaySelected,
                      headerStyle: const HeaderStyle(
                        titleCentered: true,
                        formatButtonVisible: false,
                      ),

                      // calendarStyle: CalendarStyle(outsideDaysVisible: false),
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          if (isPresentDay(day, provider.filteredAttendance)) {
                            return Container(
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${day.day}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            );
                          }

                          if (isAbsentDay(day, provider.filteredAttendance)) {
                            return Container(
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${day.day}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            );
                          }

                          return null;
                        },
                      ),
                    );
                  },
                ),
              ),
              //....CUSTOMER CARD END...... //
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Add Attendance",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          // final AttendenceModel attendence=AttendenceModel
          addAttendenceSheet(context, widget.cusId.toString());
        },
      ),
      // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}

bool isPresentDay(DateTime day, List<AttendenceModel> attendanceList) {
  return attendanceList.any((e) {
    final attendanceDate = DateFormat('dd-MM-yyyy').parse(e.date);

    return attendanceDate.year == day.year &&
        attendanceDate.month == day.month &&
        attendanceDate.day == day.day &&
        e.status == 'present';
  });
}

bool isAbsentDay(DateTime day, List<AttendenceModel> attendanceList) {
  return attendanceList.any((e) {
    final attendanceDate = DateFormat('dd-MM-yyyy').parse(e.date);

    return attendanceDate.year == day.year &&
        attendanceDate.month == day.month &&
        attendanceDate.day == day.day &&
        e.status == 'absent';
  });
}

void addAttendenceSheet(BuildContext context, String cusId) {
  final dateController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.35,
        // padding: const EdgeInsets.all(16),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Add Attendence",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                controller: dateController,
                readOnly: true,

                decoration: InputDecoration(
                  labelText: "Select Date",

                  prefixIcon: Icon(Icons.calendar_today),
                  filled: true,
                  fillColor: Colors.white,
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

            SizedBox(height: 15),
            Consumer<AttendenceProvider>(
              builder: (context, provider, child) {
                return Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          provider.setStatus("present");
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: provider.selectedstatus == "present"
                                ? Colors.green
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green),
                          ),
                          child: Center(
                            child: Text(
                              "Present",
                              style: TextStyle(
                                color: provider.selectedstatus == "present"
                                    ? Colors.white
                                    : Colors.green,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          provider.setStatus("absent");
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: provider.selectedstatus == "absent"
                                ? Colors.red
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red),
                          ),
                          child: Center(
                            child: Text(
                              "Absent",
                              style: TextStyle(
                                color: provider.selectedstatus == "absent"
                                    ? Colors.white
                                    : Colors.red,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: EdgeInsets.symmetric(vertical: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final status = context
                      .read<AttendenceProvider>()
                      .selectedstatus;
                  final attendence = AttendenceModel(
                    id: Uuid().v4(),
                    customerId: cusId,
                    date: dateController.text,
                    status: status,
                  );
                  // final fine = double.tryParse(controller.text) ?? 0;

                  await context.read<AttendenceProvider>().addAttendence(
                    attendence,
                  );
                  String jsonData = jsonEncode(attendence);
                  print(jsonData);
                  Navigator.pop(context);
                },
                child: Text(
                  "Add Attendence",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget summaryCard(String title, String value, Color color, IconData icon) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
    ),
    child: Column(
      children: [
        Icon(icon, color: color, size: 30),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(title),
      ],
    ),
  );
}

// ...
//   floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           showCustomDateRangePicker(
//             context,
//             dismissible: true,
//             minimumDate: DateTime.now().subtract(const Duration(days: 30)),
//             maximumDate: DateTime.now().add(const Duration(days: 30)),
//             endDate: endDate,
//             startDate: startDate,
//             backgroundColor: Colors.white,
//             primaryColor: Colors.green,
//             onApplyClick: (start, end) {
//               setState(() {
//                 endDate = end;
//                 startDate = start;
//               });
//             },
//             onCancelClick: () {
//               setState(() {
//                 endDate = null;
//                 startDate = null;
//               });
//             },
//           );
//         },
//         tooltip: 'choose date Range',
//         child: const Icon(Icons.calendar_today_outlined, color: Colors.white),
//       ),
