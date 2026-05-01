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
    if (t.contains("meeting") || t.contains("agenda")) return "Work";
    if (t.contains("recipe") || t.contains("ingredients")) return "Recipe";
    if (t.contains("idea") || t.contains("think")) return "Idea";
    if (t.contains("flight") || t.contains("hotel")) return "Travel";
    if (t.contains("total") || t.contains("amount") || t.contains("receipt")) return "Receipt";
    return "General";
  }

  void dispose() {
    _textRecognizer.close();
  }
}
