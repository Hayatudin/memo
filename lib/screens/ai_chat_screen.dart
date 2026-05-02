import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../theme/app_theme.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../viewmodels/memory_viewmodel.dart';
import '../models/chat_message.dart';
import 'dart:ui';
import 'package:timeago/timeago.dart' as timeago;

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late stt.SpeechToText _speechToText;
  bool _isListening = false;
  bool _hasText = false;
  
  File? _attachedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _attachedImage = File(pickedFile.path));
    }
  }

  void _removeAttachedImage() {
    setState(() => _attachedImage = null);
  }

  @override
  void initState() {
    super.initState();
    _speechToText = stt.SpeechToText();
    _textController.addListener(() {
      final hasText = _textController.text.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty && _attachedImage == null) return;

    HapticFeedback.lightImpact();
    _textController.clear();
    final imagePath = _attachedImage?.path;
    setState(() {
      _attachedImage = null;
    });

    final memoryItems =
        Provider.of<MemoryViewModel>(context, listen: false).items;
    Provider.of<ChatViewModel>(context, listen: false)
        .sendMessage(text, memoryItems, imageUrl: imagePath);

    _scrollToBottom();

    // Scroll again after AI responds
    Future.delayed(const Duration(seconds: 2), _scrollToBottom);
  }

  void _toggleVoiceInput() async {
    HapticFeedback.mediumImpact();

    if (!_isListening) {
      bool available = await _speechToText.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (err) {
          if (mounted) setState(() => _isListening = false);
        },
      );

      if (available) {
        setState(() => _isListening = true);
        _speechToText.listen(
          onResult: (result) {
            if (mounted) {
              _textController.text = result.recognizedWords;
              _textController.selection = TextSelection.fromPosition(
                TextPosition(offset: _textController.text.length),
              );
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speechToText.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDarkMode(context);
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: dark ? Colors.black : AppTheme.lightBg,
      endDrawer: _buildSideMenu(),
      body: Container(
        color: dark ? Colors.black : AppTheme.lightBg,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Consumer<ChatViewModel>(
                  builder: (context, chatVM, child) {
                    if (chatVM.messages.isEmpty && !chatVM.isTyping) {
                      return _buildWelcomeState();
                    }
                    return _buildMessagesList(chatVM);
                  },
                ),
              ),
              Consumer<ChatViewModel>(
                builder: (context, chatVM, child) => _buildInputArea(chatVM),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final dark = AppTheme.isDarkMode(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF1C1C1E) : Colors.black.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppTheme.tp(context), size: 18),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _scaffoldKey.currentState?.openEndDrawer();
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF1C1C1E) : Colors.black.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.menu_rounded, color: AppTheme.tp(context), size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeState() {
    final dark = AppTheme.isDarkMode(context);
    return Center(
      child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dark ? const Color(0xFF141A08) : AppTheme.neonGreen.withOpacity(0.08),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dark ? const Color(0xFF2B3314) : AppTheme.neonGreen.withOpacity(0.15),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 40,
                        color: dark ? Colors.white : AppTheme.neonGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Your AI Memory assistant',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.tp(context),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ask me anything about your saved\nmemories, notes and Ideas',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.ts(context),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Row 1: Scrollable
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  _buildSuggestionChip('What did I save about coding?'),
                  const SizedBox(width: 8),
                  _buildSuggestionChip('Summarize my ideas'),
                  const SizedBox(width: 20),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Row 2: Scrollable
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  _buildSuggestionChip('Extract insights from the memory'),
                  const SizedBox(width: 8),
                  _buildSuggestionChip('Find my recent notes'),
                  const SizedBox(width: 8),
                  _buildSuggestionChip('What links did I save today?'),
                  const SizedBox(width: 20),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Row 3: Scrollable
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  _buildSuggestionChip('Give me best business Idea'),
                  const SizedBox(width: 8),
                  _buildSuggestionChip('Best website to Watch Anime'),
                  const SizedBox(width: 8),
                  _buildSuggestionChip('What is my latest thought?'),
                  const SizedBox(width: 20),
                ],
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    final dark = AppTheme.isDarkMode(context);
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _textController.text = text;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1C1C1E) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.ts(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMessagesList(ChatViewModel chatVM) {
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: chatVM.messages.length + (chatVM.isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == chatVM.messages.length && chatVM.isTyping) {
          return _buildTypingIndicator();
        }
        final message = chatVM.messages[index];
        return _MessageBubble(
          message: message,
          index: index,
        );
      },
    );
  }

  Widget _buildTypingIndicator() {
    final dark = AppTheme.isDarkMode(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 8, right: 80),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: dark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
            bottomLeft: Radius.circular(6),
          ),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: const _TypingDots(),
      ),
    );
  }

  Widget _buildInputArea(ChatViewModel chatVM) {
    final dark = AppTheme.isDarkMode(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
      color: dark ? Colors.black : AppTheme.lightBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image Preview Area
          if (_attachedImage != null)
            Stack(
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: FileImage(_attachedImage!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: -8,
                  right: -8,
                  child: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 16),
                    ),
                    onPressed: _removeAttachedImage,
                  ),
                ),
              ],
            ),
          Row(
            children: [
              // Text field pill
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: dark ? const Color(0xFF1C1C1E) : Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppTheme.border(context)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Row(
                    children: [
                      // Add (+) button
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: dark ? const Color(0xFF333333) : Colors.black.withOpacity(0.06),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_photo_alternate_rounded,
                            color: AppTheme.tp(context),
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Text input
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          focusNode: _focusNode,
                          style: TextStyle(
                            color: AppTheme.tp(context),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 4,
                          minLines: 1,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: 'Ask about your memories...',
                            hintStyle: TextStyle(
                              color: AppTheme.tt(context),
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      // Send button - appears when typing or has image
                      if (chatVM.isTyping)
                        GestureDetector(
                          onTap: chatVM.stopGeneration,
                          child: Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.stop_rounded,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                          ),
                        )
                      else if (_hasText || _attachedImage != null)
                        GestureDetector(
                          onTap: _sendMessage,
                          child: Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.neonGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.black,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Mic button (hide if typing)
              if (!chatVM.isTyping)
                GestureDetector(
                  onTap: _toggleVoiceInput,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF1C1C1E) : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.border(context)),
                    ),
                    child: Icon(
                      _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: _isListening ? AppTheme.neonGreen : AppTheme.tp(context),
                      size: 24,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSideMenu() {
    final dark = AppTheme.isDarkMode(context);
    return Drawer(
      backgroundColor: AppTheme.bg(context),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                  Provider.of<ChatViewModel>(context, listen: false).clearChat();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.neonGreen.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.neonGreen.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_rounded, color: AppTheme.neonGreen, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'New chat',
                        style: TextStyle(
                          color: AppTheme.neonGreen,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'History',
                style: TextStyle(
                  color: AppTheme.tt(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Consumer<ChatViewModel>(
                builder: (context, chatVM, child) {
                  if (chatVM.sessions.isEmpty) {
                    return Center(
                      child: Text('No previous chats', style: TextStyle(color: AppTheme.ts(context))),
                    );
                  }
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    itemCount: chatVM.sessions.length,
                    itemBuilder: (context, index) {
                      final session = chatVM.sessions[index];
                      return _buildHistoryItem(session.title, timeago.format(session.updatedAt), session.id);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(String title, String time, String sessionId) {
    return ListTile(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(context);
        Provider.of<ChatViewModel>(context, listen: false).loadSession(sessionId);
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      leading: Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.tt(context), size: 18),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppTheme.tp(context),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        time,
        style: TextStyle(
          color: AppTheme.ts(context),
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Animated message bubble with slide-in animation
class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final int index;

  const _MessageBubble({
    required this.message,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.only(
            top: 6,
            bottom: 6,
            left: isUser ? 60 : 0,
            right: isUser ? 0 : 60,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isUser
                ? AppTheme.neonGreen
                : (Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.06)
                    : Colors.black.withOpacity(0.04)),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(isUser ? 20 : 6),
              bottomRight: Radius.circular(isUser ? 6 : 20),
            ),
            border: isUser
                ? null
                : Border.all(color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.black.withOpacity(0.06)),
            boxShadow: isUser
                ? [
                    BoxShadow(
                      color: AppTheme.neonGreen.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.imageUrl != null && message.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: message.imageUrl!.startsWith('http')
                      ? Image.network(
                          message.imageUrl!,
                          width: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image_rounded),
                        )
                      : Image.file(
                          File(message.imageUrl!),
                          width: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image_rounded),
                        ),
                ),
                if (message.text.isNotEmpty) const SizedBox(height: 8),
              ],
              if (message.text.isNotEmpty)
                SelectableText(
                  message.text,
                  style: TextStyle(
                    color: isUser ? Colors.black : AppTheme.tp(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated typing indicator dots
class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      ),
    );
    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();

    // Staggered start
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 180), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _animations[i],
          builder: (context, child) {
            return Container(
              margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
              child: Transform.translate(
                offset: Offset(0, -4 * _animations[i].value),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.neonGreen
                        .withOpacity(0.4 + 0.6 * _animations[i].value),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
