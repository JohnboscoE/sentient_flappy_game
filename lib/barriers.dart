import 'package:flutter/material.dart';


class MyBarrier extends StatelessWidget {
  final size;

  MyBarrier({this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: size,
      decoration: BoxDecoration(
        color: Colors.brown,
          //color: Color(0xFF9CA4F0),
          border: Border.all(
            width: 10,
            //color: Colors.blueAccent,
            color: const Color(0xFF5D4037).withOpacity(0.9), // slightly darker looking,
          ),
          borderRadius: BorderRadius.circular(10)
      ),
    );
  }
}
