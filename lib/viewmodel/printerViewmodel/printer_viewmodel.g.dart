// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'printer_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PrinterViewmodel)
const printerViewmodelProvider = PrinterViewmodelProvider._();

final class PrinterViewmodelProvider
    extends $NotifierProvider<PrinterViewmodel, PrinterState> {
  const PrinterViewmodelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'printerViewmodelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$printerViewmodelHash();

  @$internal
  @override
  PrinterViewmodel create() => PrinterViewmodel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrinterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrinterState>(value),
    );
  }
}

String _$printerViewmodelHash() => r'39bd210274ffa8a0dec6fdbf11cb4b9374a6adb3';

abstract class _$PrinterViewmodel extends $Notifier<PrinterState> {
  PrinterState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<PrinterState, PrinterState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PrinterState, PrinterState>,
              PrinterState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
