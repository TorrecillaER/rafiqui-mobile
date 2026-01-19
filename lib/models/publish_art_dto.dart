class PublishArtDto {
  final String assetId;
  final String title;
  final String artist;
  final String description;
  final double priceMxn;
  final String? imageUrl;
  final String? artistId;

  PublishArtDto({
    required this.assetId,
    required this.title,
    required this.artist,
    required this.description,
    required this.priceMxn,
    this.imageUrl,
    this.artistId,
  });

  Map<String, dynamic> toJson() {
    return {
      'assetId': assetId,
      'title': title,
      'artist': artist,
      'description': description,
      'priceMxn': priceMxn,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (artistId != null) 'artistId': artistId,
    };
  }
}

class PublishArtResponse {
  final bool success;
  final String message;
  final ArtPieceData? artPiece;
  final String? blockchainTxHash;

  PublishArtResponse({
    required this.success,
    required this.message,
    this.artPiece,
    this.blockchainTxHash,
  });

  factory PublishArtResponse.fromJson(Map<String, dynamic> json) {
    return PublishArtResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      artPiece: json['artPiece'] != null
          ? ArtPieceData.fromJson(json['artPiece'] as Map<String, dynamic>)
          : null,
      blockchainTxHash: json['blockchainTxHash'] as String?,
    );
  }
}

class ArtPieceData {
  final String id;
  final String title;
  final String artist;
  final String description;
  final double price;
  final String currency;
  final String? imageUrl;
  final String sourceAssetId;
  final DateTime createdAt;

  ArtPieceData({
    required this.id,
    required this.title,
    required this.artist,
    required this.description,
    required this.price,
    required this.currency,
    this.imageUrl,
    required this.sourceAssetId,
    required this.createdAt,
  });

  factory ArtPieceData.fromJson(Map<String, dynamic> json) {
    return ArtPieceData(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String,
      imageUrl: json['imageUrl'] as String?,
      sourceAssetId: json['sourceAssetId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
