import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../provider/candle_provider.dart';
import '../screens/cus_add_screen.dart';
import '../screens/cus_detail_screen.dart';
import '../ui/app_colors.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Row(
            // children: [
            SizedBox(height: 5),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    // offset: Offset(0, 3),
                  ),
                ],
              ),
              child: TextFormField(
                controller: _searchController,
                onChanged: (value) {
                  context.read<CandleProvider>().searchCustomer(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search Customer...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),

                  // suffixIcon: IconButton(
                  //   onPressed: () {
                  //     showFilterDialog(context);
                  //   },
                  //   icon: Icon(Icons.tune),
                  // ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),

            // ],
            // ),
            SizedBox(height: 10),
            Expanded(
              child: Consumer<CandleProvider>(
                builder: (context, value, child) {
                  final activeCustomers = value.customer
                      .where((c) => c.isActive)
                      .toList();
                  return ListView.builder(
                    itemCount: activeCustomers.length,
                    itemBuilder: (context, index) {
                      final cus = activeCustomers[index];
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CustomerDetailScreen(customer: cus),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 2,
                          ),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              /// PHOTO
                              CircleAvatar(
                                radius: 30,
                                backgroundImage:
                                    (cus.imagePath != null &&
                                        cus.imagePath.isNotEmpty)
                                    ? FileImage(File(cus.imagePath))
                                    : null,
                                child:
                                    (cus.imagePath == null ||
                                        cus.imagePath.isEmpty)
                                    ? const Icon(Icons.person)
                                    : null,
                              ),

                              const SizedBox(width: 16),

                              /// DETAILS
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cus.name ?? '',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      cus.phone ?? '',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(Icons.arrow_forward_ios, size: 18),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        label: Text('Add Customer', style: TextStyle(color: Colors.white)),
        icon: Icon(Icons.person_add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => customerAddScreen()),
          );
        },
      ),
    );
  }
}
