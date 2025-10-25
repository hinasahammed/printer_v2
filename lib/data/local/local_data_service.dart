abstract class LocalDataService {
  Future<dynamic> storeData(String key, {required String data});
  String getData(String key);
  bool getBoolData(String key);
  Future<dynamic> storeBoolData(String key, {required bool data});
}
