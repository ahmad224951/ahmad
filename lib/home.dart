import 'dart:io'; // ضرورية عشان أمر exit(0)
import 'package:flutter/material.dart';
import 'custom_app_bar.dart';
import 'stories_section.dart';
import 'feed_section.dart';
import 'bottom_nav.dart';
import 'create_post_page.dart'; 
import 'search_page.dart';     

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _selectedIndex = 0;

final GlobalKey<FeedSectionState> _feedKey = GlobalKey<FeedSectionState>();
  
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      
      SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            const StoriesSection(),
           FeedSection(key: _feedKey), 
            const SizedBox(height: 100),
          ],
        ),
      ),
      const SearchPage(),     
      CreatePostPage(
    
    onBackTap: () {
      setState(() {
        _selectedIndex = 0; 
      });
    },
   
    onPostCreated: (newPostData) {
      setState(() {
        _selectedIndex = 0;
      });
      _feedKey.currentState?.addNewPost(newPostData);
    },
  ),
      const Center(child: Text("Chat Page")),    
      const Center(child: Text("Profile Page")), 
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, 
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

       
        if (_selectedIndex != 0) {
          setState(() {
            _selectedIndex = 0;
          });
        } else {
         
          exit(0);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FF),
        
        appBar: _selectedIndex == 0 ? const CustomAppBar() : null,
        body: Stack(
          children: [
            IndexedStack(
              index: _selectedIndex,
              children: _pages,
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CustomBottomNav(
                currentIndex: _selectedIndex,
             
onTap: (index) async {
  if (index == 2) { 
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreatePostPage()),
    );

    if (result != null) {
     
      setState(() {
        _selectedIndex = 0;
      });

     
      WidgetsBinding.instance.addPostFrameCallback((_) {
         if (_feedKey.currentState != null) {
            _feedKey.currentState?.addNewPost(result);
         }
      });
    }
  } else {
    setState(() {
      _selectedIndex = index;
    });
  }
}
  ),
            ),
          ],
        ),
      ),
    );
  }
}