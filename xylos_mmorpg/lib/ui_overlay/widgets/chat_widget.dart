/// ChatWidget — real-time chat panel (world + faction channels)
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/constant/app_typography.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';
import 'package:xylos_mmorpg/core/services/nakama_service.dart';

class ChatWidget extends ConsumerStatefulWidget {
  const ChatWidget({super.key});

  @override
  ConsumerState<ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends ConsumerState<ChatWidget>
    with SingleTickerProviderStateMixin {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late TabController _tabCtrl;
  bool _sending = false;

  static const _channels = ['world', 'faction', 'local'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _channels.length, vsync: this);
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final channel = _channels[_tabCtrl.index];
      await NakamaService.instance.sendChatMessage(channel, text);
      _msgCtrl.clear();
    } catch (_) {
      // Add local fallback
      final player = ref.read(playerDataProvider);
      if (player != null) {
        ref.read(chatMessagesProvider.notifier).addLocalMessage(
          ChatMessage(
            username: player.username,
            text: text,
            channel: _channels[_tabCtrl.index],
            timestamp: DateTime.now(),
            factionId: player.factionId,
          ),
        );
        _msgCtrl.clear();
      }
    } finally {
      if (mounted) setState(() => _sending = false);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider);
    final channel  = _channels[_tabCtrl.index];
    final filtered = messages.where((m) => m.channel == channel).toList();

    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        color: AppColors.hudBackground,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.hudBorder),
      ),
      child: Column(
        children: [
          // Tab bar
          Container(
            height: 32,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.panelStroke)),
            ),
            child: TabBar(
              controller: _tabCtrl,
              labelStyle: AppTypography.caption.copyWith(fontSize: 10),
              labelColor: AppColors.info,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.info,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: _channels.map((c) => Tab(text: c.toUpperCase())).toList(),
            ),
          ),

          // Messages
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text('No messages yet', style: AppTypography.caption))
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _MessageBubble(msg: filtered[i]),
                  ),
          ),

          // Input
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.panelStroke)),
            ),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  style: AppTypography.chatMessage.copyWith(fontSize: 12),
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: AppTypography.caption,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm, vertical: 6),
                    filled: true,
                    fillColor: AppColors.backgroundPrimary,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: AppColors.panelStroke),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: AppColors.panelStroke),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: AppColors.info, width: 1),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: _sendMessage,
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.info.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(Icons.send, size: 14, color: AppColors.info),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage msg;
  const _MessageBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final factionColor = AppColors.getFactionColor(msg.factionId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(children: [
          TextSpan(
            text: '[${_timeStr(msg.timestamp)}] ',
            style: AppTypography.caption.copyWith(fontSize: 9),
          ),
          TextSpan(
            text: '${msg.username}: ',
            style: AppTypography.chatUsername.copyWith(
                fontSize: 11, color: factionColor),
          ),
          TextSpan(
            text: msg.text,
            style: AppTypography.chatMessage.copyWith(fontSize: 11),
          ),
        ]),
      ),
    );
  }

  String _timeStr(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
