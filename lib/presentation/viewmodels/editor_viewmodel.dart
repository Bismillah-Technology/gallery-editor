import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../core/state/ui_state.dart';

class EditorViewModel extends ChangeNotifier {
  UiState<File> _uiState = const Idle();
  UiState<File> get uiState => _uiState;

  /// Original image file (constant reference)
  File? _originalImage;
  File? get originalImage => _originalImage;

  /// Current displayed image (filtered or not)
  File? get selectedImage =>
      _uiState is Success<File> ? (_uiState as Success<File>).data : null;

  /// When user selects an image first time
  void selectImage(File image) {
    _originalImage = image; // store original permanently
    _uiState = Success(image);
    notifyListeners();
  }

  /// Apply selected filter on original image only (not on already filtered)
  Future<void> applyFilter(String filterName) async {
    final baseImage = _originalImage;
    if (baseImage == null) return;

    _uiState = const Loading();
    notifyListeners();

    try {
      final tempDir = await getTemporaryDirectory();

      // ✅ Run heavy work in background isolate
      final filteredFile = await compute(_processFilter, {
        'path': baseImage.path, // always from original
        'filter': filterName,
        'tempPath': tempDir.path,
      });

      _uiState = Success(filteredFile);
    } catch (e) {
      _uiState = Error('Error applying filter: $e');
      debugPrint('Filter error: $e');
    }

    notifyListeners();
  }

  Future<void> saveImage() async {
    final image = selectedImage;
    if (image == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final file =
    File('${dir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await file.writeAsBytes(await image.readAsBytes());
  }
}

/// 🔸 isolate-safe function (no Flutter plugin call inside)
Future<File> _processFilter(Map<String, dynamic> args) async {
  final path = args['path'] as String;
  final filterName = args['filter'] as String;
  final tempPath = args['tempPath'] as String;

  final file = File(path);
  final bytes = await file.readAsBytes();
  img.Image? decoded = img.decodeImage(bytes);
  if (decoded == null) throw Exception("Failed to decode image");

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

  final newFile =
  File('$tempPath/${DateTime.now().millisecondsSinceEpoch}.jpg');
  await newFile.writeAsBytes(img.encodeJpg(decoded));
  return newFile;
}
