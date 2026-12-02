import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/customer.dart';
import 'package:uuid/uuid.dart';
import '../provider/candle_provider.dart';
import 'package:intl/intl.dart';
import '../ui/app_colors.dart';

class CustomerEditScreen extends StatefulWidget {
  const CustomerEditScreen({super.key, required this.customer});
  final CustomerModel customer;
  @override
  State<CustomerEditScreen> createState() => _CustomerEditScreenState();
}

class _CustomerEditScreenState extends State<CustomerEditScreen> {
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController dateController;

  String imagePath = "";
  bool isActive = false;
  final _formKey = GlobalKey<FormState>();
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.customer.name);

    phoneController = TextEditingController(text: widget.customer.phone);

    addressController = TextEditingController(text: widget.customer.address);

    dateController = TextEditingController(text: widget.customer.joinDate);

    imagePath = widget.customer.imagePath;
    isActive = widget.customer.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldColor,
      appBar: AppBar(
        backgroundColor: appbarColor,
        surfaceTintColor: appbarColor,
        elevation: 0,

        title: Text(
          'Customer Registration',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: EdgeInsetsGeometry.all(16),
        child: Form(
          key: _formKey,
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 10),
              ],
            ),
            child: Column(
              children: [
                // const Text(
                //   "Customer Photo",
                //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                // ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () async {
                    final ImagePicker picker = ImagePicker();

                    final XFile? image = await picker.pickImage(
                      source: ImageSource.gallery,
                    );

                    if (image != null) {
                      setState(() {
                        imagePath = image.path;
                      });
                    }
                  },
                  child: Stack(
                    children: [
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF0AA3C2),
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: imagePath.isNotEmpty
                              ? Image.file(File(imagePath), fit: BoxFit.cover)
                              : Container(
                                  color: Colors.grey.shade100,
                                  child: const Icon(
                                    Icons.person,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                ),
                        ),
                      ),

                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFF0AA3C2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                // if (imagePath.isNotEmpty)
                //   Image.file(
                //     File(imagePath),
                //     height: 200,
                //     width: 200,
                //     fit: BoxFit.cover,
                //   ),
                // SizedBox(height: 10),
                TextFormField(
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter customer name";
                    }
                    if (value.trim().length < 3) {
                      return "Name must be at least 3 characters";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.person),
                    labelText: 'Customer Name',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                SizedBox(height: 10),

                TextFormField(
                  controller: phoneController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter phone number";
                    }

                    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                      return "Enter valid 10 digit phone number";
                    }

                    return null;
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.phone),
                    labelText: 'Phone Number',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                SizedBox(height: 10),

                TextFormField(
                  controller: addressController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter address";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.location_on_sharp),
                    labelText: 'Address',
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: dateController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select join date";
                      }
                      return null;
                    },
                    readOnly: true,

                    decoration: InputDecoration(
                      labelText: "Join Date",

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
                SwitchListTile(
                  title: const Text("Customer Active"),
                  value: isActive,
                  onChanged: (value) {
                    setState(() {
                      isActive = value;
                    });
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) {
                        return;
                      }

                      if (imagePath.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please select customer photo"),
                          ),
                        );
                        return;
                      }
                      final updatedCustomer = CustomerModel(
                        id: widget.customer.id,
                        name: nameController.text,
                        phone: phoneController.text,
                        address: addressController.text,
                        imagePath: imagePath,
                        joinDate: dateController.text,
                        isActive: isActive,
                      );

                      await context.read<CandleProvider>().updateCustomer(
                        updatedCustomer,
                      );
                      String jsonData = jsonEncode(updatedCustomer);
                      print(jsonData);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      "UPDATE CUSTOMER",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
