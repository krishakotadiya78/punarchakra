import 'package:firebase_auth/firebase_auth.dart'; // 1. Add this import
import 'package:flutter/material.dart';
import 'package:recycle_app/screens/admin/admin_panel_screen.dart';
import 'package:recycle_app/screens/home_screen.dart';
import 'package:recycle_app/widgets/eco_elements.dart';
import 'registration_screen.dart';

// Move controllers inside a StatefulWidget or clear them appropriately
final TextEditingController _emailController = TextEditingController();
final TextEditingController _passwordController = TextEditingController();

class LoginScreen extends StatefulWidget { // 2. Changed to StatefulWidget to handle loading state
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false; // Add loading state

  Future<void> _handleLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter credentials")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 3. Logic: Check for hardcoded Admin first
      if (email == "admin@recycle.com" && password == "admin123") {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => AdminPanelScreen()));
        return;
      }

      // 4. Firebase Auth Login for regular users
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      // Handle errors (e.g., wrong password, user not found)
      String message = "An error occurred";
      if (e.code == 'user-not-found') message = "No user found for that email.";
      else if (e.code == 'wrong-password') message = "Wrong password provided.";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundDecorator(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              const Center(
                child: Icon(Icons.eco_rounded, size: 80, color: Color(0xFF40916C)),
              ),
              const SizedBox(height: 40),
              Text(
                "Welcome Back,",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1B4332),
                ),
              ),
              const Text(
                "Let's Save the Planet 🌍",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              _buildTextField(Icons.email_outlined, "Email", _emailController),
              const SizedBox(height: 20),
              _buildTextField(Icons.lock_outline, "Password", _passwordController, isObscure: true),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // Optional: Add password reset logic here
                  },
                  child: const Text("Forgot Password?",
                      style: TextStyle(color: Color(0xFF2D6A4F))),
                ),
              ),
              const SizedBox(height: 20),

              // 5. Update Button to show loading spinner
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B4332)))
                  : EcoGradientButton(
                text: "Login",
                onPressed: _handleLogin,
              ),

              const SizedBox(height: 30),
              const Center(child: Text("Or continue with", style: TextStyle(color: Colors.grey))),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _socialTile(Icons.g_mobiledata, Colors.red),
                  const SizedBox(width: 20),
                  _socialTile(Icons.apple, Colors.black),
                ],
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegistrationScreen())
                    ),
                    child: const Text("Sign Up", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D6A4F))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(IconData icon, String hint, TextEditingController controller, {bool isObscure = false}) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xFF40916C)),
        hintText: hint,
      ),
    );
  }

  Widget _socialTile(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Icon(icon, size: 30, color: color),
    );
  }
}