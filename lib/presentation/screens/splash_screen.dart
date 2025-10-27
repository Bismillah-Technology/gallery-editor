import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:photo_editor/presentation/widgets/get_started_widget.dart';
import 'package:photo_editor/presentation/widgets/splash_text_widget.dart';

import '../../core/constants/assets_paths.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showButton = false;

  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 5), () {
      setState(() {
        _showButton = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            Expanded(flex: 1, child: Container()),
            Expanded(
              flex: 3,
              child: Container(
                child: Lottie.asset(AssetsPaths.splashAnimation),
              ),
            ),
            Expanded(flex: 2, child: SplashTextWidget()),
            Expanded(
              flex: 3,
              child: Center(
                child: _showButton ? GetStartedWidget() : Container(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
