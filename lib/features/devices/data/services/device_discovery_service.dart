
import 'dart:async';
import 'dart:isolate';

import '../../../network/data/services/network_info_service.dart';
import 'device_scan_worker.dart';

class DeviceDiscoveryService {
  final NetworkInfoService _networkInfoService = NetworkInfoService();

  Future<List<String>> discoverDevices() async {
    final localIp = await _networkInfoService.getWifiIP();

    if (localIp == null || !localIp.contains('.')) {
      throw Exception('Could not determine the phone IP address.');
    }

    final lastDot = localIp.lastIndexOf('.');
    final subnet = localIp.substring(0, lastDot);

    final receivePort = ReceivePort();
    Isolate? worker;
    SendPort? workerSendPort;

    final completer = Completer<List<String>>();

    receivePort.listen((message) {
      if (message is SendPort) {
        workerSendPort = message;
        workerSendPort!.send({
          'subnet': subnet,
          'localIp': localIp,
        });
        return;
      }

      if (message is Map && message['type'] == 'done') {
        final devices = List<String>.from(message['devices'] as List);
        if (!completer.isCompleted) completer.complete(devices);
        receivePort.close();
        worker?.kill(priority: Isolate.immediate);
      } else if (message is Map && message['type'] == 'error') {
        if (!completer.isCompleted) {
          completer.completeError(
            Exception(message['message'] ?? 'Network scan failed.'),
          );
        }
        receivePort.close();
        worker?.kill(priority: Isolate.immediate);
      }
    });

    try {
      worker = await Isolate.spawn<SendPort>(
        deviceScanWorker,
        receivePort.sendPort,
        debugName: 'ConstellationDeviceScanner',
      );

      return await completer.future;
    } catch (_) {
      receivePort.close();
      worker?.kill(priority: Isolate.immediate);
      rethrow;
    }
  }
}
