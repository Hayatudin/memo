import 'dart:io';
import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:provider/provider.dart';
import '../models/memory_item.dart';
import '../viewmodels/memory_viewmodel.dart';
import '../screens/processing_screen.dart';

class IntentService {
  static final IntentService _instance = IntentService._internal();
  factory IntentService() => _instance;
  IntentService._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void initialize() {
    // For when the app is already running
    ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      _handleSharedMedia(value);
    }, onError: (err) {
      print("getMediaStream error: $err");
    });

    // For when the app is launched from intent
    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      _handleSharedMedia(value);
      ReceiveSharingIntent.instance.reset();
    });
  }

  void _handleSharedMedia(List<SharedMediaFile> mediaFiles) {
    if (mediaFiles.isEmpty) return;

    final file = mediaFiles.first;
    final context = navigatorKey.currentContext;
    if (context == null) return;

    if (file.type == SharedMediaType.image) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProcessingScreen(imageFile: File(file.path)),
        ),
      );
    } else if (file.type == SharedMediaType.text || file.type == SharedMediaType.url) {
      final previewText = file.path; // text/urls share the payload into 'path' currently
      final title = previewText.length > 50 ? "${previewText.substring(0, 50)}..." : previewText;
      
      final item = MemoryItem(
        title: title,
        imagePath: '', // No image
        extractedText: previewText,
        category: file.type == SharedMediaType.url ? 'Link' : 'Note',
        createdAt: DateTime.now(),
      );
      
      Provider.of<MemoryViewModel>(context, listen: false).saveItem(item);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to Memory AI')),
      );
    }
  }
}
