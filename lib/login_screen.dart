import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
      const Duration(
        milliseconds: 500,
      ),
    );

    final email =
    emailController.text.trim();

    final password =
    passwordController.text.trim();

    if (email == adminEmail &&
        password == adminPassword) {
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
                children: [
                  // Container(
                  //   height: 100,
                  //   width: 100,
                  //   decoration:
                  //   BoxDecoration(
                  //     color: Colors.blue
                  //         .withOpacity(0.1),
                  //     shape: BoxShape.circle,
                  //   ),
                  //   child: const Icon(
                  //     Icons.location_on,
                  //     size: 55,
                  //     color: Colors.blue,
                  //   ),
                  // ),

                  const SizedBox(
                    height: 25,
                  ),

                  const Text(
                    'Employee Visit Tracker',
                    textAlign:
                    TextAlign.center,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    'Login to continue',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(
                    height: 35,
                  ),
                  TextFormField(
                    controller:
                    emailController,
                    keyboardType:
                    TextInputType
                        .emailAddress,
                    decoration:
                    InputDecoration(
                      labelText: 'Email',
                      prefixIcon:
                      const Icon(
                        Icons.email_outlined,
                      ),
                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius
                            .circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value
                              .trim()
                              .isEmpty) {
                        return 'Please enter email';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  TextFormField(
                    controller:
                    passwordController,
                    obscureText:
                    !isPasswordVisible,
                    decoration:
                    InputDecoration(
                      labelText: 'Password',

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
                              ? Icons.visibility
                              : Icons
                              .visibility_off,
                        ),
                      ),

                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius
                            .circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value
                              .trim()
                              .isEmpty) {
                        return 'Please enter password';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  SizedBox(
                    width:
                    double.infinity,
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
                          strokeWidth:
                          2,
                        ),
                      )
                          : const Text(
                        'LOGIN',
                        style:
                        TextStyle(
                          fontSize:
                          17,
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

                  const Text(
                    'Email: admin@test.com\n'
                        'Password: 123456',
                    textAlign:
                    TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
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