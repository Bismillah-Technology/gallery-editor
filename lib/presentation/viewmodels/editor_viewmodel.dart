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

    final bytes = await _selectedImage!.readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);

    if (decoded != null) {
      if (filterName == 'grayscale') {
        decoded = img.grayscale(decoded);
      } else if (filterName == 'invert') {
        decoded = img.invert(decoded);
      }

      final dir = await getTemporaryDirectory();
      final newFile = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await newFile.writeAsBytes(img.encodeJpg(decoded));

      _selectedImage = newFile;
    }

    _isProcessing = false;
    notifyListeners();
  }
}
