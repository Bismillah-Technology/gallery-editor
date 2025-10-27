import 'package:flutter/material.dart';
import 'package:photo_editor/presentation/screens/CameraPreviewScreen.dart';
import 'package:photo_editor/presentation/screens/splash_screen.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'presentation/viewmodels/editor_viewmodel.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EditorViewModel()),
      ],
      child: const PhotoEditorApp(),
    ),
  );
}

class PhotoEditorApp extends StatelessWidget {
  const PhotoEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Photo Editor",
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
