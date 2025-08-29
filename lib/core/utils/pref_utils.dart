//ignore: unused_import
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefUtils {
  static SharedPreferences? _sharedPreferences;

  PrefUtils() {
    // init();
    SharedPreferences.getInstance().then((value) {
      _sharedPreferences = value;
    });
  }

  Future<void> init() async {
    _sharedPreferences ??= await SharedPreferences.getInstance();
    debugPrint('SharedPreference Initialized');
  }

  static String getString(String key, [String? defValue]) {
    return _sharedPreferences!.getString(key) ?? defValue ?? "";
  }

  static Future<bool> setString(String key, String value) async {
    return _sharedPreferences?.setString(key, value) ?? Future.value(false);
  }

  static List<String> getStringList(String key, [List<String>? defValue]) {
    return _sharedPreferences?.getStringList(key) ?? defValue ?? [];
  }

  static Future<bool> setStringList(String key, List<String> value) async {
    return _sharedPreferences?.setStringList(key, value) ?? Future.value(false);
  }

  static int getInt(String key, [int defValue = 0]) {
    return _sharedPreferences?.getInt(key) ?? defValue;
  }

  static Future<bool> setInt(String key, int value) async {
    return _sharedPreferences?.setInt(key, value) ?? Future.value(false);
  }

  ///will clear all the data stored in preference
  static void clearPreferencesData() async {
    _sharedPreferences!.clear();
  }

  Future<void> setThemeData(String value) {
    return _sharedPreferences!.setString('themeData', value);
  }

  String getThemeData() {
    try {
      return _sharedPreferences!.getString('themeData')!;
    } catch (e) {
      return 'primary';
    }
  }
}
