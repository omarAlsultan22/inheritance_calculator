import 'dart:async';
import 'package:flutter/animation.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/models/data_model.dart';
import '../../../../constants/numbers/calculation_constants.dart';
import 'package:men/constants/numbers/person_count_constants.dart';


class DisplayAnimationManager {
  final TickerProvider _vsync;
  final List<ItemModel>? _heirsData;
  late Timer _timer;
  late AnimationController _textController, _lineController;
  late Animation<double> animation;
  double fullAngle = CalculationConstants.zero;
  final double _secondsToComplete = CalculationConstants.five;
  List<int> degrees = [];
  List<bool> showLines = [];
  List<Animation<double>> animations = [];
  List<Timer> _lineTimers = [];
  VoidCallback? onUpdate;   // ← عام الآن

  static const _fullAngleValue = 360.0;
  static const _milliseconds = 1000 ~/ 60;
  static const _variableValue = PersonCountConstants.zero;

  DisplayAnimationManager({
    required TickerProvider vsync,
    required List<ItemModel>? heirsData
  })
      : _vsync = vsync,
        _heirsData = heirsData {
    _initDegreesAndShowLines();
  }

  void _initDegreesAndShowLines() {
    if (_heirsData == null || _heirsData.isEmpty) return;
    for (var i = _variableValue; i < _heirsData.length; i++) {
      degrees.add(_variableValue);
      showLines.add(false);
    }
  }

  void initializeAnimations() {
    _initTextAnimation();
    _initDonutChartAnimation();
    _initLineAnimation();
    _textController.forward();
    Future.delayed(const Duration(seconds: PersonCountConstants.tow), () {
      _startAllLineTimers();
      _lineController.forward();
    });
  }

  void _initTextAnimation() {
    _textController = AnimationController(
      duration: const Duration(seconds: PersonCountConstants.one),
      vsync: _vsync,
    );
    animation = Tween(begin: CalculationConstants.twoHundred,
        end: -CalculationConstants.twenty).animate(_textController)
      ..addListener(() {
        onUpdate?.call();
      });
  }

  void _initDonutChartAnimation() {
    _timer =
        Timer.periodic(const Duration(milliseconds: _milliseconds), (timer) {
          fullAngle += _fullAngleValue / (_secondsToComplete * _milliseconds);
          if (fullAngle >= _fullAngleValue) {
            fullAngle = _fullAngleValue;
            timer.cancel();
          }
          onUpdate?.call();
        });
  }

  void _initLineAnimation() {
    _lineController = AnimationController(
      duration: const Duration(seconds: PersonCountConstants.three),
      vsync: _vsync,
    );

    if (_heirsData == null || _heirsData.isEmpty) return;

    for (var item in _heirsData) {
      animations.add(
        Tween<double>(
            begin: CalculationConstants.zero, end: item.amount * 300)
            .animate(
          CurvedAnimation(
            parent: _lineController,
            curve: Curves.easeInOut,
          ),
        ),
      );
    }

    _lineController.addListener(() {
      onUpdate?.call();
    });
  }

  void _startAllLineTimers() {
    for (var timer in _lineTimers) {
      timer.cancel();
    }
    _lineTimers.clear();

    if (_heirsData == null || _heirsData.isEmpty) return;

    for (int i = _variableValue; i < _heirsData.length; i++) {
      _startLineTimer(i);
    }
  }

  void _startLineTimer(int index) {
    final targetValue = (_heirsData![index].amount *
        CalculationConstants.oneHundred).toInt();
    final duration = const Duration(seconds: 1);
    final steps = targetValue;
    final stepDuration = duration ~/ steps;

    showLines[index] = true;

    int currentStep = _variableValue;

    final timer = Timer.periodic(stepDuration, (timer) {
      if (currentStep < steps) {
        degrees[index] =
        ((currentStep + PersonCountConstants.one) * targetValue ~/ steps);
        currentStep++;
        onUpdate?.call();
      } else {
        degrees[index] = targetValue;
        timer.cancel();
        _lineTimers.remove(timer);
        onUpdate?.call();
      }
    });

    _lineTimers.add(timer);
  }

  void dispose() {
    _timer.cancel();
    for (var timer in _lineTimers) {
      timer.cancel();
    }
    _lineTimers.clear();
    _textController.dispose();
    _lineController.dispose();
    onUpdate = null;
  }
}