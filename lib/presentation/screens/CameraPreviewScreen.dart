import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/editor_viewmodel.dart';
import 'editor_screen.dart';

class CameraPreviewScreen extends StatefulWidget {
  const CameraPreviewScreen({super.key});

  @override
  State<CameraPreviewScreen> createState() => _CameraPreviewScreenState();
}

class _CameraPreviewScreenState extends State<CameraPreviewScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  int _selectedCamera = 0;
  FlashMode _flashMode = FlashMode.auto;
  int _timerSeconds = 0;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    _controller = CameraController(
      _cameras![_selectedCamera],
      ResolutionPreset.high,
      enableAudio: false,
    );
    await _controller!.initialize();
    await _controller!.setFlashMode(_flashMode);
    if (mounted) setState(() {});
  }

  Future<void> _switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    _selectedCamera = (_selectedCamera + 1) % _cameras!.length;
    await _controller?.dispose();
    _controller = null;
    setState(() {});
    await _initCamera();
  }

  Future<void> _changeFlashMode() async {
    if (_controller == null) return;

    FlashMode nextMode;
    if (_flashMode == FlashMode.auto) {
      nextMode = FlashMode.always;
    } else if (_flashMode == FlashMode.always) {
      nextMode = FlashMode.off;
    } else {
      nextMode = FlashMode.auto;
    }

    setState(() => _flashMode = nextMode);
    await _controller!.setFlashMode(nextMode);
  }

  Future<void> _takePicture() async {
    if (!_controller!.value.isInitialized || _isCapturing) return;

    setState(() => _isCapturing = true);

    if (_timerSeconds > 0) {
      for (int i = _timerSeconds; i > 0; i--) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Capturing in $i seconds..."),
            duration: const Duration(seconds: 1),
          ),
        );
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    try {
      final image = await _controller!.takePicture();
      if (!mounted) return;

      final vm = context.read<EditorViewModel>();
      vm.selectImage(File(image.path));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EditorScreen()),
      );
    } catch (e) {
      debugPrint('Error taking picture: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to capture image')),
      );
    } finally {
      setState(() => _isCapturing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildGlassButton(IconData icon, VoidCallback onTap) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: Container(
        color: Colors.white.withOpacity(0.1),
        child: IconButton(
          icon: Icon(icon, color: Colors.white, size: 28),
          onPressed: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: CameraPreview(_controller!)),

          // Top buttons (flash, switch, timer)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildGlassButton(
                    _flashMode == FlashMode.auto
                        ? Icons.flash_auto
                        : _flashMode == FlashMode.always
                        ? Icons.flash_on
                        : Icons.flash_off,
                    _changeFlashMode,
                  ),
                  _buildGlassButton(Icons.cameraswitch, _switchCamera),
                  PopupMenuButton<int>(
                    icon: const Icon(Icons.timer, color: Colors.white, size: 28),
                    color: Colors.black87,
                    onSelected: (value) {
                      setState(() => _timerSeconds = value);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 0, child: Text("Timer Off")),
                      const PopupMenuItem(value: 3, child: Text("3 Seconds")),
                      const PopupMenuItem(value: 5, child: Text("5 Seconds")),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Capture button
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: GestureDetector(
                onTap: _isCapturing ? null : _takePicture,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    color: _isCapturing
                        ? Colors.amber.withOpacity(0.3)
                        : Colors.transparent,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
