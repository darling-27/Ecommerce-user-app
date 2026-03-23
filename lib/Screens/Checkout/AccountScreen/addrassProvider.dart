import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddressProvider extends ChangeNotifier {
  String _address = "";

  String get address => _address;

  Future<void> setAddress(String newAddress) async {
    _address = newAddress;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('address', newAddress);
    notifyListeners();
  }

  Future<void> loadAddress() async {
    final prefs = await SharedPreferences.getInstance();
    _address = prefs.getString('address') ?? "";
    notifyListeners();
  }

  Future<void> clearAddress() async {
    _address = "";
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('address');
    notifyListeners();
  }
}
