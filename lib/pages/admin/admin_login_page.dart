import 'package:flutter/material.dart';
import 'dashboard_page.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() =>
      _AdminLoginPageState();
}

class _AdminLoginPageState
    extends State<AdminLoginPage> {
  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  bool hidePassword = true;

  void loginAdmin() {
    if (emailController.text ==
            "admin@chibit.com" &&
        passwordController.text == "admin123") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const DashboardPage(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text("Email atau Password Salah"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF8ECEC),

      body: Center(
        child: Padding(
          padding:
              const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logo.png',
                width: 100,
              ),

              const SizedBox(height: 20),

              const Text(
                "Login Admin",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              TextField(
                controller:
                    emailController,
                decoration:
                    InputDecoration(
                  hintText: "Email",
                  filled: true,
                  fillColor:
                      Colors.white,
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                                15),
                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller:
                    passwordController,
                obscureText:
                    hidePassword,
                decoration:
                    InputDecoration(
                  hintText:
                      "Password",
                  filled: true,
                  fillColor:
                      Colors.white,
                  suffixIcon:
                      IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons
                              .visibility_off
                          : Icons
                              .visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        hidePassword =
                            !hidePassword;
                      });
                    },
                  ),
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                                15),
                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width:
                    double.infinity,
                height: 55,
                child:
                    ElevatedButton(
                  onPressed:
                      loginAdmin,
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        const Color(
                            0xFFF48FB1),
                  ),
                  child: const Text(
                    "Masuk",
                    style:
                        TextStyle(
                      color: Colors
                          .white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}