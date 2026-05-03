import 'package:flutter/material.dart';
import 'post_card.dart'; 
import 'dart:io'; 

class FeedSection extends StatefulWidget {
  const FeedSection({super.key});

  @override
  State<FeedSection> createState() => FeedSectionState();
}

class FeedSectionState extends State<FeedSection> {
  
  
  final List<Map<String, dynamic>> _posts = [
    {
      "userName": "Alexander Ray",
      "time": "2 hours ago",
      "text": "Exploring the cosmos tonight! 🌌",
      "img": "https://images.unsplash.com/photo-1464802686167-b939a6910659?w=500",
      "allMedia": null, 
    },
    {
      "userName": "Luna Sterling",
      "time": "Just now",
      "text": "Minimalist vibes only. 🪴",
      "img": "https://images.unsplash.com/photo-1497215728101-856f4ea42174?w=500",
      "allMedia": null,
    },
  ];

 
  void addNewPost(Map<String, dynamic> newPost) {
    setState(() {
     
      _posts.insert(0, newPost);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Smart Feed',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Icon(Icons.tune),
            ],
          ),
        ),

        ListView.builder(
          shrinkWrap: true, 
          physics: const NeverScrollableScrollPhysics(), 
          itemCount: _posts.length,
          itemBuilder: (context, index) {
            final post = _posts[index];
            return PostCard(
              userName: post['userName'] ?? 'Unknown',
              time: post['time'] ?? 'Just now',
              text: post['text'] ?? '',
              img: post['img'] ?? '',
             
              allMedia: post['allMedia'] is List<File> ? post['allMedia'] : null, 
            );
          },
        ),

       
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Opacity(
            opacity: 0.1,
            child: Text(
              'COMET',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 10,
              ),
            ),
          ),
        ),
      ],
    );
  }
}