---
description: Crear formulario de artista para publicar obra de arte desde panel ART_CANDIDATE
---

# Step 20: Formulario de Publicación de Obra de Arte

Este workflow crea la pantalla de formulario para que un artista publique una obra de arte creada a partir de un panel con estado `ART_CANDIDATE`. Incluye captura de foto, confirmación y cambio de estado a `ART_LISTED_FOR_SALE`.

## Prerrequisitos

- [ ] Backend con endpoint `/art/publish` funcionando (step-11)
- [ ] Backend con endpoint `/art/upload-image` funcionando (step-11b)
- [ ] Estado `ART_LISTED_FOR_SALE` agregado al schema
- [ ] Permisos de cámara y galería configurados en la app

---

## Paso 1: Agregar Estado ART_LISTED_FOR_SALE al Modelo

Modificar `lib/models/asset.dart`, agregar al enum:

```dart
enum AssetStatus {
  collected,
  warehouseReceived,
  inspecting,
  inspected,
  readyForReuse,
  refurbishing,
  listedForSale,
  reused,
  recycled,
  artCandidate,
  artMinted,
  artListedForSale,  // NUEVO
}
```

Actualizar el método `_parseStatus`:

```dart
static AssetStatus _parseStatus(String? status) {
  switch (status?.toUpperCase()) {
    case 'COLLECTED':
    case 'IN_TRANSIT':
      return AssetStatus.collected;
    case 'WAREHOUSE_RECEIVED':
      return AssetStatus.warehouseReceived;
    case 'INSPECTING':
      return AssetStatus.inspecting;
    case 'INSPECTED':
      return AssetStatus.inspected;
    case 'READY_FOR_REUSE':
      return AssetStatus.readyForReuse;
    case 'REFURBISHING':
      return AssetStatus.refurbishing;
    case 'LISTED_FOR_SALE':
      return AssetStatus.listedForSale;
    case 'REUSED':
      return AssetStatus.reused;
    case 'RECYCLED':
      return AssetStatus.recycled;
    case 'ART_CANDIDATE':
      return AssetStatus.artCandidate;
    case 'ART_MINTED':
      return AssetStatus.artMinted;
    case 'ART_LISTED_FOR_SALE':
      return AssetStatus.artListedForSale;
    default:
      return AssetStatus.collected;
  }
}
```

Actualizar `statusLabel`:

```dart
String get statusLabel {
  switch (status) {
    // ... casos existentes ...
    case AssetStatus.artListedForSale:
      return 'Arte en Venta';
  }
}
```

---

## Paso 2: Crear Modelo para Publicar Arte

Crear archivo `lib/models/publish_art_dto.dart`:

```dart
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
```

---

## Paso 3: Crear Servicio de Arte

Crear archivo `lib/services/art_service.dart`:

