import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF8ECEC),
        elevation: 0,
        title: const Text(
          "Lupa Password",
          style: TextStyle(
            color: Colors.brown,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.brown,
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const SizedBox(height: 30),

            Image.asset(
              'assets/logo.png',
              width: 120,
            ),

            const SizedBox(height: 20),

            const Text(
              "Lupa Password?",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4C3B),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Masukkan email untuk reset password",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 30),

            TextField(
              decoration: InputDecoration(
                hintText: "Email",

                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFFF48FB1),

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                ),

                onPressed: () {},

                child: const Text(
                  "Kirim",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}