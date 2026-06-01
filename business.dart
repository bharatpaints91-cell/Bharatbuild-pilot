class Business {
  final String id;
  final String name;
  final DateTime createdAt;

  const Business({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory Business.fromJson(Map<String, dynamic> json) => Business(
        id: json['id'] as String,
        name: json['name'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {'name': name};
}
