import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../theme/app_theme.dart';

class VoiceAssistantButton extends StatefulWidget {
  final VoidCallback onSaveCommand;
  final VoidCallback onSearchCommand;

  const VoiceAssistantButton({
    super.key,
    required this.onSaveCommand,
    required this.onSearchCommand,
  });

  @override
  State<VoiceAssistantButton> createState() => _VoiceAssistantButtonState();
}

class _VoiceAssistantButtonState extends State<VoiceAssistantButton>
    with SingleTickerProviderStateMixin {
  late stt.SpeechToText _speechToText;
  bool _isListening = false;
  String _lastWords = '';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _speechToText = stt.SpeechToText();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _listen() async {
    HapticFeedback.mediumImpact();

    if (!_isListening) {
      bool available = await _speechToText.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
            _processCommand(_lastWords);
          }
        },
        onError: (errorNotification) {
          if (mounted) setState(() => _isListening = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${errorNotification.errorMsg}',
                    style: const TextStyle(color: AppTheme.textPrimary)),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                backgroundColor: AppTheme.darkCard,
              ),
            );
          }
        },
      );

      if (available) {
        setState(() => _isListening = true);
        _speechToText.listen(
          onResult: (result) {
            if (mounted) {
              setState(() {
                _lastWords = result.recognizedWords;
              });
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speechToText.stop();
    }
  }

  void _processCommand(String text) {
    if (text.isEmpty) return;

    final lower = text.toLowerCase();
    if (lower.contains('save')) {
      HapticFeedback.heavyImpact();
      widget.onSaveCommand();
    } else if (lower.contains('search')) {
      HapticFeedback.heavyImpact();
      widget.onSearchCommand();
    } else {
      HapticFeedback.lightImpact();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Command not recognized. Try "Save" or "Search"',
                style: TextStyle(color: AppTheme.textPrimary)),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            backgroundColor: AppTheme.darkCard,
          ),
        );
      }
    }
    _lastWords = '';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Show live transcription text bubble
        if (_isListening && _lastWords.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Text(
              _lastWords,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: _isListening
                    ? [
                        BoxShadow(
                          color: AppTheme.neonGreen.withOpacity(
                            0.35 * _pulseAnimation.value,
                          ),
                          blurRadius: 24 * _pulseAnimation.value,
                          spreadRadius: 8 * _pulseAnimation.value,
                        ),
                      ]
                    : null,
              ),
              child: AnimatedScale(
                scale: _isListening ? 1.0 + (0.08 * _pulseAnimation.value) : 1.0,
                duration: const Duration(milliseconds: 200),
                child: FloatingActionButton(
                  heroTag: 'voice_assistant',
                  onPressed: _listen,
                  elevation: _isListening ? 8 : 0,
                  backgroundColor: _isListening ? AppTheme.neonGreen : AppTheme.darkCard,
                  foregroundColor: _isListening ? Colors.black : AppTheme.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none_rounded,
                      key: ValueKey(_isListening),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
