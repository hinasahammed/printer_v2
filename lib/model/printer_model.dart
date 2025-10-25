import 'package:flutter_pos_printer_platform_image_3/flutter_pos_printer_platform_image_3.dart';

class PrinterModel {
  int? id;
  String? deviceName;
  String? address;
  String? port;
  String? vendorId;
  String? productId;
  bool? isBle;
  PrinterType typePrinter;
  bool? state;

  PrinterModel({
    this.id,
    this.deviceName,
    this.address,
    this.port,
    this.state,
    this.vendorId,
    this.productId,
    this.typePrinter = PrinterType.bluetooth,
    this.isBle = false,
  });

  // JSON Serialization - toJson
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deviceName': deviceName,
      'address': address,
      'port': port,
      'vendorId': vendorId,
      'productId': productId,
      'isBle': isBle,
      'typePrinter': typePrinter.name, // Converts enum to string
    };
  }

  // JSON Deserialization - fromJson
  factory PrinterModel.fromJson(Map<String, dynamic> json) {
    return PrinterModel(
      id: json['id'],
      deviceName: json['deviceName'],
      address: json['address'],
      port: json['port'],
      vendorId: json['vendorId'],
      productId: json['productId'],
      isBle: json['isBle'],
      typePrinter: _parsePrinterType(json['typePrinter']),
    );
  }

  // Helper method to parse PrinterType from string
  static PrinterType _parsePrinterType(dynamic value) {
    if (value == null) return PrinterType.bluetooth;
    
    if (value is String) {
      switch (value.toLowerCase()) {
        case 'usb':
          return PrinterType.usb;
        case 'bluetooth':
          return PrinterType.bluetooth;
        case 'network':
          return PrinterType.network;
        default:
          return PrinterType.bluetooth;
      }
    }
    
    return PrinterType.bluetooth;
  }

  // CopyWith method for easy state updates
  PrinterModel copyWith({
    int? id,
    String? deviceName,
    String? address,
    String? port,
    String? vendorId,
    String? productId,
    bool? isBle,
    PrinterType? typePrinter,
    bool? state,
  }) {
    return PrinterModel(
      id: id ?? this.id,
      deviceName: deviceName ?? this.deviceName,
      address: address ?? this.address,
      port: port ?? this.port,
      vendorId: vendorId ?? this.vendorId,
      productId: productId ?? this.productId,
      isBle: isBle ?? this.isBle,
      typePrinter: typePrinter ?? this.typePrinter,
      state: state ?? this.state,
    );
  }

  @override
  String toString() {
    return 'PrinterModel(id: $id, deviceName: $deviceName, address: $address, '
        'port: $port, typePrinter: ${typePrinter.name}, isBle: $isBle)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PrinterModel &&
        other.id == id &&
        other.deviceName == deviceName &&
        other.address == address &&
        other.port == port &&
        other.vendorId == vendorId &&
        other.productId == productId &&
        other.typePrinter == typePrinter;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      deviceName,
      address,
      port,
      vendorId,
      productId,
      typePrinter,
    );
  }
}