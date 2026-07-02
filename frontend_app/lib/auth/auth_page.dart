import 'dart:ui'; // Penting untuk efek blur
import 'package:flutter/material.dart';
import 'package:flutter_application_1/auth/login_page.dart';
import 'package:flutter_application_1/auth/register_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Gradient (Sama dengan LoginPage)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              ),
            ),
          ),

          // 2. Lingkaran Dekoratif Background
          Positioned(
            top: -50,
            right: -50,
            child: _buildCircle(200, Colors.white.withOpacity(0.1)),
          ),
          Positioned(
            bottom: -80,
            left: -30,
            child: _buildCircle(250, Colors.white.withOpacity(0.05)),
          ),

          // 3. Konten Utama
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                
                // Area Halaman (Login / Register)
                // Kita biarkan LoginPage/RegisterPage yang menangani Glassmorphism-nya
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    child: isLogin 
                      ? const LoginPage(key: ValueKey('login')) 
                      : const RegisterPage(key: ValueKey('register')),
                  ),
                ),

                // 4. Toggle Button di Bagian Bawah
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 25),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isLogin ? "Don't have an account? " : "Already have an account? ",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 15,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            isLogin = !isLogin;
                          });
                        },
                        child: Text(
                          isLogin ? "Register Now" : "Login Here",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper untuk lingkaran dekorasi
  Widget _buildCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}