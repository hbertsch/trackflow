class AppUser {
  const AppUser({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  AppUser copyWith({
    String? id,
    String? name,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}
