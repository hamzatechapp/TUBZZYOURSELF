import 'package:flutter/material.dart';
import 'package:myduck/services/api_services.dart';
import 'package:myduck/views/main_screen.dart';
import 'package:myduck/views/signup_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController passwordcontoller = TextEditingController(text: "123456");
  final TextEditingController emailcontoller = TextEditingController(text: "peter@gmail.com");
  bool isloading = false;

  // Controller ko dispose karna zaroori hai memory leak se bachne ke liye
  @override
  void dispose() {
    passwordcontoller.dispose();
    emailcontoller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0084FF),
      body: Column(
        children: [
          const SizedBox(height: 60),
          Center(
            child: Image.asset(
              'assets/images/steaker.jpeg',
              width: MediaQuery.of(context).size.width * 0.7,
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(children: [
                  const SizedBox(height: 40),
                  Image.asset(
                    'assets/images/onlyduck.png',
                    height: 150,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Login",
                    style: TextStyle(fontSize: 22, color: Colors.black87),
                  ),
                  const SizedBox(height: 30),
                  _buildInputField(hint: "peter@gmail.com", controller: emailcontoller),
                  const SizedBox(height: 15),
                  _buildInputField(hint: ".........", isPass: true, controller: passwordcontoller),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: isloading
                          ? null
                          : () async {
                        setState(() => isloading = true);

                        final email = emailcontoller.text.trim();

                        // API hit kiye baghair direct session save karein aur dashboard kholein
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('auth_token', 'mock_token_demo_123');
                        await prefs.setString('user_email', email.isNotEmpty ? email : 'peter@gmail.com');
                        await prefs.setString('user_id', 'mock_user_id');

                        if (!mounted) return;
                        setState(() => isloading = false);

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const MainScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00A3FF),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: isloading
                          ? const SizedBox(
                        height: 25,
                        width: 25,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                          : const Text("Sign In", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUPScreen()),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12), // Clickable area behtar karne ke liye
                      child: Text.rich(
                        TextSpan(
                          text: "Don't have an account? ",
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF64748B), // Modern Slate Grey
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                          children: [
                            TextSpan(
                              text: 'Sign Up',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFFFB800), // Aapki app ka Gold/Yellow color
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                // optional: decoration: TextDecoration.underline, // Agar mazeed link wala look dena ho
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(height: 20), // Extra space for scrolling
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({required String hint, bool isPass = false, required TextEditingController controller}) {
    return TextField(
      controller: controller,
      obscureText: isPass,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: const Color(0xFFE8F0FE),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}