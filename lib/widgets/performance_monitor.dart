import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class PerformanceMonitor extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const PerformanceMonitor({
    Key? key,
    required this.child,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<PerformanceMonitor> createState() => _PerformanceMonitorState();
}

class _PerformanceMonitorState extends State<PerformanceMonitor>
    with WidgetsBindingObserver {
  int _frameCount = 0;
  int _lastFrameTime = 0;
  double _averageFrameTime = 0;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.enabled) {
      _startMonitoring();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isVisible = state == AppLifecycleState.resumed;
  }

  void _startMonitoring() {
    SchedulerBinding.instance.addPersistentFrameCallback((timeStamp) {
      if (!_isVisible || !widget.enabled) return;

      final currentTime = timeStamp.inMicroseconds;
      if (_lastFrameTime > 0) {
        final frameTime = currentTime - _lastFrameTime;
        _frameCount++;
        
        // Calculate moving average
        _averageFrameTime = (_averageFrameTime * (_frameCount - 1) + frameTime) / _frameCount;
        
        // Log performance every 60 frames
        if (_frameCount % 60 == 0) {
          final fps = 1000000 / _averageFrameTime;
          print('Performance: ${fps.toStringAsFixed(1)} FPS (${(_averageFrameTime / 1000).toStringAsFixed(1)}ms avg)');
        }
      }
      _lastFrameTime = currentTime;
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
} 