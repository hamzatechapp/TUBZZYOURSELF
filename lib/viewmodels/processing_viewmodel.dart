import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/accessory_model.dart';
import '../models/background_model.dart';
import '../models/outfit_model.dart';
import '../services/api_services.dart';

class ProcessingViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  double _progress = 0.0;
  int _currentStep = 0;
  bool _isApiComplete = false;
  String? _apiResultUrl;
  String? _errorMessage;
  Timer? _progressTimer;

  final List<Map<String, dynamic>> _steps = [
    {'title': 'Analyzing facial features', 'completed': false},
    {'title': 'Converting to duck', 'completed': false},
    {'title': 'Applying costume theme', 'completed': false},
    {'title': 'Adding TUBBZ styling', 'completed': false},
    {'title': 'Final polishing', 'completed': false},
  ];

  // Getters
  double get progress => _progress;
  int get currentStep => _currentStep;
  bool get isApiComplete => _isApiComplete;
  String? get apiResultUrl => _apiResultUrl;
  String? get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get steps => _steps;

  // --- UPDATED METHOD: Ab hum objects mangwa rahe hain ---
  void startDuckProcessing({
    required File imageFile,
    required Outfitsmodel outfit,        // String ki jagah Model
    required Background background,       // String ki jagah Model
    required Accessories accessory,       // String ki jagah Model
    required String duckName,
  }) async {
    _resetStates();
    _startTimer();

    try {
      // API call with complete objects
      final result = await _apiService.generateTubbz(
        imageFile: imageFile,
        selectedOutfit: outfit,
        selectedBackground: background,
        selectedAccessories: [accessory], // List format mein bhej rahe hain
        duckName: duckName,
      );

      if (result != null) {
        _apiResultUrl = result;
        _finishProgress();
      } else {
        _errorMessage = "Server error: No image data received.";
        _stopTimer();
      }
    } catch (e) {
      _errorMessage = "Connection error: $e";
      _stopTimer();
    }
  }

  void _startTimer() {
    _progressTimer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      if (_progress < 0.90) { // 90% tak timer chalega, baqi API complete hone par
        _progress += 0.03;
        _updateStepsLogic();
        notifyListeners();
      }
    });
  }

  void _stopTimer() {
    _progressTimer?.cancel();
    notifyListeners();
  }

  void _finishProgress() {
    _progress = 1.0;
    for (var step in _steps) {
      step['completed'] = true;
    }
    _isApiComplete = true;
    _progressTimer?.cancel();
    notifyListeners();
  }

  void _updateStepsLogic() {
    // Current step progress ke hisab se calculate karein
    _currentStep = (_progress * _steps.length).floor().clamp(0, _steps.length - 1);
    for (int i = 0; i < _steps.length; i++) {
      _steps[i]['completed'] = i <= _currentStep;
    }
  }

  void _resetStates() {
    _progress = 0.0;
    _currentStep = 0;
    _isApiComplete = false;
    _errorMessage = null;
    _apiResultUrl = null;
    for (var step in _steps) {
      step['completed'] = false;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }
}