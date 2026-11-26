import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:myduck/views/signin_screen.dart';
import '../models/accessory_model.dart';
import '../models/background_model.dart';
import '../models/outfit_model.dart';

import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';





  class ApiService {
  // ... purani GET APIs (fetchOutfits etc.) yahan hongi

  final String baseUrl = 'https://tubbzyourself.com';

  Future<List<Outfitsmodel>> fetchOutfits() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/outfits')).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((json) => Outfitsmodel.fromJson(json)).toList();
      }
    } catch (e) {
      print("fetchOutfits error: $e");
    }
    return [];
  }

  Future<List<Accessories>> fetchAccessories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/accessories')).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((json) => Accessories.fromJson(json)).toList();
      }
    } catch (e) {
      print("fetchAccessories error: $e");
    }
    return [];
  }

  Future<List<Background>> fetchBackgrounds() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/backgrounds')).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((json) => Background.fromJson(json)).toList();
      }
    } catch (e) {
      print("fetchBackgrounds error: $e");
    }
    return [];
  }



  Future<String?> generateTubbz({
    required File imageFile,
    required Outfitsmodel selectedOutfit,
    required Background selectedBackground,
    required List<Accessories> selectedAccessories,
    required String duckName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Exact Web Endpoint
      var url = Uri.parse('$baseUrl/api/tubbz/generate-tubbz');
      var request = http.MultipartRequest('POST', url);

      // Header mein Token lazmi hai
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // 1. Source Image bhej rahe hain
      request.files.add(await http.MultipartFile.fromPath(
        'sourceImage',
        imageFile.path,
        contentType: MediaType('image', 'png'),
      ));

      // 2. Objects ko Stringify kar ke bhej rahe hain (Web logic)
      request.fields['duckName'] = duckName;
      request.fields['outfit'] = jsonEncode(selectedOutfit.toJson());
      request.fields['background'] = jsonEncode(selectedBackground.toJson());

      // Accessories hamesha List/Array mein jati hain
      request.fields['accessories'] = jsonEncode(
        selectedAccessories.map((e) => e.toJson()).toList(),
      );

      var streamedResponse = await request.send().timeout(const Duration(minutes: 5));
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true) {
          // Backend se base64 string ya image URL jo bhi aa raha hai
          return data['image'];
        }
      }
      print("Backend Error: ${response.body}");
      return null;
    } catch (e) {
      print("Exception: $e");
      return null;
    }
  }
  // Signup Function Exa
// Function jo API hit karega
    Future<void> registerUser( BuildContext context,String name, String email, String password) async {
      // 1. Endpoint URL (Jo aapke paas hai)
      final url = Uri.parse('$baseUrl/api/user/register');

      try {
        // 2. API Request bhejna (POST method)
        final response = await http.post(
          url,
          body: {
            'name': name,
            'email': email,
            'password': password,
          },
        );

        // 3. Response check karna
        if (response.statusCode == 200 || response.statusCode == 201) {
          // Agar account ban gaya
          print("Success: Account Created!");
          // Agle page (Sign-in) par bhejna
      //    Navigator.pushReplacementNamed(context, '/signin');

        } else {
          // Agar koi error aaya (e.g. Email already exists)
          print("Error: ${response.body}");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Sign-up Failed: ${response.body}")),
          );
        }
      } catch (e) {
        // Agar internet nahi hai ya server down hai
        print("Exception: $e");
      }
    }

    Future<bool> loginUser(BuildContext context, String email, String password) async {
      final url = Uri.parse('$baseUrl/api/user/login');

      try {
        final response = await http.post(
          url,
          body: {
            'email': email,
            'password': password,
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          // 1. Poora response decode kiya
          final Map<String, dynamic> responseData = jsonDecode(response.body);

          // 2. Token nikala (Directly responseData se)
          String token = responseData['token'];

          // 3. User details nikali (Jo 'user' object ke andar hain)
          String userEmail = responseData['user']['email'];
          String userId = responseData['user']['_id'];

          // 4. SharedPreferences mein save karein
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);
          await prefs.setString('user_email', userEmail);
          await prefs.setString('user_id', userId);

          print("Login Success! Token: $token");
          return true;
        } else {
          print("Login Error: ${response.body}");
          return false;
        }
      } catch (e) {
        print("Exception: $e");
        return false;
      }
    }
    Future<dynamic> sendOtpApi() async {
      final prefs = await SharedPreferences.getInstance();
      String? savedEmail = prefs.getString('user_email');

      if (savedEmail == null || savedEmail.isEmpty) {
        return {'success': false, 'message': 'Email not found in memory'};
      }

      final url = Uri.parse('https://tubbzyourself.com/api/auth/check-and-send-otp');

      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': savedEmail}),
        );

        // Backend ka poora response parse karein
        final Map<String, dynamic> data = jsonDecode(response.body);

        // Debugging
        print("API Response: $data");

        return data; // Ab ye poora Map return karega: {"success": true, "isAlreadyVerified": true}
      } catch (e) {
        print("Exception: $e");
        return {'success': false, 'message': 'Network error'};
      }
    }
    Future<bool> verifyOTP(String email, String pin) async {
      final url = Uri.parse('$baseUrl/api/auth/verify-otp');
      final prefs = await SharedPreferences.getInstance();

      // 1. Pehle check karein memory mein kya hai
      String? token = prefs.getString('auth_token');
      String? userId = prefs.getString('user_id');

      // YE WALA HISSA CONSOLE MEIN NAZAR AANA CHAHIYE
      print("******************************************");
      print("CHECKING SHARED PREFERENCES:");
      print("TOKEN: $token");
      print("USER_ID: $userId");
      print("OTP ENTERED: $pin");
      print("******************************************");

      if (userId == null || token == null) {
        print("ERROR: unknown user first of fall register your account.");
        return false;
      }

      try {
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'userId': userId,
            'code': pin,
          }),
        );

        // 2. Server ne kya jawab diya wo yahan print hoga
        print("SERVER RESPONSE STATUS: ${response.statusCode}");
        print("SERVER RESPONSE BODY: ${response.body}");

        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData['success'] == true;

      } catch (e) {
        print("EXCEPTION: $e");
        return false;
      }
    }
  }
