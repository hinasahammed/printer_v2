import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter_pos_printer_platform_image_3/flutter_pos_printer_platform_image_3.dart';
import 'package:printer_v2/model/printer_model.dart';
import 'package:printer_v2/providers/providers.dart';
import 'package:printer_v2/repository/printer_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart' show rootBundle;

part 'printer_viewmodel.g.dart';

class PrinterState {
  PrinterState({
    this.defaultPrinterType = PrinterType.usb,
    this.isBle = false,
    this.reconnect = false,
    this.isConnected = false,
    required this.devices,
    this.currentStatus = BTStatus.none,
    this.currentUsbStatus = USBStatus.none,
    required this.pendingTasks,
    this.ipAddress = "",
    this.port = "9100",
    this.selectedPrinter,
    this.isPrinterEnabled = false,
    this.lastConnectedPrinter,
  });
  final PrinterType defaultPrinterType;
  final bool isBle;
  final bool reconnect;
  final bool isConnected;
  final List<PrinterModel> devices;
  final BTStatus currentStatus;
  final USBStatus currentUsbStatus;
  final List<int> pendingTasks;
  final String ipAddress;
  final String port;
  final PrinterModel? selectedPrinter;
  final bool isPrinterEnabled;
  final PrinterModel? lastConnectedPrinter;

  PrinterState copyWith({
    PrinterType? defaultPrinterType,
    bool? isBle,
    bool? reconnect,
    bool? isConnected,
    List<PrinterModel>? devices,
    BTStatus? currentStatus,
    USBStatus? currentUsbStatus,
    List<int>? pendingTasks,
    String? ipAddress,
    String? port,
    PrinterModel? selectedPrinter,
    bool clearSelectedPrinter = false,
    bool? isPrinterEnabled,
    PrinterModel? lastConnectedPrinter,
  }) {
    return PrinterState(
      devices: devices ?? this.devices,
      pendingTasks: pendingTasks ?? this.pendingTasks,
      currentStatus: currentStatus ?? this.currentStatus,
      currentUsbStatus: currentUsbStatus ?? this.currentUsbStatus,
      defaultPrinterType: defaultPrinterType ?? this.defaultPrinterType,
      ipAddress: ipAddress ?? this.ipAddress,
      isBle: isBle ?? this.isBle,
      isConnected: isConnected ?? this.isConnected,
      port: port ?? this.port,
      reconnect: reconnect ?? this.reconnect,
      selectedPrinter: clearSelectedPrinter
          ? null
          : selectedPrinter ?? this.selectedPrinter,
      isPrinterEnabled: isPrinterEnabled ?? this.isPrinterEnabled,
      lastConnectedPrinter: lastConnectedPrinter ?? this.lastConnectedPrinter,
    );
  }
}

@riverpod
class PrinterViewmodel extends _$PrinterViewmodel {
  PrinterRepository get _repository => ref.read(printerRepositoryProvider);
  @override
  PrinterState build() {
    // Return initial state FIRST
    final initialState = PrinterState(devices: [], pendingTasks: []);

    // Initialize AFTER the first build
    Future.microtask(() => initialize());

    ref.onDispose(() {
      _subscription?.cancel();
      _subscriptionBtStatus?.cancel();
      _subscriptionUsbStatus?.cancel();
    });

    return initialState;
  }

  void initialize() async {
    getPrinterStatus();
    getPrinterDetails();
    if (Platform.isWindows) {
      state = state.copyWith(defaultPrinterType: PrinterType.usb);
    }

    _scan();

    // Auto-connect to last connected printer if printer is enabled
    if (state.isPrinterEnabled && state.lastConnectedPrinter != null) {
      await _autoConnectLastPrinter();
    }

    _subscriptionBtStatus = PrinterManager.instance.stateBluetooth.listen((
      status,
    ) {
      log(' ----------------- status bt $status ------------------ ');
      state = state.copyWith(currentStatus: status);
      if (status == BTStatus.connected) {
        state = state.copyWith(isConnected: true);
      }
      if (status == BTStatus.none) {
        state = state.copyWith(isConnected: false);
      }
      if (status == BTStatus.connected && state.pendingTasks.isNotEmpty) {
        if (Platform.isAndroid) {
          Future.delayed(const Duration(milliseconds: 1000), () {
            PrinterManager.instance.send(
              type: PrinterType.bluetooth,
              bytes: state.pendingTasks,
            );
            state = state.copyWith(pendingTasks: []);
          });
        } else if (Platform.isIOS) {
          PrinterManager.instance.send(
            type: PrinterType.bluetooth,
            bytes: state.pendingTasks,
          );
          state = state.copyWith(pendingTasks: []);
        }
      }
    });

    _subscriptionUsbStatus = PrinterManager.instance.stateUSB.listen((status) {
      log(' ----------------- status usb $status ------------------ ');
      state = state.copyWith(currentUsbStatus: status);
      if (Platform.isAndroid) {
        if (status == USBStatus.connected && state.pendingTasks.isNotEmpty) {
          Future.delayed(const Duration(milliseconds: 1000), () {
            PrinterManager.instance.send(
              type: PrinterType.usb,
              bytes: state.pendingTasks,
            );
            state = state.copyWith(pendingTasks: []);
          });
        }
      }
    });
  }

