import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_lap_top/sever/favorite_service.dart';
import 'package:shop_lap_top/home/home_page.dart';
import 'package:shop_lap_top/model/restaurant.dart';
import 'package:shop_lap_top/setting/theme_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => Restaurant()),
        ChangeNotifierProvider(create: (_) => FavoriteService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shop Food',
      theme: themeProvider.themeData,
      home: HomePage(accessToken: '',),
    );
  }
}
