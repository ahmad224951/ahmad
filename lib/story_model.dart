import 'dart:io';
import 'package:flutter/painting.dart'; 

class StoryItem {
  final File? file;
  final String? text;
  final bool isVideo;
  final DateTime createdAt;
  final Offset? normalizedOffset;

  StoryItem({
    this.file,
    this.text,
    this.isVideo = false,
    required this.createdAt,
    this.normalizedOffset,
  });

  Map<String, dynamic> toJson() => {
    'path': file?.path,
    'text': text,
    'isVideo': isVideo,
    'createdAt': createdAt.toIso8601String(),
    'offsetX': normalizedOffset?.dx,
    'offsetY': normalizedOffset?.dy,
  };

  factory StoryItem.fromJson(Map<String, dynamic> json) => StoryItem(
    file: json['path'] != null ? File(json['path']) : null,
    text: json['text'],
    isVideo: json['isVideo'] ?? false,
    createdAt: DateTime.parse(json['createdAt']),
    normalizedOffset: (json['offsetX'] != null && json['offsetY'] != null)
        ? Offset(json['offsetX'], json['offsetY'])
        : null,
  );
}