import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../cubit/auth_cubit.dart';
import '../models/register_dto.dart';
import '../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _firstName, _lastName, _email, _gender, _password;
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF262424),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF262424),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo/Brand Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF262424),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFF0000),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Hero(
                          tag: 'logo-register',
                          child: SvgPicture.asset(
                            'assets/first_logo.svg.svg',
                            height: 48,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'GlowUp',
                          style: TextStyle(
                            color: Color(0xFF939393),
                            fontWeight: FontWeight.bold,
                            fontSize: 32,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Join our community!',
                          style: TextStyle(
                            color: Color(0xFF939393),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Register Form
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF262424),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Create Account',
                            style: TextStyle(
                              color: Color(0xFF939393),
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          
                          // First Name Field
                          TextFormField(
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppTheme.surfaceColor,
                              labelText: 'First Name',
                              labelStyle: const TextStyle(color: Color(0xFF939393)),
                              prefixIcon: Icon(
                                Icons.person_outline,
                                color: Color(0xFFFF0000),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            style: const TextStyle(color: Color(0xFF939393)),
                            onSaved: (v) => _firstName = v,
                            validator: (v) => v == null || v.isEmpty ? 'Please enter your first name' : null,
                          ),
                          const SizedBox(height: 16),
                          
                          // Last Name Field
                          TextFormField(
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppTheme.surfaceColor,
                              labelText: 'Last Name',
                              labelStyle: const TextStyle(color: Color(0xFF939393)),
                              prefixIcon: Icon(
                                Icons.person_outline,
                                color: Color(0xFFFF0000),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            style: const TextStyle(color: Color(0xFF939393)),
                            onSaved: (v) => _lastName = v,
                            validator: (v) => v == null || v.isEmpty ? 'Please enter your last name' : null,
                          ),
                          const SizedBox(height: 16),
                          
                          // Email Field
                          TextFormField(
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppTheme.surfaceColor,
                              labelText: 'Email',
                              labelStyle: const TextStyle(color: Color(0xFF939393)),
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: Color(0xFFFF0000),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            style: const TextStyle(color: Color(0xFF939393)),
                            keyboardType: TextInputType.emailAddress,
                            onSaved: (v) => _email = v,
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!v.contains('@')) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          
                          // Gender Field
                          TextFormField(
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppTheme.surfaceColor,
                              labelText: 'Gender',
                              labelStyle: const TextStyle(color: Color(0xFF939393)),
                              prefixIcon: Icon(
                                Icons.person_outline,
                                color: Color(0xFFFF0000),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            style: const TextStyle(color: Color(0xFF939393)),
                            onSaved: (v) => _gender = v,
                            validator: (v) => v == null || v.isEmpty ? 'Please enter your gender' : null,
                          ),
                          const SizedBox(height: 16),
                          
                          // Password Field
                          TextFormField(
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppTheme.surfaceColor,
                              labelText: 'Password',
                              labelStyle: const TextStyle(color: Color(0xFF939393)),
                              prefixIcon: Icon(
                                Icons.lock_outlined,
                                color: Color(0xFFFF0000),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                  color: Color(0xFFFF0000),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            style: const TextStyle(color: Color(0xFF939393)),
                            obscureText: _obscurePassword,
                            onSaved: (v) => _password = v,
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (v.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),
                          
                          // Register Button
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF0000),
                              foregroundColor: const Color(0xFF262424),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              if (_formKey.currentState?.validate() ?? false) {
                                _formKey.currentState?.save();
                                context.read<AuthCubit>().register(RegisterDto(firstName: _firstName, lastName: _lastName, email: _email, gender: _gender, password: _password));
                              }
                            },
                            child: const Text('Register', style: TextStyle(color: Color(0xFF939393), fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(color: Color(0xFF939393)),
                      ),
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: Text(
                          'Sign In',
                          style: TextStyle(
                            color: Color(0xFF939393),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
} 