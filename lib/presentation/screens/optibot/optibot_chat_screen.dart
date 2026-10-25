import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/ai/optibot_engine.dart';

class OptiBotChatScreen extends ConsumerStatefulWidget {
  const OptiBotChatScreen({super.key});

  @override
  ConsumerState<OptiBotChatScreen> createState() => _OptiBotChatScreenState();
}

class _OptiBotChatScreenState extends ConsumerState<OptiBotChatScreen> {
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  final ChatUser _botUser = ChatUser(
    id: 'optibot',
    firstName: 'OptiBot',
  );
  final ChatUser _studentUser = ChatUser(id: 'student', firstName: 'You');

  @override
  void initState() {
    super.initState();
    _initOptiBot();
  }

  Future<void> _initOptiBot() async {
    await OptiBotEngine.instance.initialize(
      studentName: 'Student',
      difficultyBand: 1,
      personality: 'friendly',
    );

    // Send greeting
    final greeting = OptiBotEngine.instance.getDailyTip();
    final welcomeMsg = ChatMessage(
      user: _botUser,
      createdAt: DateTime.now(),
      text: '👋 Hi! I\'m **OptiBot**, your AI optometry teacher!\n\nI\'m 100% offline — no internet needed. I\'m here to teach you, test you, and help you master transposition.\n\n💡 *Tip of the day:* $greeting\n\nAsk me anything, say **"test me"** to start a quiz, or **"explain transposition"** to begin learning!',
    );

    if (mounted) {
      setState(() => _messages.insert(0, welcomeMsg));
    }
  }

  Future<void> _handleSend(ChatMessage message) async {
    setState(() {
      _messages.insert(0, message);
      _isTyping = true;
    });

    // Simulate typing delay for realism
    await Future.delayed(const Duration(milliseconds: 600));

    final responses = await OptiBotEngine.instance.respond(message.text);

    if (mounted) {
      setState(() {
        _isTyping = false;
        for (final resp in responses.reversed) {
          _messages.insert(
            0,
            ChatMessage(user: _botUser, createdAt: resp.timestamp, text: resp.text),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Text('OB', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Poppins')),
          ),
          SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('OptiBot', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
            Text('Your AI Teacher • Always Offline', style: TextStyle(fontSize: 11, color: Colors.white70, fontFamily: 'Poppins')),
          ]),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.tips_and_updates_outlined),
            tooltip: 'Daily Tip',
            onPressed: () {
              setState(() {
                _messages.insert(0, ChatMessage(
                  user: _botUser,
                  createdAt: DateTime.now(),
                  text: '💡 **Today\'s Tip:**\n${OptiBotEngine.instance.getDailyTip()}',
                ));
              });
            },
          ),
        ],
      ),
      body: Column(children: [
        // Quick-action chips
        Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              _quickChip('🧪 Test me', 'test me'),
              _quickChip('📚 Explain transposition', 'explain transposition'),
              _quickChip('✏️ Show example', 'show me an example'),
              _quickChip('💊 Why axis 90°?', 'why do we rotate the axis by 90?'),
              _quickChip('🏥 Clinical use?', 'what is the clinical importance of transposition?'),
            ]),
          ),
        ),
        Expanded(
          child: DashChat(
            currentUser: _studentUser,
            onSend: _handleSend,
            messages: _messages,
            typingUsers: _isTyping ? [_botUser] : [],
            inputOptions: InputOptions(
              inputDecoration: InputDecoration(
                hintText: 'Ask OptiBot anything...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              sendButtonBuilder: (onSend) => IconButton(
                onPressed: onSend,
                icon: const Icon(Icons.send_rounded),
                color: AppColors.primary,
              ),
            ),
            messageOptions: MessageOptions(
              currentUserContainerColor: AppColors.primary,
              containerColor: isDark ? AppColors.cardDark : Colors.white,
              textColor: isDark ? Colors.white : Colors.black87,
              currentUserTextColor: Colors.white,
              showTime: false,
              borderRadius: 16,
            ),
          ),
        ),
      ]),
    );
  }

  Widget _quickChip(String label, String message) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label, style: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
        onPressed: () {
          _handleSend(ChatMessage(user: _studentUser, createdAt: DateTime.now(), text: message));
        },
        backgroundColor: AppColors.primaryLight.withValues(alpha: 0.12),
        side: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.3)),
      ),
    );
  }
}
