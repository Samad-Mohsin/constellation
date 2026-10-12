
import 'dart:async';
import 'dart:isolate';

import 'package:dart_ping/dart_ping.dart';

@pragma('vm:entry-point')
void deviceScanWorker(SendPort mainSendPort) async {
  final commands = ReceivePort();
  mainSendPort.send(commands.sendPort);

  await for (final message in commands) {
    if (message is! Map) continue;

    final subnet = message['subnet'] as String;
    final localIp = message['localIp'] as String;

    const maxConcurrentPings = 254;
    const timeout = Duration(seconds: 1);

    var completed = 0;
    final total = 254;
    final devices = <String>[];

    try {
      for (var start = 1; start <= 254; start += maxConcurrentPings) {
        final end = (start + maxConcurrentPings - 1).clamp(1, 254);
        final batch = <Future<void>>[];

        for (var hostId = start; hostId <= end; hostId++) {
          final ip = '$subnet.$hostId';
          if (ip == localIp) {
            completed++;
            continue;
          }

          batch.add(_pingHost(ip, timeout).then((active) {
            if (active) devices.add(ip);
            completed++;
          }));
        }

        await Future.wait(batch);

        mainSendPort.send({
          'type': 'progress',
          'completed': completed,
          'total': total,
        });
      }

      devices.sort();
      mainSendPort.send({
        'type': 'done',
        'devices': devices,
      });
    } catch (error) {
      mainSendPort.send({
        'type': 'error',
        'message': error.toString(),
      });
    }
  }
}

Future<bool> _pingHost(String ip, Duration timeout) async {
  try {
    await for (final event in Ping(
      ip,
      count: 1,
      timeout: timeout.inSeconds,
    ).stream) {
      if (event is PingResponse) return true;
      if (event is PingError) return false;
    }
  } catch (_) {
    return false;
  }

  return false;
}
