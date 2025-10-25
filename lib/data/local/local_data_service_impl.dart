import 'package:printer_v2/data/local/local_data_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalDataServiceImpl implements LocalDataService {
  LocalDataServiceImpl({required SharedPreferences preferences})
    : _preferences = preferences;

  final SharedPreferences _preferences;

  @override
  String getData(String key) {
    try {
      final response = _preferences.getString(key);
      return response ?? "";
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  Future storeData(String key, {required String data}) async {
    try {
      final response = _preferences.setString(key, data);
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  bool getBoolData(String key) {
    try {
      final response = _preferences.getBool(key);
      return response ?? false;
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  Future storeBoolData(String key, {required bool data}) async {
    try {
      final response = _preferences.setBool(key, data);
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }
}
