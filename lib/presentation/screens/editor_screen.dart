import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/editor_viewmodel.dart';

class EditorScreen extends StatelessWidget {
  const EditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EditorViewModel>();
    final image = viewModel.selectedImage;

    return Scaffold(
      appBar: AppBar(title: const Text("Photo Editor")),
      body: Center(
        child: image == null
            ? const Text("Select an image to start editing.")
            : Column(
          children: [
            Expanded(child: Image.file(image)),
            if (viewModel.isProcessing)
              const CircularProgressIndicator(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => viewModel.applyFilter('grayscale'),
                  child: const Text("Grayscale"),
                ),
                ElevatedButton(
                  onPressed: () => viewModel.applyFilter('invert'),
                  child: const Text("Invert"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
