import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';/
import '../repository/repo.dart';
import '../models/attendence.dart';
import 'package:intl/intl.dart';
// import 'package:sqflite/sqflite.dart';
// import '../database/database_conn.dart';

class AttendenceProvider with ChangeNotifier {
  // DatabaseConnection _databaseConnection = DatabaseConnection.instance;
  Repository repository = Repository();

  List<AttendenceModel> _attendence = [];
  List<AttendenceModel> _tempAttendence = [];
  List<AttendenceModel> get attendence => _attendence;
  String table = 'tab_attendence';
  //status updation
  String _selectedStatus = 'present';
  String get selectedstatus => _selectedStatus;

  void setStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  Future<void> addAttendence(AttendenceModel model) async {
    print('inside add function in provider');
    final cu = model.toJson();
    await repository.insertItems(table, cu);
    _attendence.add(model);
    notifyListeners();
  }

  Future<void> loadAttendence() async {
    final data = await repository.readItems(table);
    _attendence = data
        .map<AttendenceModel>((e) => AttendenceModel.fromJson(e))
        .toList();
    _tempAttendence = List.from(_attendence);
    notifyListeners();
  }

  Future<void> loadAttendenceByCustomerId(String customerId) async {
    final data = await repository.readAttendanceByCustomer(customerId);

    _attendence = data.map((e) => AttendenceModel.fromJson(e)).toList();
    _tempAttendence = List.from(_attendence);
    notifyListeners();
  }
  // Future<void> loadCustomerById(String id) async {
  //   // // isLoading = true;
  //   // notifyListeners();n
  //   // final db = await _databaseConnection;

  //   final data = await repository.readID(table, id); //read from database
  //   _attendence = data
  //       .map<AttendenceModel>((e) => AttendenceModel.fromJson(e))
  //       .where((t) => t.id == id)
  //       .toList();
  //   notifyListeners();
  // }

  // Future<void> searchCustomer(String name) async {
  //   final items = await repository.searchName(name);

  //   _attendence = items; // update state
  //   notifyListeners(); // update UI
  // }

  int get presentCount {
    return filteredAttendance.where((e) => e.status == "present").length;
  }

  int get absentCount {
    return filteredAttendance.where((e) => e.status == "absent").length;
  }

  DateTimeRange? dateRange;

  void setDateRange(DateTimeRange range) {
    dateRange = range;
    notifyListeners();
  }

  List<AttendenceModel> get filteredAttendance {
    if (dateRange == null) {
      return _attendence;
    }

    return _attendence.where((e) {
      final attendanceDate = DateFormat('dd-MM-yyyy').parse(e.date);

      return attendanceDate.isAfter(
            dateRange!.start.subtract(const Duration(days: 1)),
          ) &&
          attendanceDate.isBefore(dateRange!.end.add(const Duration(days: 1)));
    }).toList();
  }

  void clearDateRange() {
    dateRange = null;
    notifyListeners();
  }
}
