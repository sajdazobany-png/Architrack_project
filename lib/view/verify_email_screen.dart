import 'package:architrack/view/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:architrack/controller/controller_auth.dart';

class VerifyEmailScreen extends StatefulWidget {
  VerifyEmailScreen({Key? key}) : super(key: key);

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final AuthController2 controller = Get.find<AuthController2>();
  late List<TextEditingController> codeControllers;

  @override
  void initState() {
    super.initState();
    codeControllers = List.generate(6, (_) => TextEditingController());
  }

  @override
  void dispose() {
    for (var c in codeControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
 final args = Get.arguments;

String email = "";

if (args != null && args is Map<String, dynamic>) {
  email = args['email']?.toString() ?? "";
}


    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF8E1),
              Color(0xFFFFE082),
              Color(0xFFFFCA28),
              Color(0xFFFFB300),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            children: [
              const SizedBox(height: 80),
              const CircleAvatar(
                radius: 100,
                backgroundImage: AssetImage('assets/img5.jpg'),
              ),
              const SizedBox(height: 40),
               Text(
                'Verify your email'.tr,
                style: TextStyle(
                  color: Color.fromARGB(255, 133, 105, 145),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Enter the 6-digit code sent to $email'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color.fromARGB(255, 126, 125, 125),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 50,
                    child: TextField(
                      controller: codeControllers[index],
                      maxLength: 1,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        counterText: '',
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFFFFC107)),
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                      ),
                      onChanged: (value) {
                        if (value.length == 1 && index < 5) {
                          FocusScope.of(context).nextFocus();
                        } else if (value.isEmpty && index > 0) {
                          FocusScope.of(context).previousFocus();
                        }
                      },
                    ),
                  );
                }),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
onPressed: () {
  final code = codeControllers.map((c) => c.text).join();
  if (code.length < 6) {
    Get.snackbar('خطأ', 'يرجى إدخال رمز التحقق بالكامل',
        backgroundColor: Colors.red, colorText: Colors.white);
    return;
  }

  controller.verifyCode(code);
},

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC107),
                  fixedSize: const Size(200, 40),
                ),
                child:  Text('Verify'.tr, style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                 Get.to(() => ResetPasswordScreen(), arguments: {'email': email});

                },
                child:  Text(
                  'Resend Code'.tr,
                  style: TextStyle(
                    color: Color.fromARGB(255, 133, 105, 145),
                    decoration: TextDecoration.underline,
                    fontSize: 16,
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
