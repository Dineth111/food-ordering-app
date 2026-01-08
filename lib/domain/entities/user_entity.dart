class UserEntity {
  final String id;
  final String email;
  final String? name;

  UserEntity({
    required this.id,
    required this.email,
    this.name,
  });

  UserEntity copyWith({
    String? id,
    String? email,
    String? name,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
    );
  }
}

