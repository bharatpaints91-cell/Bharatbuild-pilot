class SiteUpdate {
  final String id;
  final String leadId;
  final String createdBy;
  final String updateType;
  final String? contentText;
  final String? mediaUrl;
  final bool isVisibleToClient;
  final DateTime createdAt;

  const SiteUpdate({
    required this.id,
    required this.leadId,
    required this.createdBy,
    required this.updateType,
    this.contentText,
    this.mediaUrl,
    this.isVisibleToClient = true,
    required this.createdAt,
  });

  factory SiteUpdate.fromJson(Map<String, dynamic> json) => SiteUpdate(
        id: (json['id'] as String?) ?? '',
        leadId: (json['lead_id'] as String?) ?? '',
        createdBy: (json['created_by'] as String?) ?? '',
        updateType: (json['update_type'] as String?) ?? 'text',
        contentText: json['content_text'] as String?,
        mediaUrl: json['media_url'] as String?,
        isVisibleToClient: (json['is_visible_to_client'] as bool?) ?? true,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'lead_id': leadId,
        'created_by': createdBy,
        'update_type': updateType,
        'content_text': contentText,
        'media_url': mediaUrl,
        'is_visible_to_client': isVisibleToClient,
      };
}
