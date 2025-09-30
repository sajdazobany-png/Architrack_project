import 'package:flutter/material.dart';

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/img2.jpg'),
        Text(" Track your request \nin real-time",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 25,
          color: Color.fromARGB(255,255,199,59),
          fontWeight: FontWeight.bold,
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 40),
          child: Text(
            " Stay informed about every step of the approval\n process.",
           textAlign: TextAlign.center,
            style: TextStyle(
            fontSize: 20,
            color: Color.fromARGB(255, 122, 123, 138),
          //  fontWeight: FontWeight.w500,
          ),
           ),
        ),
      ],
    );
  }
}