import 'package:flutter/material.dart';

class ThridScreen extends StatelessWidget {
  const ThridScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/img3.jpg'),
        Text("Get direct support from the engineering office",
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
            " Ask questions and \nreceive updates directly through the app.",
           textAlign: TextAlign.center,
            style: TextStyle(
            fontSize: 20,
            color: Color.fromARGB(255, 122, 123, 138),
           // fontWeight: FontWeight.w500,
          ),
           ),
        ),
      ],
    );
  }
}