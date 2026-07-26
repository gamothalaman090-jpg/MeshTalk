import 'package:equatable/equatable.dart';

class Peer extends Equatable {
  const Peer({
    required this.deviceId,
    required this.displayName,
    this.rssi,
    required this.lastSeen,
    this.isConnected = false,
  });

  final String deviceId;
  final String displayName;
  final int? rssi;
  final DateTime lastSeen;
  final bool isConnected;

  Peer copyWith({
    String? deviceId,
    String? displayName,
    int? rssi,
    DateTime? lastSeen,
    bool? isConnected,
  }) {
    return Peer(
      deviceId: deviceId ?? this.deviceId,
      displayName: displayName ?? this.displayName,
      rssi: rssi ?? this.rssi,
      lastSeen: lastSeen ?? this.lastSeen,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  @override
  List<Object?> get props => [deviceId, displayName, rssi, lastSeen, isConnected];
}
