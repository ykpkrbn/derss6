import 'package:derss6/ilk_sayfa.dart';
import 'package:derss6/my_app_bar.dart';
import 'package:derss6/my_buttons_page.dart';
import 'package:derss6/my_drawer.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Temiz Kod Yazma Dersleri',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size(MediaQuery.of(context).size.width * 0.8, 70),
          child: MyAppBar(),
        ),
        body: Column(
          children: const [
            Expanded(child: MyButtonsPage()),
            Expanded(
                flex: 3,
                child: IlkSayfa()),
          ],
        ),
        drawer: MyDrawer(),
      ),
    );
  }
}
