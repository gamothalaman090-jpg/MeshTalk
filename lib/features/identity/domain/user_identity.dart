import 'package:equatable/equatable.dart';

class UserIdentity extends Equatable {
  const UserIdentity({
    required this.deviceId,
    required this.displayName,
    required this.createdAt,
  });

  final String deviceId;
  final String displayName;
  final DateTime createdAt;

  UserIdentity copyWith({
    String? deviceId,
    String? displayName,
    DateTime? createdAt,
  }) {
    return UserIdentity(
      deviceId: deviceId ?? this.deviceId,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'displayName': displayName,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserIdentity.fromJson(Map<String, dynamic> json) => UserIdentity(
        deviceId: json['deviceId'] as String,
        displayName: json['displayName'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [deviceId, displayName, createdAt];
}
