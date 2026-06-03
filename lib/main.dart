import 'package:cometapp/home.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cometapp/post_controller.dart';
void main() {
 
  Get.put(PostController()); 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
 
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Comet',
      theme: ThemeData(
        primarySwatch: Colors.purple,
      ),
      home:  Home()
    );
  }
}