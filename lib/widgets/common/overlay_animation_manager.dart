// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class OverlayAnimationManager {
  OverlayEntry? _overlayEntry;
  final Duration? displayDuration;
  final Duration animationDuration;
  late Animation<Offset> _offsetAnimation;
  late AnimationController _animationController;
  final Widget Function(VoidCallback hide)? builder;

  OverlayAnimationManager({
    required this.builder,
    this.displayDuration,
    this.animationDuration = const Duration(milliseconds: 500),
  });

  void show() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }

    final overlayState = Overlay.of(Get.overlayContext!);

    _animationController = AnimationController(
      vsync: Navigator.of(Get.overlayContext!),
      duration: animationDuration,
    );

    _offsetAnimation =
        Tween<Offset>(
          begin: const Offset(0, -1),
          end: const Offset(0, 0),
        ).animate(
          CurvedAnimation(curve: Curves.easeOut, parent: _animationController),
        );

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top,
        left: 0,
        right: 0,
        child: Material(
          color: Colors.transparent,
          child: SlideTransition(
            position: _offsetAnimation,
            child: FadeTransition(
              opacity: _animationController,
              child: builder!(() => _hide()),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(_overlayEntry!);
    _animationController.forward();

    if (displayDuration != null) {
      Future.delayed(displayDuration!, _hide);
    }
  }

  void _hide() {
    if (_overlayEntry != null) {
      _animationController.reverse().then((_) {
        _overlayEntry?.remove();
        _overlayEntry = null;
      });
    }
  }
}
