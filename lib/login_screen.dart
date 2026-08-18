import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'employee_visit_tracker.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {
  final formKey =
  GlobalKey<FormState>();

  final emailController =
  TextEditingController();

  final passwordController =
  TextEditingController();

  bool isPasswordVisible = false;

  bool isLoading = false;

  static const String adminEmail =
      'admin@test.com';

  static const String adminPassword =
      '123456';

  Future<void> login() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    final email =
    emailController.text.trim();

    final password =
    passwordController.text.trim();

    if (email == adminEmail &&
        password == adminPassword) {
      final prefs =
      await SharedPreferences
          .getInstance();

      await prefs.setBool(
        'is_logged_in',
        true,
      );

      await prefs.setString(
        'logged_in_email',
        email,
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
          const VisitListScreen(),
        ),
      );
    } else {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid email or password',
          ),
          backgroundColor: Colors.red,
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
            const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(
                    height: 30,
                  ),


                  Center(
                    child: Container(
                      height: 90,
                      width: 90,
                      decoration:
                      BoxDecoration(
                        color: Colors.blue
                            .withOpacity(0.1),
                        shape:
                        BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons
                            .location_on_rounded,
                        size: 50,
                        color: Colors.blue,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  const Text(
                    'Employee Visit Tracker',
                    textAlign:
                    TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    'Manage employee visits easily',
                    textAlign:
                    TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(
                    height: 40,
                  ),

                  TextFormField(
                    controller:
                    emailController,
                    keyboardType:
                    TextInputType
                        .emailAddress,
                    decoration:
                    const InputDecoration(
                      labelText: 'Email',
                      hintText:
                      'Enter your email',
                      prefixIcon: Icon(
                        Icons
                            .email_outlined,
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value
                              .trim()
                              .isEmpty) {
                        return 'Please enter email';
                      }

                      if (!RegExp(
                        r'^[^@]+@[^@]+\.[^@]+',
                      ).hasMatch(
                        value.trim(),
                      )) {
                        return 'Enter a valid email';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  TextFormField(
                    controller:
                    passwordController,
                    obscureText:
                    !isPasswordVisible,
                    decoration:
                    InputDecoration(
                      labelText: 'Password',
                      hintText:
                      'Enter your password',
                      prefixIcon:
                      const Icon(
                        Icons.lock_outline,
                      ),
                      suffixIcon:
                      IconButton(
                        onPressed: () {
                          setState(() {
                            isPasswordVisible =
                            !isPasswordVisible;
                          });
                        },
                        icon: Icon(
                          isPasswordVisible
                              ? Icons
                              .visibility
                              : Icons
                              .visibility_off,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value
                              .trim()
                              .isEmpty) {
                        return 'Please enter password';
                      }

                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  SizedBox(
                    height: 55,
                    child:
                    ElevatedButton(
                      onPressed:
                      isLoading
                          ? null
                          : login,
                      child: isLoading
                          ? const SizedBox(
                        height: 24,
                        width: 24,
                        child:
                        CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        'LOGIN',
                        style:
                        TextStyle(
                          fontSize:
                          16,
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  Container(
                    padding:
                    const EdgeInsets.all(
                      16,
                    ),
                    decoration:
                    BoxDecoration(
                      color: Colors.blue
                          .withOpacity(0.06),
                      borderRadius:
                      BorderRadius
                          .circular(14),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          'Demo Credentials',
                          style:
                          TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Text(
                          'admin@test.com',
                        ),
                        Text(
                          'Password: 123456',
                        ),
                      ],
                    ),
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