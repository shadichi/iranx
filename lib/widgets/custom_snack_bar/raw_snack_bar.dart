// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../res/enum/custom_snackbar_position.dart';

class RawSnackBar extends StatefulWidget {
  final Widget child;
  final Duration animationDuration;
  final Duration snackbarDuration;
  final Curve? animationCurve;
  final bool autoDismiss;
  final CustomSnackbarPosition snackbarPosition;
  final Function() getScaleFactor;
  final Function() getPosition;
  final Function() onRemove;

  const RawSnackBar({
    super.key,
    required this.child,
    required this.animationDuration,
    required this.snackbarPosition,
    required this.snackbarDuration,
    required this.onRemove,
    this.autoDismiss = true,
    required this.getScaleFactor,
    required this.getPosition,
    this.animationCurve,
  });

  @override
  State<RawSnackBar> createState() => RawSnackBarState();
}

class RawSnackBarState extends State<RawSnackBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideInAnimation;
  late Animation<Offset> _slideOutAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  bool _isExiting = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    // Slide-in animation
    _slideInAnimation =
        Tween<Offset>(
          begin: Offset(
            0,
            widget.snackbarPosition == CustomSnackbarPosition.bottom ? 2 : -2,
          ),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: widget.animationCurve ?? Curves.elasticOut,
          ),
        );

    // Slide-out animation
    _slideOutAnimation =
        Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-1, 0), // Slide to the left
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: widget.animationCurve ?? Curves.easeInOut,
          ),
        );

    // Fade animation
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: widget.animationCurve ?? Curves.easeInOut,
      ),
    );

    // Scale animation
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.bounceOut));

    // Start the animation
    _controller.forward();

    // Auto-dismiss after the snackbar duration
    if (widget.autoDismiss) {
      Future.delayed(widget.snackbarDuration, () {
        if (mounted) {
          _isExiting = true;
          _controller.reverse().then((_) => widget.onRemove());
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: widget.animationDuration,
      curve: Curves.easeOutBack,
      top: widget.snackbarPosition == CustomSnackbarPosition.top
          ? widget.getPosition() + MediaQuery.of(context).viewInsets.top + 70
          : null,
      bottom: widget.snackbarPosition == CustomSnackbarPosition.bottom
          ? widget.getPosition() + MediaQuery.of(context).viewInsets.bottom + 70
          : null,
      left: 0,
      right: 0,
      child: Material(
        color: Colors.transparent,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: SlideTransition(
            position: _isExiting ? _slideOutAnimation : _slideInAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Dismissible(
                key: UniqueKey(),
                onDismissed: (direction) {
                  widget.onRemove();
                },
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
