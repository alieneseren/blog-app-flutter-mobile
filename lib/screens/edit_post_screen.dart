import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../providers/post_provider.dart';
import '../models/post.dart';
import '../utils/constants.dart';

class EditPostScreen extends StatefulWidget {
  final PostDetail post;

  const EditPostScreen({super.key, required this.post});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  final _imagePicker = ImagePicker();

  int? _selectedCategoryId;
  File? _selectedImage;
  Uint8List? _webImage;
  bool _isSubmitting = false;
  bool _removeExistingImage = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.post.title);
    _contentController = TextEditingController(text: widget.post.content);
    _selectedCategoryId = widget.post.categoryId;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategories();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _loadCategories() {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    if (postProvider.categories.isEmpty) {
      postProvider.loadCategories();
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _webImage = bytes;
            _selectedImage = null;
            _removeExistingImage = true;
          });
        } else {
          setState(() {
            _selectedImage = File(image.path);
            _webImage = null;
            _removeExistingImage = true;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Resim seçilemedi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _removeImage() async {
    setState(() {
      _selectedImage = null;
      _webImage = null;
      _removeExistingImage = true;
    });
  }

  Future<String?> _convertImageToBase64() async {
    try {
      if (kIsWeb && _webImage != null) {
        return base64Encode(_webImage!);
      } else if (_selectedImage != null) {
        final bytes = await _selectedImage!.readAsBytes();
        return base64Encode(bytes);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Widget _buildImagePreview() {
    // Yeni resim seçildiyse onu göster
    if (kIsWeb && _webImage != null) {
      return Image.memory(
        _webImage!,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
      );
    } else if (_selectedImage != null) {
      return Image.file(
        _selectedImage!,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
      );
    }
    
    // Mevcut resmi göster (silinmediyse)
    if (!_removeExistingImage && 
        widget.post.imagePath != null && 
        widget.post.imagePath!.isNotEmpty) {
      return Image.network(
  widget.post.getImageUrl(getHostAwareBaseUrl()),
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported, size: 48),
          );
        },
      );
    }
    
    return const SizedBox.shrink();
  }

  bool _hasImage() {
    return _selectedImage != null || 
           _webImage != null || 
           (!_removeExistingImage && 
            widget.post.imagePath != null && 
            widget.post.imagePath!.isNotEmpty);
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen bir kategori seçin'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final imageBase64 = await _convertImageToBase64();
    final postProvider = Provider.of<PostProvider>(context, listen: false);

    // Backend'e güncelleme isteği gönder
    // Not: Backend'de update endpoint'i yoksa eklemek gerekir
    final success = await postProvider.updatePost(
      postId: widget.post.id,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      categoryId: _selectedCategoryId!,
      imageBase64: imageBase64,
      removeImage: _removeExistingImage && imageBase64 == null,
    );

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Blog yazısı güncellendi')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(postProvider.errorMessage ?? 'Blog yazısı güncellenemedi'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blog Yazısını Düzenle'),
        actions: [
          if (_isSubmitting)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _submitPost,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Image Picker
            if (_hasImage())
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildImagePreview(),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton.filled(
                      onPressed: _removeImage,
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              )
            else
              InkWell(
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate, size: 64, color: Colors.grey),
                      const SizedBox(height: 8),
                      Text(
                        'Resim Ekle',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Title Input
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Başlık',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Lütfen bir başlık girin';
                }
                if (value.trim().length < 3) {
                  return 'Başlık en az 3 karakter olmalı';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Category Dropdown
            Consumer<PostProvider>(
              builder: (context, postProvider, child) {
                if (postProvider.categories.isEmpty) {
                  return const CircularProgressIndicator();
                }

                return DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: postProvider.categories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Lütfen bir kategori seçin';
                    }
                    return null;
                  },
                );
              },
            ),

            const SizedBox(height: 16),

            // Content Input
            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: 'İçerik',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 15,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Lütfen içerik girin';
                }
                if (value.trim().length < 10) {
                  return 'İçerik en az 10 karakter olmalı';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
