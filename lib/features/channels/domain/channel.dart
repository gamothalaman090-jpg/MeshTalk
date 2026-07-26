import 'package:equatable/equatable.dart';

class Channel extends Equatable {
  const Channel({
    required this.id,
    required this.name,
    required this.passphrase,
    required this.colorValue,
    required this.createdAt,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String passphrase;
  final int colorValue;
  final DateTime createdAt;
  final bool isDefault;

  Channel copyWith({
    String? id,
    String? name,
    String? passphrase,
    int? colorValue,
    DateTime? createdAt,
    bool? isDefault,
  }) {
    return Channel(
      id: id ?? this.id,
      name: name ?? this.name,
      passphrase: passphrase ?? this.passphrase,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt ?? this.createdAt,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [id, name, passphrase, colorValue, createdAt, isDefault];
}
