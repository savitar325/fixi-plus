import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_card.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import 'signup_page.dart';
import 'home/accueil.dart';
import 'complete_profile_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isLoadingGoogle = false;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final result = await _apiService.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        if (mounted) {
          if (result['success']) {
            // Store the token
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('token', result['token']);

            // Navigate to Accueil page
            await Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const AccueilPage(),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message']),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Une erreur est survenue'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoadingGoogle = true;
    });
    try {
      print('Attempting Google Sign-In...');
      // Ensure the user is signed out from Google before attempting to sign in
      await _googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        print('Google Sign-In cancelled by user.');
        setState(() {
          _isLoadingGoogle = false;
        });
        return;
      }

      // Store the photo URL
      final storage = const FlutterSecureStorage();
      if (googleUser.photoUrl != null) {
        print('Storing Google photo URL: ${googleUser.photoUrl}');
        await storage.write(
            key: 'google_photo_url', value: googleUser.photoUrl);
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Call your backend API with the Google access token
      final apiResult =
          await _apiService.signInWithGoogle(googleAuth.accessToken ?? '');

      if (!mounted) return;

      if (apiResult['status'] == 'success') {
        // Store the token
        await storage.write(key: 'token', value: apiResult['token']);

        // Check if profile completion is needed
        if (apiResult['needs_profile_completion'] == true) {
          // Navigate to profile completion page
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => CompleteProfilePage(
                userName: apiResult['user'].name ?? '',
                previousRoute: '/login',
              ),
            ),
            (route) => false,
          );
        } else {
          // Navigate to home page
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const AccueilPage()),
            (route) => false,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiResult['error'] ??
                'Une erreur est survenue lors de la connexion Google'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error during Google sign-in: $e');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Une erreur est survenue lors de la connexion Google'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingGoogle = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isVerySmallScreen
                ? 16
                : isSmallScreen
                    ? 20
                    : 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                SizedBox(
                  width: isVerySmallScreen
                      ? 100
                      : isSmallScreen
                          ? 120
                          : 150,
                  height: isVerySmallScreen
                      ? 50
                      : isSmallScreen
                          ? 60
                          : 80,
                  child: Image.asset(
                    'assets/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(
                    height: isVerySmallScreen
                        ? 16
                        : isSmallScreen
                            ? 24
                            : 32),

                // Welcome Text
                Text(
                  'Bienvenue sur FIXI',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: isVerySmallScreen
                            ? 20
                            : isSmallScreen
                                ? 22
                                : 24, // Adjust headline size
                      ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: isVerySmallScreen ? 4 : 8),
                Text(
                  'Connectez-vous pour continuer',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                        fontSize: isVerySmallScreen
                            ? 13
                            : isSmallScreen
                                ? 14
                                : 16, // Adjust body size
                      ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                    height: isVerySmallScreen
                        ? 16
                        : isSmallScreen
                            ? 24
                            : 32),

                // Login Form
                AppCard(
                  padding: EdgeInsets.all(isVerySmallScreen
                      ? 12
                      : isSmallScreen
                          ? 16
                          : 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          label: 'Email',
                          hint: 'votre@email.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer votre email';
                            }
                            if (!value.contains('@')) {
                              return 'Veuillez entrer un email valide';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: isVerySmallScreen ? 12 : 16),
                        AppTextField(
                          label: 'Mot de passe',
                          hint: 'Entrez votre mot de passe',
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          suffixIcon: Container(
                            margin: const EdgeInsets.only(right: 8),
                            child: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: _obscurePassword
                                    ? Colors.black
                                    : AppTheme.primaryColor,
                                size: 22,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer votre mot de passe';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: isVerySmallScreen ? 16 : 24),
                        AppButton(
                          text: 'Se connecter',
                          onPressed: _handleLogin,
                          isLoading: _isLoading,
                        ),
                        SizedBox(height: isVerySmallScreen ? 12 : 16),
                        // Or divider
                        Row(
                          children: [
                            Expanded(
                                child: Divider(color: Colors.grey.shade300)),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: isVerySmallScreen ? 8 : 16),
                              child: Text(
                                'ou',
                                style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: isVerySmallScreen ? 12 : 14),
                              ),
                            ),
                            Expanded(
                                child: Divider(color: Colors.grey.shade300)),
                          ],
                        ),
                        SizedBox(height: isVerySmallScreen ? 12 : 16),
                        // Google Sign In Button
                        Container(
                          width: double.infinity,
                          height: isVerySmallScreen ? 44 : 50,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 1,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _handleGoogleSignIn,
                              borderRadius: BorderRadius.circular(8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/google_icon.png',
                                    height: isVerySmallScreen ? 20 : 24,
                                  ),
                                  SizedBox(width: isVerySmallScreen ? 8 : 12),
                                  Text(
                                    'Continuer avec Google',
                                    style: TextStyle(
                                      color: const Color(0xFF1F2937),
                                      fontSize: isVerySmallScreen ? 14 : 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: isVerySmallScreen ? 12 : 16),
                        // Register Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Pas encore de compte ?',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SignupPage(),
                                  ),
                                );
                              },
                              child: const Text("S'inscrire"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
