class NfcTagModel {
  final String tagId;
  final DateTime scannedAt;
  final String? linkedPanelId;

  NfcTagModel({
    required this.tagId,
    required this.scannedAt,
    this.linkedPanelId,
  });

  Map<String, dynamic> toJson() => {
    'tagId': tagId,
    'scannedAt': scannedAt.toIso8601String(),
    'linkedPanelId': linkedPanelId,
  };

  factory NfcTagModel.fromJson(Map<String, dynamic> json) => NfcTagModel(
    tagId: json['tagId'] as String,
    scannedAt: DateTime.parse(json['scannedAt'] as String),
    linkedPanelId: json['linkedPanelId'] as String?,
  );

  @override
  String toString() => 'NfcTag(id: $tagId, scanned: $scannedAt)';
}