  Future<void> _autoConnectLastPrinter() async {
    final lastPrinter = state.lastConnectedPrinter;
    if (lastPrinter == null) return;

    log('Auto-connecting to last printer: ${lastPrinter.deviceName}');

    // Set the selected printer
    state = state.copyWith(selectedPrinter: lastPrinter);

    // Wait a bit for the device to be ready
    await Future.delayed(const Duration(milliseconds: 500));

    // Attempt to connect
    try {
      await connectDevice();
      log('Auto-connect successful');
    } catch (e) {
      log('Auto-connect failed: $e');
      // Optionally reset selectedPrinter on failure
      state = state.copyWith(clearSelectedPrinter: true, isConnected: false);
    }
  }

  final printerManager = PrinterManager.instance;
  StreamSubscription<PrinterDevice>? _subscription;
  StreamSubscription<BTStatus>? _subscriptionBtStatus;
  StreamSubscription<USBStatus>? _subscriptionUsbStatus;

  void _scan() {
    state = state.copyWith(devices: []);
    _subscription = printerManager
        .discovery(type: state.defaultPrinterType, isBle: state.isBle)
        .listen((device) {
          state = state.copyWith(
            devices: [
              ...state.devices,
              PrinterModel(
                deviceName: device.name,
                address: device.address,
                isBle: state.isBle,
                vendorId: device.vendorId,
                productId: device.productId,
                typePrinter: state.defaultPrinterType,
              ),
            ],
          );
        });
  }

  void setPort(String value) {
    if (value.isEmpty) value = '9100';
    state = state.copyWith(port: value);
    var device = PrinterModel(
      deviceName: value,
      address: state.ipAddress,
      port: state.port,
      typePrinter: PrinterType.network,
      state: false,
    );
    selectDevice(device);
  }

  void setIpAddress(String value) {
    state = state.copyWith(ipAddress: value);
    var device = PrinterModel(
      deviceName: value,
      address: state.ipAddress,
      port: state.port,
      typePrinter: PrinterType.network,
      state: false,
    );
    selectDevice(device);
  }

  void selectDevice(PrinterModel device) async {
    if (state.selectedPrinter != null) {
      final selectedPrinter = state.selectedPrinter!;
      if ((device.address != selectedPrinter.address) ||
          (device.typePrinter == PrinterType.usb &&
              selectedPrinter.vendorId != device.vendorId)) {
        await PrinterManager.instance.disconnect(
          type: selectedPrinter.typePrinter,
        );
      }
    }
    state = state.copyWith(selectedPrinter: device);
  }

  Future printReceiveTest() async {
    // Auto-connect if printer is enabled but not connected
    if (state.isPrinterEnabled &&
        !state.isConnected &&
        state.lastConnectedPrinter != null) {
      await _autoConnectLastPrinter();
      // Wait for connection to establish
      await Future.delayed(const Duration(milliseconds: 1500));
    }

    List<int> bytes = [];

    // Xprinter XP-N160I
    final profile = await CapabilityProfile.load(name: 'default');
    final generator = Generator(PaperSize.mm80, profile);
    bytes += generator.setGlobalCodeTable('CP1252');
    bytes += generator.text(
      'Test Print',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += await _getImageBytes(generator);
    final List<int> barData = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 4];
    bytes += generator.barcode(
      Barcode.upcA(barData),
      textPos: BarcodeText.below,
      height: 80,
    );
    bytes += generator.text('Product 1');
    bytes += generator.text('Product 2');

    _printEscPos(bytes, generator);
  }

  Future<List<int>> _getImageBytes(Generator generator) async {
    List<int> bytes = [];

    try {
      // Method 1: Load from assets
      final ByteData data = await rootBundle.load(
        'assets/images/barcode-scan.png',
      );
      final Uint8List imageBytes = data.buffer.asUint8List();

      // Decode image
      final img.Image? image = img.decodeImage(imageBytes);

      if (image != null) {
        // Resize image to fit printer width (80mm = ~500 pixels)
        // Adjust width based on your needs (384, 500, or 576 pixels for 80mm paper)
        final img.Image resized = img.copyResize(
          image,
          width: 384,
          height: 220,
        );

        // Convert to black and white for better thermal printing
        final img.Image grayscale = img.grayscale(resized);

        // Print image (centered)
        bytes += generator.image(grayscale, align: PosAlign.center);
      }
    } catch (e) {
      log('Error loading image: $e');
    }

    return bytes;
  }

