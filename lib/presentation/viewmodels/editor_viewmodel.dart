import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class EditorViewModel extends ChangeNotifier {
  File? _selectedImage;
  File? get selectedImage => _selectedImage;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  void selectImage(File image) {
    _selectedImage = image;
    notifyListeners();
  }

  Future<void> applyFilter(String filterName) async {
    if (_selectedImage == null) return;

    _isProcessing = true;
    notifyListeners();

    try {
      final bytes = await _selectedImage!.readAsBytes();
      img.Image? decoded = img.decodeImage(bytes);

      if (decoded != null) {
        switch (filterName) {
          case 'grayscale':
            decoded = img.grayscale(decoded);
            break;
          case 'invert':
            decoded = img.invert(decoded);
            break;
          case 'sepia':
            decoded = img.sepia(decoded);
            break;
          case 'brightness':
            decoded = img.adjustColor(decoded, brightness: 0.2);
            break;
          case 'contrast':
            decoded = img.adjustColor(decoded, contrast: 1.5);
            break;
          case 'blur':
            decoded = img.gaussianBlur(decoded, radius: 5);
            break;
          case 'gamma':
            decoded = img.adjustColor(decoded, gamma: 1.2);
            break;
          case 'emboss':
            decoded = img.emboss(decoded);
            break;
          case 'sobel':
            decoded = img.sobel(decoded);
            break;
          case 'saturation':
            decoded = img.adjustColor(decoded, saturation: 1.5);
            break;
        }

        final dir = await getTemporaryDirectory();
        final newFile = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
        await newFile.writeAsBytes(img.encodeJpg(decoded));
        _selectedImage = newFile;
      }
    } catch (e) {
      debugPrint('Error applying filter: $e');
    }

    _isProcessing = false;
    notifyListeners();
  }

  Future<void> saveImage() async {
    if (_selectedImage == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await file.writeAsBytes(await _selectedImage!.readAsBytes());
  }
}




