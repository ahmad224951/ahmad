import 'package:flutter/material.dart';
import 'dart:io';
import 'package:video_player/video_player.dart';

class PostDetailsPage extends StatefulWidget {
  final String userName;
  final String text;
  final List<File>? allMedia;
  final String img;
  final int initialPage;

  const PostDetailsPage({
    super.key,
    required this.userName,
    required this.text,
    this.allMedia,
    required this.img,
    this.initialPage = 0,
  });

  @override
  State<PostDetailsPage> createState() => _PostDetailsPageState();
}

class _PostDetailsPageState extends State<PostDetailsPage> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(widget.userName, style: const TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.allMedia?.length ?? 1,
              itemBuilder: (context, index) {
                if (widget.allMedia != null) {
                  return _MediaViewer(file: widget.allMedia![index]);
                } else {
                 
                  return InteractiveViewer(
                    panEnabled: true,
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Center(child: Image.network(widget.img, fit: BoxFit.contain)),
                  );
                }
              },
            ),
          ),
          
      
          if (widget.text.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              width: double.infinity,
              child: SafeArea(
                child: SingleChildScrollView( 
                  child: Text(
                    widget.text,
                    style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MediaViewer extends StatefulWidget {
  final File file;
  const _MediaViewer({required this.file});

  @override
  State<_MediaViewer> createState() => _MediaViewerState();
}

class _MediaViewerState extends State<_MediaViewer> {
  VideoPlayerController? _controller;
  bool _isVideo = false;
  bool _showPlayIcon = false; 

  @override
  void initState() {
    super.initState();
    _isVideo = widget.file.path.toLowerCase().endsWith('.mp4') || 
               widget.file.path.toLowerCase().endsWith('.mov');

    if (_isVideo) {
      _controller = VideoPlayerController.file(widget.file)
        ..initialize().then((_) {
          setState(() {});
          _controller!.play();
          _controller!.setLooping(true);
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

 
  void _togglePlay() {
    if (_controller != null && _controller!.value.isInitialized) {
      setState(() {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
          _showPlayIcon = true;
        } else {
          _controller!.play();
          _showPlayIcon = false;
        }
      });
      
     
      if (!_showPlayIcon) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) setState(() => _showPlayIcon = false);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isVideo) {
      return GestureDetector(
        onTap: _togglePlay, 
        child: _controller != null && _controller!.value.isInitialized
            ? Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio,
                      child: VideoPlayer(_controller!),
                    ),
                    
                    if (!_controller!.value.isPlaying || _showPlayIcon)
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 50,
                        ),
                      ),
                  ],
                ),
              )
            : const Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    } else {
    
      return InteractiveViewer(
        panEnabled: true,
        minScale: 1.0,
        maxScale: 5.0,
        child: Center(
          child: Image.file(widget.file, fit: BoxFit.contain),
        ),
      );
    }
  }
}