abstract class PrinterRepository {
  Future<dynamic> storePrinterData({required String data});
  String getPrinterData();
  bool getPrinterStatus();
  Future<dynamic> storePrinterStatus(bool data);
}
