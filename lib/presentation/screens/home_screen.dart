import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../viewmodels/editor_viewmodel.dart';
import 'editor_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<EditorViewModel>();

    Future<void> pickImage() async {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.single.path != null) {
        vm.selectImage(File(result.files.single.path!));
        Navigator.push(context, MaterialPageRoute(builder: (_) => const EditorScreen()));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Photo Editor")),
      body: Center(
        child: ElevatedButton(
          onPressed: pickImage,
          child: const Text("Select Image"),
        ),
      ),
    );
  }
}
