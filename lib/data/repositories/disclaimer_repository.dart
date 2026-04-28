import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';

class DisclaimerRepository {
  Future<bool> isAccepted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(prefsDisclaimerAceptado) ?? false;
  }

  Future<void> accept() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefsDisclaimerAceptado, true);
  }
}
