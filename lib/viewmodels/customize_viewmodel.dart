import 'dart:io';
import 'package:flutter/material.dart';
import '../models/outfit_model.dart';
import '../models/accessory_model.dart';
import '../models/background_model.dart';
import '../services/api_services.dart';

class CustomizeViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Data Lists
  List<Outfitsmodel> _outfits = [];
  List<Accessories> _accessories = [];
  List<Background> _backgrounds = [];

  // Loading States
  bool _isLoading = false;
  bool _isGenerating = false;
  String? _errorMessage;

  // --- SELECTION STATES (Ab Strings nahi, Poore Objects honge) ---
  Outfitsmodel? _selectedOutfit;
  Background? _selectedBackground;
  Accessories? _selectedAccessory;
  int _selectedTab = 0;

  // Getters
  List<Outfitsmodel> get outfits => _outfits;
  List<Accessories> get accessories => _accessories;
  List<Background> get backgrounds => _backgrounds;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  String? get errorMessage => _errorMessage;

  // Getters for selected objects
  Outfitsmodel? get selectedOutfit => _selectedOutfit;
  Background? get selectedBackground => _selectedBackground;
  Accessories? get selectedAccessory => _selectedAccessory;
  int get selectedTab => _selectedTab;

  // --- Actions ---

  Future<void> fetchAllData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Teeno APIs ko ek saath call kar rahe hain
      final results = await Future.wait([
        _apiService.fetchOutfits(),
        _apiService.fetchAccessories(),
        _apiService.fetchBackgrounds(),
      ]);

      _outfits = results[0] as List<Outfitsmodel>;
      _accessories = results[1] as List<Accessories>;
      _backgrounds = results[2] as List<Background>;

      // Default selections (Pehla item select kar lo agar list khali nahi hai)
      if (_outfits.isNotEmpty) _selectedOutfit = _outfits[0];
      if (_backgrounds.isNotEmpty) _selectedBackground = _backgrounds[0];
      if (_accessories.isNotEmpty) _selectedAccessory = _accessories[0];

    } catch (e) {
      _errorMessage = "Data load karne mein masla hua: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- POST API: Duck Generate (With Complete Objects) ---
  Future<String?> generateMyTubbz(File imageFile, String duckName) async {
    // Basic check
    if (_selectedOutfit == null || _selectedBackground == null || _selectedAccessory == null) {
      _errorMessage = "Please select all options first!";
      notifyListeners();
      return null;
    }

    _isGenerating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Ab hum ApiService ko poore objects bhej rahe hain
      final String? base64Result = await _apiService.generateTubbz(
        imageFile: imageFile,
        selectedOutfit: _selectedOutfit!,
        selectedBackground: _selectedBackground!,
        selectedAccessories: [_selectedAccessory!], // Backend List mangta hai
        duckName: duckName,
      );

      return base64Result;
    } catch (e) {
      _errorMessage = "Generation fail ho gayi: $e";
      return null;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // Selection methods (Ab Objects accept karenge)
  void setSelectedOutfit(Outfitsmodel outfit) {
    _selectedOutfit = outfit;
    notifyListeners();
  }

  void setSelectedBackground(Background background) {
    _selectedBackground = background;
    notifyListeners();
  }

  void setSelectedAccessory(Accessories accessory) {
    _selectedAccessory = accessory;
    notifyListeners();
  }

  void setSelectedTab(int tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  void resetSelections() {
    if (_outfits.isNotEmpty) _selectedOutfit = _outfits[0];
    if (_backgrounds.isNotEmpty) _selectedBackground = _backgrounds[0];
    if (_accessories.isNotEmpty) _selectedAccessory = _accessories[0];
    _selectedTab = 0;
    notifyListeners();
  }
}