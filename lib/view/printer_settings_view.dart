import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pos_printer_platform_image_3/flutter_pos_printer_platform_image_3.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printer_v2/viewmodel/printerViewmodel/printer_viewmodel.dart';

class PrinterSettingsView extends ConsumerStatefulWidget {
  const PrinterSettingsView({super.key});

  @override
  ConsumerState<PrinterSettingsView> createState() =>
      _PrinterSettingsViewState();
}

class _PrinterSettingsViewState extends ConsumerState<PrinterSettingsView> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    _ipController.dispose();
    _portController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final printerViewmodel = ref.read(printerViewmodelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Printer Settings')),
      body: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Consumer(
            builder: (context, ref, child) {
              final state = ref.watch(printerViewmodelProvider);
              final isPrinterEnabled = state.isPrinterEnabled;
              final selectedPrinter = state.selectedPrinter;
              final isConnected = state.isConnected;
              final defaultPrinterType = state.defaultPrinterType;
              final isBle = state.isBle;
              final reconnect = state.reconnect;
              final devices = state.devices;
              return Column(
                children: [
                  Card(
                    child: SwitchListTile(
                      value: isPrinterEnabled,
                      title: Text("Printer"),
                      onChanged: (value) {
                        printerViewmodel.togglePrinter(value);
                      },
                    ),
                  ),
                  if (isPrinterEnabled) ...[
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: selectedPrinter == null || isConnected
                                ? null
                                : () {
                                    printerViewmodel.connectDevice();
                                  },
                            child: const Text(
                              "Connect",
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: selectedPrinter == null || !isConnected
                                ? null
                                : () {
                                    printerViewmodel.disConnectPrinter(
                                      selectedPrinter.typePrinter,
                                    );
                                  },
                            child: const Text(
                              "Disconnect",
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                    DropdownButtonFormField<PrinterType>(
                      initialValue: defaultPrinterType,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.print, size: 24),
                        labelText: "Printer Device Type",
                        labelStyle: TextStyle(fontSize: 18.0),
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                      ),
                      items: <DropdownMenuItem<PrinterType>>[
                        if (Platform.isAndroid || Platform.isIOS)
                          const DropdownMenuItem(
                            value: PrinterType.bluetooth,
                            child: Text("bluetooth"),
                          ),
                        if (Platform.isAndroid || Platform.isWindows)
                          const DropdownMenuItem(
                            value: PrinterType.usb,
                            child: Text("usb"),
                          ),
                        const DropdownMenuItem(
                          value: PrinterType.network,
                          child: Text("Wifi"),
                        ),
                      ],
                      onChanged: (PrinterType? value) {
                        if (value != null) {
                          printerViewmodel.setPrintertype(value);
                        }
                      },
                    ),
                    Visibility(
                      visible:
                          defaultPrinterType == PrinterType.bluetooth &&
                          Platform.isAndroid,
                      child: SwitchListTile.adaptive(
                        contentPadding: const EdgeInsets.only(
                          bottom: 20.0,
                          left: 20,
                        ),
                        title: const Text(
                          "This device supports ble (low energy)",
                          textAlign: TextAlign.start,
                          style: TextStyle(fontSize: 19.0),
                        ),
                        value: isBle,
                        onChanged: (bool? value) {
                          printerViewmodel.setBluetoothSetup(value ?? false);
                        },
                      ),
                    ),
                    Visibility(
                      visible:
                          defaultPrinterType == PrinterType.bluetooth &&
                          Platform.isAndroid,
                      child: SwitchListTile.adaptive(
                        contentPadding: const EdgeInsets.only(
                          bottom: 20.0,
                          left: 20,
                        ),
                        title: const Text(
                          "reconnect",
                          textAlign: TextAlign.start,
                          style: TextStyle(fontSize: 19.0),
                        ),
                        value: reconnect,
                        onChanged: (bool? value) {
                          printerViewmodel.changeReconnect(value ?? false);
                        },
                      ),
                    ),
                    Column(
                      children: devices
                          .map(
                            (device) => ListTile(
                              title: Text('${device.deviceName}'),
                              subtitle:
                                  Platform.isAndroid &&
                                      defaultPrinterType == PrinterType.usb
                                  ? null
                                  : Visibility(
                                      visible: !Platform.isWindows,
                                      child: Text("${device.address}"),
                                    ),
                              onTap: () {
                                printerViewmodel.selectDevice(device);
                              },
                              leading:
                                  selectedPrinter != null &&
                                      ((device.typePrinter == PrinterType.usb &&
                                                  Platform.isWindows
                                              ? device.deviceName ==
                                                    selectedPrinter.deviceName
                                              : device.vendorId != null &&
                                                    selectedPrinter.vendorId ==
                                                        device.vendorId) ||
                                          (device.address != null &&
                                              selectedPrinter.address ==
                                                  device.address))
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : null,
                              trailing: OutlinedButton(
                                onPressed:
                                    selectedPrinter == null ||
                                        device.deviceName !=
                                            selectedPrinter.deviceName
                                    ? null
                                    : () async {
                                        await printerViewmodel
                                            .printReceiveTest();
                                      },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 2,
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    "Print test",
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    Visibility(
                      visible:
                          defaultPrinterType == PrinterType.network &&
                          Platform.isWindows,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: TextFormField(
                          controller: _ipController,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            label: Text("Ip Address"),
                            prefixIcon: Icon(Icons.wifi, size: 24),
                          ),
                          onChanged: printerViewmodel.setIpAddress,
                        ),
                      ),
                    ),
                    Visibility(
                      visible:
                          defaultPrinterType == PrinterType.network &&
                          Platform.isWindows,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: TextFormField(
                          controller: _portController,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            label: Text("Port"),
                            prefixIcon: Icon(Icons.numbers_outlined, size: 24),
                          ),
                          onChanged: printerViewmodel.setPort,
                        ),
                      ),
                    ),
                    Visibility(
                      visible:
                          defaultPrinterType == PrinterType.network &&
                          Platform.isWindows,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: OutlinedButton(
                          onPressed: () async {
                            if (_ipController.text.isNotEmpty) {
                              printerViewmodel.setIpAddress(_ipController.text);
                            }
                            await printerViewmodel.printReceiveTest();
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 50,
                            ),
                            child: Text(
                              "Print test ticket",
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
