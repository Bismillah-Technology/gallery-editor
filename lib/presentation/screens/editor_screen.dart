import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/ui_state.dart';
import '../../core/utils/filters_list.dart';
import '../viewmodels/editor_viewmodel.dart';
import '../widgets/filter_button.dart';
import '../widgets/filter_button.dart';

class EditorScreen extends StatelessWidget {
  const EditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EditorViewModel>();
    final uiState = viewModel.uiState;

    Widget content;
    if (uiState is Loading<File>) {
      content = const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    } else if (uiState is Success<File>) {
      content = Image.file(uiState.data, fit: BoxFit.contain);
    } else if (uiState is Error<File>) {
      content = Center(
        child: Text(uiState.message, style: const TextStyle(color: Colors.red)),
      );
    } else {
      content = const Center(
        child: Text("Select an image to start editing.",
            style: TextStyle(color: Colors.white70)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade900,
        title: const Text("Advanced Photo Editor", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_alt_rounded, color: Colors.white),
            onPressed: uiState is Loading<File>
                ? null
                : () async {
              await viewModel.saveImage();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text("Image saved successfully!")),
              );
            },
          )
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: content),
          if (uiState is Loading<File>)
            Container(
              color: Colors.black38,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
      bottomNavigationBar: uiState is Success<File>
          ? Container(
        height: 120,
        color: Colors.grey.shade900,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          itemCount: filtersList.length,
          itemBuilder: (context, index) {
            final filter = filtersList[index];
            return FilterButton(
              label: filter['label']!,
              onTap: () => viewModel.applyFilter(filter['name']!),
              isLoading: uiState is Loading<File>,
            );
          },
        ),
      )
          : null,
    );
  }
}
