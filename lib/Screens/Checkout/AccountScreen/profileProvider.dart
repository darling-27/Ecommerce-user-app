import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileProvider extends ChangeNotifier {
  File? _profileImage;

  File? get profileImage => _profileImage;

  Future<void> setImage(File image) async {
    _profileImage = image;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', image.path);
    notifyListeners();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profile_image_path');
    if (imagePath != null) {
      _profileImage = File(imagePath);
    }
    notifyListeners();
  }

  Future<void> clearProfile() async {
    _profileImage = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_image_path');
    notifyListeners();
  }
}
