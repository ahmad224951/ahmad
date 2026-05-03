import 'dart:io';
import 'dart:convert'; // للـ JSON
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'story_model.dart';
import 'story_editor.dart';
import 'story_viewer.dart';

class StoriesSection extends StatefulWidget {
  const StoriesSection({super.key});

  @override
  State<StoriesSection> createState() => _StoriesSectionState();
}

class _StoriesSectionState extends State<StoriesSection> {
  List<StoryItem> myStories = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadStories(); 
  }

 
  Future<void> _loadStories() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? savedData = prefs.getStringList('comet_stories');

    if (savedData != null) {
      setState(() {
        myStories = savedData
            .map((item) => StoryItem.fromJson(jsonDecode(item)))
            .toList();

       
        myStories.removeWhere((story) =>
            DateTime.now().difference(story.createdAt).inHours >= 24);
      });
      _saveStories(); 
    }
  }


  Future<void> _saveStories() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> dataToSave = myStories
        .map((story) => jsonEncode(story.toJson()))
        .toList();
    await prefs.setStringList('comet_stories', dataToSave);
  }

  Future<void> _openEditor(File? file, bool isVideo) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StoryEditor(file: file, isVideo: isVideo)),
    );

    if (result != null && mounted) {
      setState(() {
        myStories.add(StoryItem(
          file: result['file'],
          text: result['text'],
          isVideo: result['isVideo'],
          normalizedOffset: result['normalizedOffset'],
          createdAt: DateTime.now(), 
        ));
      });
      _saveStories(); 
    }
  }

 
  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(leading: const Icon(Icons.image), title: const Text("صورة"), onTap: () => _pickMedia(isVideo: false)),
          ListTile(leading: const Icon(Icons.videocam), title: const Text("فيديو"), onTap: () => _pickMedia(isVideo: true)),
          ListTile(leading: const Icon(Icons.text_fields), title: const Text("نص فقط"), onTap: () => _addTextStory()),
        ],
      ),
    );
  }

  Future<void> _pickMedia({required bool isVideo}) async {
    Navigator.pop(context);
    final XFile? media = isVideo 
        ? await _picker.pickVideo(source: ImageSource.gallery) 
        : await _picker.pickImage(source: ImageSource.gallery);
    if (media != null) _openEditor(File(media.path), isVideo);
  }

  void _addTextStory() {
    Navigator.pop(context);
    _openEditor(null, false);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: [
          _buildAddCircle(),
          if (myStories.isNotEmpty) _buildViewCircle(),
        ],
      ),
    );
  }

  Widget _buildAddCircle() {
    return GestureDetector(
      onTap: _showPickerOptions,
      child: const Padding(
        padding: EdgeInsets.all(8.0),
        child: Column(
          children: [
            CircleAvatar(radius: 32, backgroundColor: Colors.grey, child: Icon(Icons.add, color: Colors.white, size: 30)),
            SizedBox(height: 5),
            Text("Add", style: TextStyle(color: Colors.grey, fontSize: 12))
          ],
        ),
      ),
    );
  }

  Widget _buildViewCircle() {
    final lastStory = myStories.last;
    Widget previewImage;

    if (lastStory.file != null && !lastStory.isVideo) {
      previewImage = Image.file(lastStory.file!, fit: BoxFit.cover);
    } else if (lastStory.isVideo && lastStory.file != null) {
      previewImage = FutureBuilder(
        future: VideoPlayerController.file(lastStory.file!).initialize(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return AspectRatio(aspectRatio: 1.0, child: VideoPlayer(VideoPlayerController.file(lastStory.file!)));
          }
          return const CircularProgressIndicator(strokeWidth: 1);
        },
      );
    } else {
      previewImage = Container(
        color: const Color(0xFF6B46C0),
        child: Center(child: Text(lastStory.text ?? "", maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 10))),
      );
    }

    return GestureDetector(
 onTap: () async {
  final int? deletedIndex = await Navigator.push(
    context, 
    MaterialPageRoute(
      builder: (context) => StoryViewer(stories: myStories, isMe: true)
    )
  );

  if (deletedIndex != null) {
    setState(() {
      myStories.removeAt(deletedIndex);
    });
    _saveStories();
  }
},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: SweepGradient(colors: [Colors.purple, Colors.orange, Colors.pink, Colors.purple])),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: ClipOval(child: SizedBox(width: 56, height: 56, child: previewImage)),
              ),
            ),
            const SizedBox(height: 5),
            const Text("قصصك", style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}