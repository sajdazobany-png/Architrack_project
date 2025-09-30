import 'package:flutter/material.dart';

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/img1.jpg',
      
        ),
        Text(" Submit your building \nrequest easily",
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
            " Fill in your project details \nin minutes\nNo paperwork,No hassle_do it all from your phone.",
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