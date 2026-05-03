import 'package:flutter/material.dart';
import 'dart:io';
import 'post_details_page.dart';

class PostCard extends StatefulWidget {
  final String userName;
  final String time;
  final String text;
  final String img;
  final List<File>? allMedia;

  const PostCard({
    super.key,
    required this.userName,
    required this.time,
    required this.text,
    required this.img,
    this.allMedia,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
bool _isLiked = false;

List<String> _comments = [
  "ما شاء الله، شغل بطل 🔥", 
  "بالتوفيق يا معلم",
];
final TextEditingController _commentController = TextEditingController();
  void _openDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PostDetailsPage(
          userName: widget.userName,
          text: widget.text,
          allMedia: widget.allMedia,
          img: widget.img,
          initialPage: _currentPage,
        ),
      ),
    );
  }

 @override
Widget build(BuildContext context) {
  return Container( 
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), 
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min, 
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        if (widget.text.isNotEmpty) 
          GestureDetector(onTap: _openDetails, child: Text(widget.text)),
        const SizedBox(height: 12),
      
        GestureDetector(
          onTap: _openDetails,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: _buildMainMediaSection(),
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Divider(height: 1, thickness: 0.5), 
        ),

        _buildInteractionBar(), 
      ],
    ),
  );
}

  Widget _buildHeader() {
    return Row(
      children: [
        CircleAvatar(
          backgroundImage: NetworkImage(
            widget.img.startsWith('http') ? widget.img : 'https://via.placeholder.com/150',
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(widget.time, style: TextStyle(color: Colors.grey.withOpacity(0.6), fontSize: 12)),
          ],
        ),
        const Spacer(),
        const Icon(Icons.more_horiz),
      ],
    );
  }

 Widget _buildMainMediaSection() {
    if (widget.allMedia != null && widget.allMedia!.isNotEmpty) {
      return Column(
        children: [
          SizedBox(
            height: 250,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.allMedia!.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => _buildSingleMediaFrame(widget.allMedia![index]),
              ),
            ),
          ),
          if (widget.allMedia!.length > 1) _buildIndicators(),
        ],
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(widget.img, fit: BoxFit.cover, height: 250, width: double.infinity),
      );
    }
  }

Widget _buildSingleMediaFrame(File file) {
 
  bool isVideo = file.path.toLowerCase().endsWith('.mp4') || 
                 file.path.toLowerCase().endsWith('.mov');

  return Stack(
    fit: StackFit.expand,
    children: [
     
      Image.file(
        file,
        fit: BoxFit.cover,
      
        cacheWidth: 600, 
       
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey[200],
          child: const Icon(Icons.broken_image, color: Colors.grey),
        ),
      ),

   
      if (isVideo)
        Container(
         
          color: Colors.black.withValues(alpha: 0.2), 
          child: const Center(
            child: Icon(
              Icons.play_circle_fill_rounded, 
              color: Colors.white, 
              size: 65, 
            ),
          ),
        ),
    ],
  );
}

  Widget _buildIndicators() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          widget.allMedia!.length,
          (index) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 6,
            width: _currentPage == index ? 15 : 6,
            decoration: BoxDecoration(
              color: _currentPage == index ? const Color(0xFF6B46C0) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
Widget _buildInteractionBar() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: [
     
      _buildActionButton(
        _isLiked ? Icons.favorite : Icons.favorite_border, 
        "Like", 
        _isLiked ? Colors.red : Colors.grey[600]!,
        onTap: () {
          setState(() {
            _isLiked = !_isLiked;
          });
        },
      ),
     
      _buildActionButton(
        Icons.chat_bubble_outline, 
        "Comment", 
        Colors.grey[600]!,
        onTap: _showCommentsSheet, 
      ),
      _buildActionButton(Icons.share_outlined, "Share", Colors.grey[600]!),
    ],
  );
}
void _showCommentsSheet() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, 
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (context) {
      
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16, right: 16, top: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 15),
                const Text("التعليقات", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Divider(),

             
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
                  child: _comments.isEmpty 
                    ? const Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text("لا يوجد تعليقات بعد.. كن أول المعلقين!"),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: _comments.length,
                        itemBuilder: (context, index) => ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person, size: 20)),
                          title: Text(_comments[index]),
                          subtitle: const Text("الآن", style: TextStyle(fontSize: 10)),
                        ),
                      ),
                ),

            
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: "اكتب تعليقاً...",
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: const Color(0xFF6B46C0),
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 20),
                          onPressed: () {
                            if (_commentController.text.isNotEmpty) {
                            
                              setModalState(() {
                                _comments.add(_commentController.text);
                              });
                              
                              setState(() {
                                _commentController.clear();
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    },
  );
}
Widget _buildActionButton(IconData icon, String label, Color iconColor, {VoidCallback? onTap}) {
  return InkWell(
    onTap: onTap, 
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: iconColor == Colors.red ? Colors.red : Colors.grey[700], 
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
  );
}

}