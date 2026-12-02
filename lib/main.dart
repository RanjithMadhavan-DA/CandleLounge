import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart';
// import 'package:path/path.dart';
import 'package:provider/provider.dart';
import '../provider/candle_provider.dart';
import '../provider/attendence_provider.dart';
import '../provider/payment_provider.dart';
import '../provider/trade_provider.dart';
import '../screens/landing_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:device_preview/device_preview.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CandleProvider()..loadCustomer()),
        ChangeNotifierProvider(create: (_) => AttendenceProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => TradeProvider()),
      ],
      child: DevicePreview(enabled: true, builder: (context) => MyApp()),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const LandingScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
