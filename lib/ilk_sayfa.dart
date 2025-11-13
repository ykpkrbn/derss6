import 'package:flutter/material.dart';

import 'ikinci_sayfa.dart';

class IlkSayfa extends StatelessWidget {
  const IlkSayfa({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          children: [
            Text(
              'İlk Sayfa',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return IkinciSayfa();
                      ;
                    },
                  ),
                );
              },
              child: Text('İkinci Sayfaya git'),
            ),
          ],
        ),
      ),
    );
  }
}