```dart
import 'dart:io';
import 'package:dio/dio.dart';
import '../models/asset.dart';
import '../models/publish_art_dto.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class ArtService extends BaseService {
  static final ArtService _instance = ArtService._internal();
  factory ArtService() => _instance;
  ArtService._internal();

  /// Buscar asset candidato a arte por QR Code
  Future<ApiResponse<Asset?>> findArtCandidateByQrCode(String qrCode) async {
    try {
      final response = await client.get('/art/candidate/$qrCode');
      final data = response.data as Map<String, dynamic>;
      
      if (data['success'] != true) {
        return ApiResponse.error(
          data['message'] as String? ?? 'Panel no es candidato a arte',
          statusCode: 400,
        );
      }
      
      if (data['asset'] == null) {
        return ApiResponse.error('Panel no encontrado', statusCode: 404);
      }
      
      final asset = Asset.fromJson(data['asset'] as Map<String, dynamic>);
      return ApiResponse.success(asset);
    } catch (e) {
      return ApiResponse.error('Error al buscar panel: ${e.toString()}');
    }
  }

  /// Subir imagen de obra de arte a Cloudinary
  /// Retorna la URL de la imagen subida
  Future<ApiResponse<String>> uploadArtImage(File imageFile) async {
    try {
      final fileName = imageFile.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await client.post(
        '/art/upload-image',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      final data = response.data as Map<String, dynamic>;
      
      if (data['success'] == true && data['imageUrl'] != null) {
        return ApiResponse.success(data['imageUrl'] as String);
      } else {
        return ApiResponse.error('Error al subir imagen');
      }
    } catch (e) {
      return ApiResponse.error('Error al subir imagen: ${e.toString()}');
    }
  }

  /// Publicar obra de arte
  Future<ApiResponse<PublishArtResponse>> publishArt(PublishArtDto dto) async {
    try {
      final response = await client.post('/art/publish', data: dto.toJson());
      final data = response.data as Map<String, dynamic>;
      
      final result = PublishArtResponse.fromJson(data);
      
      if (result.success) {
        return ApiResponse.success(result);
      } else {
        return ApiResponse.error(result.message, statusCode: 400);
      }
    } catch (e) {
      return ApiResponse.error('Error al publicar obra: ${e.toString()}');
    }
  }

  /// Obtener todas las obras de arte disponibles
  Future<ApiResponse<List<ArtPieceData>>> getAvailableArt() async {
    return safeCallList(
      () => client.get('/art'),
      (json) => ArtPieceData.fromJson(json),
    );
  }
}
```

---

## Paso 4: Crear Pantalla de Formulario de Arte

Crear archivo `lib/screens/inspector/art_publish_form_screen.dart`:

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/app_theme.dart';
import '../../services/art_service.dart';
import '../../models/publish_art_dto.dart';
import '../../data/mock_users.dart';

class ArtPublishFormScreen extends StatefulWidget {
  final String assetId;
  final String assetQrCode;
  final String? assetBrand;
  final String? assetModel;

  const ArtPublishFormScreen({
    super.key,
    required this.assetId,
    required this.assetQrCode,
    this.assetBrand,
    this.assetModel,
  });

  @override
  State<ArtPublishFormScreen> createState() => _ArtPublishFormScreenState();
}

