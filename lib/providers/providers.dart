import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printer_v2/data/local/local_data_service.dart';
import 'package:printer_v2/data/local/local_data_service_impl.dart';
import 'package:printer_v2/repository/printer_repository.dart';
import 'package:printer_v2/repository/printer_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences instance not provided.');
});

final localDataServiceProvider = Provider<LocalDataService>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return LocalDataServiceImpl(preferences: preferences);
});

final printerRepositoryProvider = Provider<PrinterRepository>((ref) {
  final localDataService = ref.watch(localDataServiceProvider);
  return PrinterRepositoryImpl(localDataService: localDataService);
});


