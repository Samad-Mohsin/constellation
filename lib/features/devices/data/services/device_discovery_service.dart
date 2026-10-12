
import 'dart:async';
import 'dart:isolate';

import '../../../network/data/services/network_info_service.dart';
import 'device_scan_worker.dart';

class DeviceDiscoveryService {
  final NetworkInfoService _networkInfoService = NetworkInfoService();

  Future<List<String>> discoverDevices({
    int concurrency = 254,
    void Function(int completed, int total)? onProgress,
    void Function(String ip)? onDevice,
  }) async {
    final localIp = await _networkInfoService.getWifiIP();

    if (localIp == null || !localIp.contains('.')) {
      throw Exception('Could not determine the phone IP address.');
    }

    final lastDot = localIp.lastIndexOf('.');
    final subnet = localIp.substring(0, lastDot);

    onDevice?.call(localIp);
    
    final receivePort = ReceivePort();
    final completer = Completer<List<String>>();
    Isolate? worker;

    receivePort.listen((message) {
      if (message is SendPort) {
        message.send({
          'subnet': subnet,
          'localIp': localIp,
          'concurrency': concurrency.clamp(1, 254),
        });
        return;
      }

      if (message is! Map) return;

      switch (message['type']) {
        case 'progress':
          onProgress?.call(
            message['completed'] as int,
            message['total'] as int,
          );
          break;

        case 'device':
          onDevice?.call(message['ip'] as String);
          break;

        case 'done':
          if (!completer.isCompleted) {
            completer.complete(
              List<String>.from(message['devices'] as List),
            );
          }
          receivePort.close();
          worker?.kill(priority: Isolate.immediate);
          break;

        case 'error':
          if (!completer.isCompleted) {
            completer.completeError(
              Exception(message['message'] ?? 'Network scan failed.'),
            );
          }
          receivePort.close();
          worker?.kill(priority: Isolate.immediate);
          break;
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
