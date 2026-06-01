class Lead {
  final String id;
  final String name;
  final String? address;
  final String currentStage;
  final String? clientName;
  final String? clientPhone;
  final String? businessId;
  final bool isActive;
  final DateTime createdAt;

  const Lead({
    required this.id,
    required this.name,
    this.address,
    required this.currentStage,
    this.clientName,
    this.clientPhone,
    this.businessId,
    this.isActive = true,
    required this.createdAt,
  });

  factory Lead.fromJson(Map<String, dynamic> json) => Lead(
        id: json['id'] as String,
        name: json['name'] as String,
        address: json['address'] as String?,
        currentStage:
            (json['current_stage_id'] as String?) ?? 'excavation',
        clientName: json['client_name'] as String?,
        clientPhone: json['client_phone'] as String?,
        businessId: json['business_id'] as String?,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'current_stage_id': currentStage,
        'client_name': clientName,
        'client_phone': clientPhone,
        'business_id': businessId,
      };
}
