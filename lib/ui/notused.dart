 //....CUSTOMER CARD  START...... //
              // Text('Welcome Attendence screen'),
              // Consumer<CandleProvider>(
              //   builder: (context, provider, child) {
              //     if (provider.customer.isEmpty) {
              //       return const Center(child: CircularProgressIndicator());
              //     }

              //     final customer = provider.customer.firstWhere(
              //       (c) => c.id == widget.cusId,
              //     );
              //     return Container(
              //       width: double.infinity,
              //       padding: const EdgeInsets.all(20),
              //       decoration: BoxDecoration(
              //         gradient: LinearGradient(
              //           colors: [primaryColor, primaryColor.withOpacity(.8)],
              //           begin: Alignment.topLeft,
              //           end: Alignment.bottomRight,
              //         ),
              //         borderRadius: BorderRadius.circular(20),
              //       ),
              //       child: Row(
              //         children: [
              //           CircleAvatar(
              //             radius: 35,
              //             backgroundImage: FileImage(File(customer.imagePath)),
              //           ),
              //           const SizedBox(width: 15),
              //           Column(
              //             crossAxisAlignment: CrossAxisAlignment.start,
              //             children: [
              //               Text(
              //                 customer.name,
              //                 style: const TextStyle(
              //                   color: Colors.white,
              //                   fontSize: 18,
              //                   fontWeight: FontWeight.bold,
              //                 ),
              //               ),
              //               Text(
              //                 customer.phone,
              //                 style: const TextStyle(color: Colors.white70),
              //               ),
              //             ],
              //           ),
              //         ],
              //       ),
              //     );

              //   },
              // ),
              //....CUSTOMER CARD  END...... //


              //.calender cardd

              
              // Consumer<AttendenceProvider>(
              //   builder: (context, provider, child) {
              //     return InkWell(
              //       onTap: () async {
              //         final DateTimeRange? picked = await showDateRangePicker(
              //           context: context,
              //           firstDate: DateTime(2020),
              //           lastDate: DateTime(2035),
              //           initialDateRange: provider.dateRange,
              //         );

              //         if (picked != null) {
              //           provider.setDateRange(picked);
              //         }
              //       },
              //       child: Container(
              //         padding: const EdgeInsets.all(16),
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           borderRadius: BorderRadius.circular(16),
              //         ),
              //         child: Row(
              //           children: [
              //             const Icon(Icons.date_range),
              //             const SizedBox(width: 10),

              //             Expanded(
              //               child: Text(
              //                 provider.dateRange == null
              //                     ? "Select Date Range"
              //                     : "${DateFormat('dd-MM-yyyy').format(provider.dateRange!.start)}"
              //                           "  →  "
              //                           "${DateFormat('dd-MM-yyyy').format(provider.dateRange!.end)}",
              //               ),
              //             ),
              //           ],
              //         ),
              //       ),
              //     );
              //   },
              // ),,
              /////........./////.....////
              ///
              

              // Consumer<AttendenceProvider>(
              //   builder: (context, provider, child) {
              //     return ElevatedButton(
              //       onPressed: () {
              //         showCustomDateRangePicker(
              //           context,
              //           dismissible: true,
              //           minimumDate: DateTime.utc(2010, 1, 1),

              //           maximumDate: DateTime.utc(2050, 1, 1),
              //           startDate: provider.dateRange?.start,
              //           endDate: provider.dateRange?.end,

              //           backgroundColor: Colors.white,
              //           primaryColor: primaryColor,
              //           onApplyClick: (start, end) {
              //             setState(() {
              //               provider.setDateRange(
              //                 DateTimeRange(start: start, end: end),
              //               );
              //             });
              //           },
              //           onCancelClick: () {
              //             provider.clearDateRange();
              //           },
              //         );
              //       },
              //       child: const Icon(
              //         Icons.calendar_today_outlined,
              //         color: Colors.white,
              //       ),
              //     );
              //   },
              // ),
              // Container(
              //   padding: const EdgeInsets.all(12),
              //   decoration: BoxDecoration(
              //     color: Colors.white,
              //     borderRadius: BorderRadius.circular(12),
              //   ),
              //   child: Row(
              //     children: [
              //       const Icon(Icons.filter_alt),
              //       const SizedBox(width: 10),
              //       Consumer<AttendenceProvider>(
              //         builder: (context, provider, child) {
              //           return Text(
              //             provider.dateRange == null
              //                 ? "All Dates"
              //                 : "${DateFormat('dd/MM/yyyy').format(provider.dateRange!.start)}"
              //                       " - "
              //                       "${DateFormat('dd/MM/yyyy').format(provider.dateRange!.end)}",
              //           );
              //         },
              //       ),
              //     ],
              //   ),
              //   // })
              // ),