import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  Future<String> extractText(String imagePath) async {
    try {
      final InputImage inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } catch (e) {
      print("Error recognizing text: $e");
      return "No text recognized.";
    }
  }

  String extractTitle(String fullText) {
    if (fullText.trim().isEmpty) return "Untitled Memory";
    
    // Find the first non-empty line
    List<String> lines = fullText.split('\n');
    for (String line in lines) {
      String t = line.trim();
      if (t.isNotEmpty) {
        if (t.length > 30) {
          return "${t.substring(0, 30)}...";
        }
        return t;
      }
    }
    return "Untitled Memory";
  }

  String extractCategory(String fullText) {
    String t = fullText.toLowerCase();
    if (t.contains("meeting") || t.contains("agenda") || t.contains("work")) return "Resources";
    if (t.contains("recipe") || t.contains("ingredients") || t.contains("cook")) return "Ideas";
    if (t.contains("idea") || t.contains("think") || t.contains("creative")) return "Ideas";
    if (t.contains("flight") || t.contains("hotel") || t.contains("travel")) return "Resources";
    if (t.contains("movie") || t.contains("game") || t.contains("play")) return "Entertainment";
    if (t.contains("music") || t.contains("song") || t.contains("artist")) return "Music";
    if (t.contains("tech") || t.contains("code") || t.contains("software")) return "Tech";
    if (t.contains("book") || t.contains("read") || t.contains("author")) return "Books";
    if (t.contains("total") || t.contains("amount") || t.contains("receipt") || t.contains("bill")) return "Resources";
    
    return "Resources"; // Fallback to Resources which is always there
  }

  void dispose() {
    _textRecognizer.close();
  }
}
