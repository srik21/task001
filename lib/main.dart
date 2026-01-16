import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task001/view/home_screen.dart';

void main() {
  // Ensure Flutter bindings are initialized before database setup
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const AlgoBotixApp());
}

class AlgoBotixApp extends StatelessWidget {
  const AlgoBotixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'AlgoBotix Inventory Management',
      debugShowCheckedModeBanner: false,

      // Theme matching a professional inventory management tool
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
      ),

      // Setting the Home Screen as the initial route
      home: HomeScreen(),
    );
  }
}