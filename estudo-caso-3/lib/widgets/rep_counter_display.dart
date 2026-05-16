import 'package:flutter/material.dart';

class RepCounterDisplay extends StatefulWidget {
  final int currentRep;
  final int targetRep;
  final Color accentColor;

  const RepCounterDisplay({
    super.key,
    required this.currentRep,
    required this.targetRep,
    this.accentColor = const Color(0xFF6C63FF),
  });

  @override
  State<RepCounterDisplay> createState() => _RepCounterDisplayState();
}

class _RepCounterDisplayState extends State<RepCounterDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  int _previousRep = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(RepCounterDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentRep != _previousRep && widget.currentRep > 0) {
      _controller.forward(from: 0);
      _previousRep = widget.currentRep;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _scaleAnimation,
          child: Text(
            '${widget.currentRep}',
            style: TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w900,
              color: widget.accentColor,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'de ${widget.targetRep}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }
}
