import 'package:printer_v2/data/local/local_data_service.dart';
import 'package:printer_v2/repository/printer_repository.dart';
import 'package:printer_v2/res/constants/local_data_constants.dart';

class PrinterRepositoryImpl implements PrinterRepository {
  PrinterRepositoryImpl({required LocalDataService localDataService})
    : _localDataService = localDataService;

  final LocalDataService _localDataService;

  @override
  String getPrinterData() {
    final response = _localDataService.getData(LocalDataConstants.printerData);
    return response;
  }

  @override
  Future storePrinterData({required String data}) async {
    final resposne = await _localDataService.storeData(
      LocalDataConstants.printerData,
      data: data,
    );
    return resposne;
  }

  @override
  bool getPrinterStatus() {
    final response = _localDataService.getBoolData(
      LocalDataConstants.printerStatus,
    );
    return response;
  }

  @override
  Future<dynamic> storePrinterStatus(bool data) async {
    final resposne = await _localDataService.storeBoolData(
      LocalDataConstants.printerStatus,
      data: data,
    );
    return resposne;
  }
}
