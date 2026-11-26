import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/accessory_model.dart';
import '../models/background_model.dart';
import '../models/outfit_model.dart';
import '../viewmodels/processing_viewmodel.dart';
import 'result_screen.dart';

class ProcessingScreen extends StatelessWidget {
  final File imageFile;
  // UPDATED: Ab String nahi, Models pass honge jo CustomizeScreen se aa rahe hain
  final Outfitsmodel selectedOutfit;
  final Background selectedBackground;
  final Accessories selectedAccessory;
  final String userName;

  const ProcessingScreen({
    super.key,
    required this.imageFile,
    required this.selectedOutfit,
    required this.selectedBackground,
    required this.selectedAccessory,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    // Provider yahan initialize ho raha hai
    return ChangeNotifierProvider(
      create: (_) => ProcessingViewModel(),
      child: _ProcessingScreenContent(
        imageFile: imageFile,
        outfit: selectedOutfit,
        bg: selectedBackground,
        acc: selectedAccessory,
        uName: userName,
      ),
    );
  }
}

class _ProcessingScreenContent extends StatefulWidget {
  final File imageFile;
  final Outfitsmodel outfit;
  final Background bg;
  final Accessories acc;
  final String uName;

  const _ProcessingScreenContent({
    required this.imageFile,
    required this.outfit,
    required this.bg,
    required this.acc,
    required this.uName,
  });

  @override
  State<_ProcessingScreenContent> createState() => _ProcessingScreenContentState();
}

class _ProcessingScreenContentState extends State<_ProcessingScreenContent> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    // Bouncing animation logic
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _bounce = Tween<double>(begin: 0, end: -15).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // API Call: Pass the FULL OBJECTS to the ViewModel
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProcessingViewModel>().startDuckProcessing(
        imageFile: widget.imageFile,
        outfit: widget.outfit,
        background: widget.bg,
        accessory: widget.acc,
        duckName: widget.uName,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProcessingViewModel>();

    // NAVIGATION LOGIC: Jab API complete ho jaye
    if (vm.isApiComplete && vm.apiResultUrl != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              generatedImageUrl: vm.apiResultUrl!, // Base64 or URL
              imageFile: widget.imageFile,
              userName: widget.uName,
              selectedStyle: widget.outfit.name ?? "Custom",
            ),
          ),
        );
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Bouncing Duck Animation
              AnimatedBuilder(
                animation: _bounce,
                builder: (context, child) => Transform.translate(offset: Offset(0, _bounce.value), child: child),
                child: Image.asset(
                  'assets/images/onlyduck.png',
                  width: 100,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.waves, size: 100, color: Colors.orange),
                ),
              ),
              const SizedBox(height: 30),
              Text('Duckifying...', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              // Progress Bar synced with ViewModel
              LinearProgressIndicator(
                value: vm.progress,
                backgroundColor: Colors.grey[200],
                color: Colors.orange,
                minHeight: 8,
              ),
              const SizedBox(height: 10),
              Text("${(vm.progress * 100).toInt()}% Complete", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),

              const SizedBox(height: 30),
              _buildSteps(vm),

              // Error Display
              if (vm.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    vm.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSteps(ProcessingViewModel vm) {
    return Column(
      children: vm.steps.map((step) {
        // Step logic: Green if completed, Grey if pending
        bool isDone = step['completed'] == true;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: Icon(
            isDone ? Icons.check_circle : Icons.circle_outlined,
            color: isDone ? Colors.green : Colors.grey,
            size: 24,
          ),
          title: Text(
            step['title'],
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDone ? Colors.black : Colors.grey,
              fontWeight: isDone ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        );
      }).toList(),
    );
  }
}