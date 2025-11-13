import 'package:flutter/material.dart';

class IkinciSayfa extends StatelessWidget {
  const IkinciSayfa({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('İkinci Sayfa')),
      body: Container(
        color: Colors.white,
        child: Center(
          child: Text(
            'İkinci Sayfa',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
