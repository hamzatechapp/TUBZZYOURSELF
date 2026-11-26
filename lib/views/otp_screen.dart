import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart'; // Agar aapne pinput use kiya hai
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myduck/services/api_services.dart';
class OTPScreen extends StatefulWidget {
  final String email;
  const OTPScreen({Key? key, required this.email}) : super(key: key);

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  bool _isLoading = false;

  // OTP ka design (Theme)
  final defaultPinTheme = PinTheme(
    width: 50,
    height: 55,
    textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.grey.shade300),
      color: Colors.white,
    ),
  );

  // 2. OTP Verify karne wali API Call


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)),
      body: SingleChildScrollView( // <--- Ye line add karein
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            children: [
              const Icon(Icons.mark_email_read_rounded, size: 80, color: Color(0xFFFFB800)),
              const SizedBox(height: 20),
              Text("Verification Code", style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("Code is sent on register email${widget.email} ", textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.grey)),
              const SizedBox(height: 40),

              Pinput(
                length: 6,
                defaultPinTheme: defaultPinTheme,
                onCompleted: (pin) async {
                  // Aapka verifyOTP wala logic yahan rahega
                  print("OTP Entered: $pin");
                  bool isSuccess = await ApiService().verifyOTP(widget.email, pin);

                  if (isSuccess) {
                    Navigator.pop(context, true);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Incorrect otp!")),
                    );
                  }
                },
              ),

              const SizedBox(height: 40),
              // Loading indicator ka dhyan rakhein
              _isLoading
                  ? const CircularProgressIndicator(color: Color(0xFFFFB800))
                  : TextButton(
                onPressed: () { /* Resend logic */ },
                child: const Text("RETRY CODE", style: TextStyle(color: Color(0xFFFFB800))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}