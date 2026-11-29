import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/ai/optibot_engine.dart';
import '../../providers/student_provider.dart';
import '../../providers/settings_provider.dart';

class OptiBotChatScreen extends ConsumerStatefulWidget {
  final String? initialPrompt;
  const OptiBotChatScreen({super.key, this.initialPrompt});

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
    final student = ref.read(studentProvider);
    final settings = ref.read(settingsProvider);

    await OptiBotEngine.instance.initialize(
      studentName: student.name.isNotEmpty ? student.name : 'Student',
      difficultyBand: student.difficultyBand,
      personality: settings.optibotPersonality,
    );

    // Send personalized greeting
    final greeting = OptiBotEngine.instance.getDailyTip();
    final displayName = student.name.isNotEmpty ? student.name : 'Colleague';
    
    final welcomeMsg = ChatMessage(
      user: _botUser,
      createdAt: DateTime.now(),
      text: '👋 Hi **$displayName**! I\'m **OptiBot**, your AI Clinical Optometry Mentor!\n\n'
          'I run 100% offline with zero latency. I can:\n'
          '• **Analyze any prescription** (e.g. `+2.00 / -1.50 x 90`)\n'
          '• **Evaluate Keratometry K readings** (e.g. `43.00 @ 180 / 44.50 @ 90`)\n'
          '• **Run Socratic clinical mystery cases** with interactive choices\n'
          '• Test your speed on board-exam optical problems\n\n'
          '💡 *Tip of the day:* $greeting\n\n'
          'Select an option below or type any prescription or question!',
      customProperties: {
        'options': [
          const OptiBotChoiceOption(label: '🎯 Socratic Case Mystery', payload: 'start clinical mystery', iconEmoji: '🎯'),
          const OptiBotChoiceOption(label: '⚡ Test My Speed', payload: 'test me', iconEmoji: '⚡'),
          const OptiBotChoiceOption(label: '👁️ K Readings & Astigmatism', payload: 'explain keratometry', iconEmoji: '👁️'),
          const OptiBotChoiceOption(label: '📐 Transposition Laws', payload: 'explain transposition', iconEmoji: '📐'),
        ],
      },
    );

    if (mounted) {
      setState(() => _messages.insert(0, welcomeMsg));

      // If routed with an initial prompt from another screen (e.g. Calculator)
      if (widget.initialPrompt != null && widget.initialPrompt!.trim().isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 300), () {
          _handleSend(ChatMessage(
            user: _studentUser,
            createdAt: DateTime.now(),
            text: widget.initialPrompt!,
          ));
        });
      }
    }
  }

  Future<void> _handleSend(ChatMessage message) async {
    setState(() {
      _messages.insert(0, message);
      _isTyping = true;
    });

    // Simulate typing delay for realism
    await Future.delayed(const Duration(milliseconds: 450));

    final responses = await OptiBotEngine.instance.respond(message.text);

    if (mounted) {
      setState(() {
        _isTyping = false;
        for (final resp in responses.reversed) {
          _messages.insert(
            0,
            ChatMessage(
              user: _botUser,
              createdAt: resp.timestamp,
              text: resp.text,
              customProperties: resp.options != null && resp.options!.isNotEmpty
                  ? {'options': resp.options}
                  : null,
            ),
          );
        }
      });
    }
  }

  void _onOptionSelected(OptiBotChoiceOption option) {
    HapticFeedback.selectionClick();
    if (option.routeToOpen != null && option.routeToOpen!.isNotEmpty) {
      context.push(option.routeToOpen!);
    } else {
      _handleSend(ChatMessage(
        user: _studentUser,
        createdAt: DateTime.now(),
        text: option.payload,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: Text(
                'OB',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OptiBot AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                Text('Socratic Neuro-Symbolic Engine • Offline', style: TextStyle(fontSize: 10.5, color: Colors.white70, fontFamily: 'Poppins')),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tips_and_updates_outlined),
            tooltip: 'Daily Tip',
            onPressed: () {
              setState(() {
                _messages.insert(
                  0,
                  ChatMessage(
                    user: _botUser,
                    createdAt: DateTime.now(),
                    text: '💡 **Today\'s Clinical Pearl:**\n\n${OptiBotEngine.instance.getDailyTip()}',
                  ),
                );
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Quick-Launcher Bar
          Container(
            color: isDark ? AppColors.surfaceDark : AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _quickLauncherChip('📚 3 Golden Rules', 'explain the 3 golden rules of transposition', isDark),
                  _quickLauncherChip('📖 How to Read Rx', 'explain how to read an eye prescription', isDark),
                  _quickLauncherChip('👁️ Dual-Eye OD/OS', 'explain dual eye transposition', isDark),
                  _quickLauncherChip('🎯 Mystery Case', 'start clinical mystery', isDark),
                  _quickLauncherChip('⚡ Test Me', 'test me', isDark),
                  _quickLauncherChip('👁️ K Readings & Javal', 'explain keratometry', isDark),
                  _quickLauncherChip('📐 Transposition Rules', 'explain transposition', isDark),
                  _quickLauncherChip('🔺 Prentice\'s Prism', 'explain prentice rule', isDark),
                  _quickLauncherChip('📏 BVD Vertex', 'explain vertex distance', isDark),
                  _quickLauncherChip('🔬 ANSI Z80.1', 'explain ansi tolerance', isDark),
                ],
              ),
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
                  hintText: 'Ask or type an Rx (e.g. +2.00 / -1.50 x 90)...',
                  hintStyle: const TextStyle(fontSize: 13, fontFamily: 'Poppins'),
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
                borderRadius: 18,
                bottom: (message, previousMessage, nextMessage) {
                  final rawOptions = message.customProperties?['options'];
                  if (rawOptions == null || rawOptions is! List) return const SizedBox.shrink();

                  final options = rawOptions.whereType<OptiBotChoiceOption>().toList();
                  if (options.isEmpty) return const SizedBox.shrink();

                  return Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: options.map((opt) {
                        final isRoute = opt.routeToOpen != null;
                        return InkWell(
                          onTap: () => _onOptionSelected(opt),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: isRoute
                                  ? AppColors.primary.withValues(alpha: isDark ? 0.35 : 0.12)
                                  : (isDark ? Colors.white12 : Colors.grey.shade100),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isRoute ? AppColors.primary : (isDark ? Colors.white24 : Colors.grey.shade300),
                                width: isRoute ? 1.2 : 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (opt.iconEmoji != null) ...[
                                  Text(opt.iconEmoji!, style: const TextStyle(fontSize: 13)),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  opt.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    fontWeight: isRoute ? FontWeight.bold : FontWeight.w500,
                                    color: isRoute
                                        ? AppColors.primary
                                        : (isDark ? Colors.white : Colors.black87),
                                  ),
                                ),
                                if (isRoute) ...[
                                  const SizedBox(width: 4),
                                  const Icon(Icons.arrow_outward_rounded, size: 13, color: AppColors.primary),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickLauncherChip(String label, String message, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        backgroundColor: isDark ? const Color(0xFF222638) : Colors.grey.shade100,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        label: Text(
          label,
          style: const TextStyle(fontSize: 11.5, fontFamily: 'Poppins', fontWeight: FontWeight.w500),
        ),
        onPressed: () {
          HapticFeedback.selectionClick();
          _handleSend(ChatMessage(user: _studentUser, createdAt: DateTime.now(), text: message));
        },
      ),
    );
  }
}
