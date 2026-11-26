import 'package:flutter/material.dart';
import 'package:myduck/views/signin_screen.dart';
import 'package:myduck/services/api_services.dart';
import 'package:google_fonts/google_fonts.dart';
class SignUPScreen extends StatefulWidget {
  const SignUPScreen({super.key});

  @override
  State<SignUPScreen> createState() => _SignUPScreenState();
}

class _SignUPScreenState extends State<SignUPScreen> {

  TextEditingController namecontoller = TextEditingController();
  TextEditingController passwordcontoller = TextEditingController();
  TextEditingController emailcontoller = TextEditingController();
bool isloading = false;




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0084FF), // Bright Blue Background
      body: Column(
        children: [
          const SizedBox(height: 60),

          // 1. Sticker Section (Header)

          Center(
            child: Image.asset(
              'assets/images/steaker.jpeg', // Aapka sticker file name
              width: MediaQuery.of(context).size.width * 0.7,
            ),
          ),

          const SizedBox(height: 30),

          // 2. White Card Section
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
                child: Column(
                    children: [
                      const SizedBox(height: 40),

                      // Center Duck Icon (Middle Image)
                      Image.asset(
                        'assets/images/onlyduck.png',
                        height: 150,
                      ),

                      const SizedBox(height: 20),
                      const Text(
                        "SignUP",
                        style: TextStyle(
                          fontSize: 22,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 30),
                      _buildInputField(hint: "NAME",controller: namecontoller),
                      const SizedBox(height: 15),

                      // Email Field
                      _buildInputField(hint: "peter@gmail.com",controller: emailcontoller),
                      const SizedBox(height: 15),

                      // Password Field
                      _buildInputField(hint: ".........", isPass: true,controller: passwordcontoller),

                      const SizedBox(height: 40),

                      // Sign In Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed:   isloading ? null : ()  async{

                            setState(() {
                              isloading = false;
                            });
                          await   ApiService().registerUser(
                              context,
                              namecontoller.text.trim(),
                              emailcontoller.text.trim(),
                              passwordcontoller.text.trim(),);
                            // 3. Loading Khatam
                            setState(() { isloading = false; });
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>SignInScreen()));
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A3FF),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),child: isloading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white, // Gole ka rang
                            strokeWidth: 2,      // Gole ki motai
                          ),
                        )
                            : const Text(
                          "Sign Up",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                        ),

                        ),
                      ),
                      const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      // Agar aap Login screen se Signup par aaye thay, toh sirf pop karein
                      Navigator.pop(context);

                      // Agar direct jana hai toh pushReplacement use karein:
                      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SignInScreen()));
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10), // Click area thoda bada karne ke liye
                      child: Text.rich(
                        TextSpan(
                          text: "Already have an account? ",
                          style: GoogleFonts.poppins( // Professional fonts use karein
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: 'Sign In',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFFFB800), // App ki theme ka primary color
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                      ,
                    ]),
              ),


            ),
          ),
        ],
      ),
    );
  }

  // Same to Same Input Field Style
  Widget _buildInputField({required String hint, bool isPass = false,required  TextEditingController controller}) {
    return TextField(
      controller: controller,
      obscureText: isPass,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: const Color(0xFFE8F0FE), // Light blue-ish grey background
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}