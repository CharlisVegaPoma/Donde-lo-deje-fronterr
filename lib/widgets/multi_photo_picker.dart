// lib/widgets/multi_photo_picker.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class MultiPhotoPicker extends StatefulWidget {
  final List<Map<String, dynamic>>
  existingPhotos; // [{id, photoUrl, isPrimary}]
  final Function(List<String> newBase64Photos) onPhotosAdded;
  final Function(int photoId)? onPhotoDeleted;
  final Function(int photoId)? onSetPrimary;

  const MultiPhotoPicker({
    super.key,
    this.existingPhotos = const [],
    required this.onPhotosAdded,
    this.onPhotoDeleted,
    this.onSetPrimary,
  });

  @override
  State<MultiPhotoPicker> createState() => _MultiPhotoPickerState();
}

class _MultiPhotoPickerState extends State<MultiPhotoPicker> {
  final ImagePicker _picker = ImagePicker();
  final List<String> _newPhotosBase64 = [];

  String _getFullUrl(String photoUrl) {
    final serverUrl = ApiService.baseUrl.replaceAll('/api', '');
    return '$serverUrl$photoUrl';
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);

        setState(() {
          _newPhotosBase64.add(base64String);
        });

        widget.onPhotosAdded(_newPhotosBase64);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar imagen: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeNewPhoto(int index) {
    setState(() {
      _newPhotosBase64.removeAt(index);
    });
    widget.onPhotosAdded(_newPhotosBase64);
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Elegir de galería'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPhotoOptions(int photoId, bool isPrimary) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            if (!isPrimary && widget.onSetPrimary != null)
              ListTile(
                leading: const Icon(Icons.star, color: Colors.amber),
                title: const Text('Marcar como principal'),
                onTap: () {
                  Navigator.pop(context);
                  widget.onSetPrimary!(photoId);
                },
              ),
            if (widget.onPhotoDeleted != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Eliminar foto'),
                onTap: () {
                  Navigator.pop(context);
                  widget.onPhotoDeleted!(photoId);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPhotos = widget.existingPhotos.length + _newPhotosBase64.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (totalPhotos > 0) ...[
          Text(
            'Fotos ($totalPhotos)',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                // Fotos existentes del servidor
                ...widget.existingPhotos.map((photo) {
                  final isPrimary = photo['isPrimary'] == true;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _showPhotoOptions(photo['id'], isPrimary),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              _getFullUrl(photo['photoUrl']),
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 120,
                                height: 120,
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image),
                              ),
                            ),
                          ),
                          if (isPrimary)
                            Positioned(
                              top: 4,
                              left: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Principal',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),

                // Fotos nuevas (base64)
                ...List.generate(_newPhotosBase64.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            base64Decode(_newPhotosBase64[index]),
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeNewPhoto(index),
                            child: const CircleAvatar(
                              backgroundColor: Colors.red,
                              radius: 12,
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Nueva',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Botón agregar foto
        OutlinedButton.icon(
          onPressed: _showPickerOptions,
          icon: const Icon(Icons.add_a_photo, color: Colors.blue),
          label: Text(
            totalPhotos > 0 ? 'Agregar otra foto' : 'Agregar foto',
            style: const TextStyle(color: Colors.blue),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(color: Colors.blue.withValues(alpha: 0.5)),
          ),
        ),
      ],
    );
  }
}
