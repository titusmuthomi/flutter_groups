import 'package:shared_preferences/shared_preferences.dart';

class HelperFunctions {
  // keys
  static const String userLoggedInKey = "LOGGEDINKEY";
  static const String userNameKey = "USERNAMEKEY";
  static const String userEmailKey = "USEREMAILKEY";

  // saving data to shared preferences
  static Future<bool> saveUserLoggedInStatus(bool isLoggedIn) async {
    final sf = await SharedPreferences.getInstance();
    return sf.setBool(userLoggedInKey, isLoggedIn);
  }

  static Future<bool> saveUserName(String name) async {
    final sf = await SharedPreferences.getInstance();
    return sf.setString(userNameKey, name);
  }

  static Future<bool> saveUserEmail(String email) async {
    final sf = await SharedPreferences.getInstance();
    return sf.setString(userEmailKey, email);
  }

  static Future<void> clearUser() async {
    final sf = await SharedPreferences.getInstance();
    await sf.remove(userLoggedInKey);
    await sf.remove(userNameKey);
    await sf.remove(userEmailKey);
  }

  // getting data from shared preferences
  static Future<bool?> getUserLoggedInStatus() async {
    final sf = await SharedPreferences.getInstance();
    return sf.getBool(userLoggedInKey);
  }

  static Future<String?> getUserName() async {
    final sf = await SharedPreferences.getInstance();
    return sf.getString(userNameKey);
  }

  static Future<String?> getUserEmail() async {
    final sf = await SharedPreferences.getInstance();
    return sf.getString(userEmailKey);
  }
}