  /// print ticket
  void _printEscPos(List<int> bytes, Generator generator) async {
    if (state.selectedPrinter == null) return;
    var printer = state.selectedPrinter!;

    switch (printer.typePrinter) {
      case PrinterType.usb:
        bytes += generator.feed(2);
        bytes += generator.cut();
        await printerManager.connect(
          type: printer.typePrinter,
          model: UsbPrinterInput(
            name: printer.deviceName,
            productId: printer.productId,
            vendorId: printer.vendorId,
          ),
        );
        state = state.copyWith(pendingTasks: []);
        break;
      case PrinterType.bluetooth:
        bytes += generator.cut();
        await printerManager.connect(
          type: printer.typePrinter,
          model: BluetoothPrinterInput(
            name: printer.deviceName,
            address: printer.address!,
            isBle: printer.isBle ?? false,
            autoConnect: state.reconnect,
          ),
        );
        state = state.copyWith(pendingTasks: []);
        if (Platform.isAndroid) {
          state = state.copyWith(pendingTasks: bytes);
        }
        break;
      case PrinterType.network:
        bytes += generator.feed(2);
        bytes += generator.cut();
        await printerManager.connect(
          type: printer.typePrinter,
          model: TcpPrinterInput(ipAddress: printer.address!),
        );
        break;
    }

    if (printer.typePrinter == PrinterType.bluetooth && Platform.isAndroid) {
      if (state.currentStatus == BTStatus.connected) {
        printerManager.send(type: printer.typePrinter, bytes: bytes);
        state = state.copyWith(pendingTasks: []);

        // Disconnect after a short delay to allow print to complete
        Future.delayed(const Duration(seconds: 2), () {
          printerManager.disconnect(type: printer.typePrinter);
        });
      }
    } else {
      printerManager.send(type: printer.typePrinter, bytes: bytes);

      // Disconnect after printing
      Future.delayed(const Duration(milliseconds: 2000), () {
        printerManager.disconnect(type: printer.typePrinter);
      });
    }
  }

  Future<void> connectDevice() async {
    state = state.copyWith(isConnected: false);
    if (state.selectedPrinter == null) {
      return;
    }
    final selectedPrinter = state.selectedPrinter!;
    switch (selectedPrinter.typePrinter) {
      case PrinterType.usb:
        await printerManager.connect(
          type: selectedPrinter.typePrinter,
          model: UsbPrinterInput(
            name: selectedPrinter.deviceName,
            productId: selectedPrinter.productId,
            vendorId: selectedPrinter.vendorId,
          ),
        );
        state = state.copyWith(isConnected: true);
        break;
      case PrinterType.bluetooth:
        await printerManager.connect(
          type: selectedPrinter.typePrinter,
          model: BluetoothPrinterInput(
            name: selectedPrinter.deviceName,
            address: selectedPrinter.address ?? "Unknown",
            isBle: selectedPrinter.isBle ?? false,
            autoConnect: state.reconnect,
          ),
        );
        break;
      case PrinterType.network:
        await printerManager.connect(
          type: selectedPrinter.typePrinter,
          model: TcpPrinterInput(ipAddress: selectedPrinter.address!),
        );
        state = state.copyWith(isConnected: true);
        break;
    }
    storePrinterDetails();
  }

  void disConnectPrinter(PrinterType type) {
    printerManager.disconnect(type: type);
    state = state.copyWith(isConnected: false);
  }

  void setPrintertype(PrinterType type) {
    state = state.copyWith(
      defaultPrinterType: type,
      clearSelectedPrinter: true,
      isBle: false,
      isConnected: false,
    );
    _scan();
  }

  void setBluetoothSetup(bool value) {
    state = state.copyWith(
      isBle: value,
      isConnected: false,
      clearSelectedPrinter: true,
    );

    _scan();
  }

  void storePrinterDetails() async {
    if (state.selectedPrinter == null) {
      return;
    }
    final selectedPrinter = state.selectedPrinter!;
    final data = PrinterModel(
      address: selectedPrinter.address,
      deviceName: selectedPrinter.deviceName,
      id: selectedPrinter.id,
      isBle: selectedPrinter.isBle,
      port: selectedPrinter.port,
      productId: selectedPrinter.productId,
      typePrinter: selectedPrinter.typePrinter,
      vendorId: selectedPrinter.vendorId,
      state: selectedPrinter.state,
    );
    await _repository.storePrinterData(data: jsonEncode(data.toJson()));
  }

  void togglePrinter(bool value) async {
    state = state.copyWith(isPrinterEnabled: value);
    await _repository.storePrinterStatus(value);
  }

  void getPrinterStatus() {
    final result = _repository.getPrinterStatus();
    state = state.copyWith(isPrinterEnabled: result);
  }

  void changeReconnect(bool value) {
    state = state.copyWith(reconnect: value);
  }

  void getPrinterDetails() {
    final result = _repository.getPrinterData();
    if (result.isNotEmpty) {
      log(result);
      state = state.copyWith(
        lastConnectedPrinter: PrinterModel.fromJson(jsonDecode(result)),
      );
    }
  }
}
