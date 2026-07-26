import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'permissions_notifier.g.dart';

class PermissionsState {
  const PermissionsState({
    required this.bluetoothGranted,
    required this.locationGranted,
    required this.nearbyGranted,
  });

  final bool bluetoothGranted;
  final bool locationGranted;
  final bool nearbyGranted;

  bool get allGranted => bluetoothGranted && locationGranted && nearbyGranted;
}

@riverpod
class PermissionsNotifier extends _$PermissionsNotifier {
  @override
  Future<PermissionsState> build() async {
    return _checkStatus();
  }

  Future<PermissionsState> _checkStatus() async {
    final btScan = await Permission.bluetoothScan.status;
    final btConnect = await Permission.bluetoothConnect.status;
    final btAdvertise = await Permission.bluetoothAdvertise.status;
    final location = await Permission.locationWhenInUse.status;
    final nearby = await Permission.nearbyWifiDevices.status;

    final btOk = btScan.isGranted && btConnect.isGranted && btAdvertise.isGranted;
    return PermissionsState(
      bluetoothGranted: btOk,
      locationGranted: location.isGranted,
      nearbyGranted: nearby.isGranted,
    );
  }

  Future<void> requestAll() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.bluetoothAdvertise,
        Permission.locationWhenInUse,
        Permission.nearbyWifiDevices,
      ].request();

      return _checkStatus();
    });
  }
}
