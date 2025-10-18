
import 'package:flutter/material.dart';

class BottomToolbar extends StatelessWidget {
  final VoidCallback onCrop;
  final VoidCallback onUndo;
  final VoidCallback onRedo;

  const BottomToolbar({
    super.key,
    required this.onCrop,
    required this.onUndo,
    required this.onRedo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: Colors.black12,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(icon: const Icon(Icons.crop), onPressed: onCrop),
          IconButton(icon: const Icon(Icons.undo), onPressed: onUndo),
          IconButton(icon: const Icon(Icons.redo), onPressed: onRedo),
        ],
      ),
    );
  }
}