class _ArtPublishFormScreenState extends State<ArtPublishFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  
  File? _selectedImage;
  String? _uploadedImageUrl;
  bool _isSubmitting = false;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    // Pre-llenar el nombre del artista con el usuario actual
    _artistController.text = MockUsers.currentUser.name;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _isUploadingImage = true;
      });
      
      // Subir imagen a Cloudinary
      await _uploadImageToCloudinary(File(pickedFile.path));
    }
  }

  Future<void> _uploadImageToCloudinary(File imageFile) async {
    final artService = ArtService();
    final response = await artService.uploadArtImage(imageFile);

    if (!mounted) return;

    setState(() => _isUploadingImage = false);

    if (response.success && response.data != null) {
      setState(() {
        _uploadedImageUrl = response.data;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Imagen subida exitosamente'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error ?? 'Error al subir imagen'),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() {
        _selectedImage = null;
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Seleccionar Imagen',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildImageSourceOption(
                    icon: Icons.camera_alt_rounded,
                    label: 'Cámara',
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageSourceOption(
                    icon: Icons.photo_library_rounded,
                    label: 'Galería',
                    color: AppColors.secondary,
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmationDialog() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.warning_amber_rounded, color: AppColors.warning),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Confirmar Publicación',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Estás seguro de publicar esta obra de arte?',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.amber.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Importante',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Al confirmar, esta obra será publicada para venta en el portal web de Rafiqui y no podrás hacer cambios en los detalles.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.amber.shade800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow('Título:', _titleController.text),
            _buildSummaryRow('Autor:', _artistController.text),
            _buildSummaryRow('Precio:', '\$${_priceController.text} MXN'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancelar',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: AppGradients.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
                _submitArt();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Confirmar y Publicar',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitArt() async {
    setState(() => _isSubmitting = true);

    final dto = PublishArtDto(
      assetId: widget.assetId,
      title: _titleController.text.trim(),
      artist: _artistController.text.trim(),
      description: _descriptionController.text.trim(),
      priceMxn: double.parse(_priceController.text),
      imageUrl: _uploadedImageUrl,
      artistId: MockUsers.currentUser.id,
    );

    final artService = ArtService();
    final response = await artService.publishArt(dto);

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (response.success && response.data != null) {
      _showSuccessDialog(response.data!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error ?? 'Error al publicar obra'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showSuccessDialog(PublishArtResponse result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppGradients.successGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '¡Obra Publicada!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              result.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            if (result.blockchainTxHash != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.link, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Blockchain: ${result.blockchainTxHash!.substring(0, 10)}...',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppGradients.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Cerrar dialog
                    Navigator.pop(context); // Volver a pantalla anterior
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Continuar',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Publicar Obra de Arte'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.oxfordBlue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Panel Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppGradients.darkGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.palette_rounded,
                        color: AppColors.secondary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Panel Candidato a Arte',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.assetBrand ?? 'Panel'} ${widget.assetModel ?? ''}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'QR: ${widget.assetQrCode}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Image Section
              Text(
                'Foto de la Obra',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedImage != null 
                          ? AppColors.primary 
                          : Colors.grey.shade300,
                      width: 2,
                      style: _selectedImage != null 
                          ? BorderStyle.solid 
                          : BorderStyle.none,
                    ),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Tomar foto o seleccionar de galería',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // Form Fields
              _buildTextField(
                controller: _titleController,
                label: 'Nombre de la Obra',
                hint: 'Ej: Sol Renacido',
                icon: Icons.title_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es requerido';
                  }
                  if (value.length > 200) {
                    return 'Máximo 200 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _artistController,
                label: 'Autor',
                hint: 'Nombre del artista',
                icon: Icons.person_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El autor es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _descriptionController,
                label: 'Detalle de la Obra',
                hint: 'Describe la obra, materiales utilizados, inspiración...',
                icon: Icons.description_rounded,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La descripción es requerida';
                  }
                  if (value.length > 2000) {
                    return 'Máximo 2000 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _priceController,
                label: 'Precio (MXN)',
                hint: 'Ej: 15000',
                icon: Icons.attach_money_rounded,
                keyboardType: TextInputType.number,
                prefixText: '\$ ',
                suffixText: 'MXN',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El precio es requerido';
                  }
                  final price = double.tryParse(value);
                  if (price == null || price <= 0) {
                    return 'Ingresa un precio válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _showConfirmationDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.publish_rounded, color: Colors.white),
                    label: Text(
                      _isSubmitting ? 'Publicando...' : 'Publicar Obra de Arte',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? prefixText,
    String? suffixText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.oxfordBlue,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.primary),
            prefixText: prefixText,
            suffixText: suffixText,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }
}
```

---

## Paso 5: Modificar Pantalla de Escaneo para Detectar ART_CANDIDATE

Modificar `lib/screens/inspector/inspector_scan_screen.dart`, en el método `_handleQrCode`:

Agregar imports al inicio:
```dart
import 'art_publish_form_screen.dart';
import '../../services/art_service.dart';
```

Modificar el método `_handleQrCode` para agregar la detección de candidatos a arte:

```dart
Future<void> _handleQrCode(String qrCodeRaw) async {
  setState(() => _isScanning = true);
  
  String qrCodeValue;
  
  try {
    final jsonData = json.decode(qrCodeRaw);
    if (jsonData is Map<String, dynamic> && jsonData.containsKey('qrCode')) {
      qrCodeValue = jsonData['qrCode'] as String;
    } else {
      qrCodeValue = qrCodeRaw;
    }
  } catch (e) {
    qrCodeValue = qrCodeRaw;
  }
  
  final artService = ArtService();
  
  // 1. Primero verificar si es candidato a arte
  final artCandidateResponse = await artService.findArtCandidateByQrCode(qrCodeValue);
  
  if (!mounted) return;
  
  if (artCandidateResponse.success && artCandidateResponse.data != null) {
    // Panel es candidato a arte - ir a formulario de publicación
    setState(() => _isScanning = false);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ArtPublishFormScreen(
          assetId: artCandidateResponse.data!.id,
          assetQrCode: artCandidateResponse.data!.qrCode ?? artCandidateResponse.data!.id,
          assetBrand: artCandidateResponse.data!.brand,
          assetModel: artCandidateResponse.data!.model,
        ),
      ),
    );
    return;
  }
  
  // 2. Luego intentar buscar para reacondicionamiento
  final refurbishmentResponse = await inspectionService.findAssetForRefurbishment(qrCodeValue);
  
  if (!mounted) return;
  
  if (refurbishmentResponse.success && refurbishmentResponse.data != null) {
    setState(() => _isScanning = false);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RefurbishmentChecklistScreen(
          assetId: refurbishmentResponse.data!.id,
          assetQrCode: refurbishmentResponse.data!.qrCode ?? refurbishmentResponse.data!.id,
        ),
      ),
    );
    return;
  }
  
  // 3. Si no está listo para reacondicionamiento ni es candidato a arte, intentar para inspección
  final provider = context.read<InspectorProvider>();
  final success = await provider.findAssetByQrCode(qrCodeValue);
  
  if (!mounted) return;

  setState(() => _isScanning = false);

  if (success) {
    Navigator.pushNamed(context, '/inspector/inspect');
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.error ?? 'Panel no encontrado o no disponible'),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
```

---

## Paso 6: Agregar Dependencia de Image Picker

Verificar que `image_picker` esté en `pubspec.yaml`:

```yaml
dependencies:
  # ... otras dependencias
  image_picker: ^1.0.4
```

Ejecutar:
```bash
flutter pub get
```

---

## Verificación

### Flujo de prueba

1. Ejecutar `flutter run`
2. Escanear un panel con estado `ART_CANDIDATE`
3. Verificar que se abre el formulario de publicación de arte
4. Llenar los campos:
   - Nombre de la obra: "Sol Renacido"
   - Autor: (pre-llenado con usuario actual)
   - Detalle: "Escultura creada a partir de un panel solar reciclado..."
   - Precio: 15000
5. Tomar o seleccionar una foto
6. Presionar "Publicar Obra de Arte"
7. Verificar popup de confirmación con advertencia
8. Confirmar publicación
9. Verificar diálogo de éxito con hash de blockchain
10. Verificar en BD: `status: "ART_LISTED_FOR_SALE"`
11. Verificar que la obra aparece en el portal web

### Validaciones a probar

- Campos vacíos muestran error
- Precio inválido (letras, negativo) muestra error
- Sin imagen permite publicar (opcional)
- Cancelar en confirmación no publica

---

## Resumen de Archivos

| Archivo | Descripción |
|---------|-------------|
| `lib/models/asset.dart` | Agregar `artListedForSale` al enum |
| `lib/models/publish_art_dto.dart` | DTOs para publicar arte |
| `lib/services/art_service.dart` | **NUEVO** - Servicio de arte con subida a Cloudinary |
| `lib/screens/inspector/art_publish_form_screen.dart` | Pantalla de formulario |
| `lib/screens/inspector/inspector_scan_screen.dart` | Detectar ART_CANDIDATE |

---

## Flujo de Subida de Imagen

```
1. Usuario toma foto o selecciona de galería
2. App llama a ArtService.uploadArtImage(File)
3. ArtService envía POST multipart/form-data a /art/upload-image
4. Backend sube imagen a Cloudinary (carpeta Art_Gallery)
5. Backend retorna { success: true, imageUrl: "https://res.cloudinary.com/..." }
6. App guarda la URL en _uploadedImageUrl
7. Al publicar, la URL se envía en el DTO
8. Backend guarda solo la URL en la BD (campo imageUrl de ArtPiece)
```
