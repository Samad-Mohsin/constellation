
import 'package:network_discovery/network_discovery.dart';

import '../../../network/data/services/network_info_service.dart';

class DeviceDiscoveryService {
  final NetworkInfoService _networkInfoService = NetworkInfoService();

  Future<List<String>> discoverDevices() async {
    final localIp = await _networkInfoService.getWifiIP();

    if (localIp == null || !localIp.contains('.')) {
      throw Exception('Could not determine the phone IP address.');
    }

    final lastDot = localIp.lastIndexOf('.');
    final subnet = localIp.substring(0, lastDot);

    final Set<String> discoveredIps = {};

    final stream = NetworkDiscovery.discoverAllPingableDevices(
      subnet,
    );

    await for (final host in stream) {
      if (host.isActive) {
        discoveredIps.add(host.ip);
      }
    }

    final devices = discoveredIps.toList()..sort();

    return devices;
  }
}
