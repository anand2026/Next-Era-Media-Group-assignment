import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme.dart';
import '../services/streams_provider.dart';
import '../models/stream_model.dart';
import '../../auth/services/auth_provider.dart';

class StreamPlayerScreen extends ConsumerStatefulWidget {
  final String streamId;

  const StreamPlayerScreen({super.key, required this.streamId});

  @override
  ConsumerState<StreamPlayerScreen> createState() => _StreamPlayerScreenState();
}

class _StreamPlayerScreenState extends ConsumerState<StreamPlayerScreen> {
  VideoPlayerController? _videoController;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isChatVisible = true;
  final _chatController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _incrementViewers();
  }

  Future<void> _incrementViewers() async {
    await ref.read(streamsServiceProvider).incrementViewerCount(widget.streamId);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _chatController.dispose();
    _scrollController.dispose();
    ref.read(streamsServiceProvider).decrementViewerCount(widget.streamId);
    super.dispose();
  }

  void _initializeVideo(String? url) {
    if (url == null || _videoController != null) return;

    _videoController = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _videoController?.play();
          _isPlaying = true;
        }
      });
  }

  void _togglePlayPause() {
    if (_videoController == null) return;
    setState(() {
      if (_videoController!.value.isPlaying) {
        _videoController!.pause();
        _isPlaying = false;
      } else {
        _videoController!.play();
        _isPlaying = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final stream = ref.watch(streamByIdProvider(widget.streamId));
    final chat = ref.watch(streamChatProvider(widget.streamId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: stream.when(
        data: (streamData) {
          if (streamData == null) {
            return const Center(child: Text('Stream not found'));
          }

          if (streamData.videoUrl != null) {
            _initializeVideo(streamData.videoUrl);
          }

          return SafeArea(
            child: Column(
              children: [
                // Video Player
                Expanded(
                  flex: _isChatVisible ? 5 : 10,
                  child: GestureDetector(
                    onTap: () => setState(() => _showControls = !_showControls),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Video or Placeholder
                        if (_videoController != null &&
                            _videoController!.value.isInitialized)
                          AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: VideoPlayer(_videoController!),
                          )
                        else if (streamData.thumbnailUrl != null)
                          CachedNetworkImage(
                            imageUrl: streamData.thumbnailUrl!,
                            fit: BoxFit.cover,
                          )
                        else
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppTheme.cardGradient,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.live_tv,
                                size: 64,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),

                        // Controls Overlay
                        if (_showControls)
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.7),
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.7),
                                ],
                              ),
                            ),
                            child: Column(
                              children: [
                                // Top bar
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.arrow_back),
                                        color: Colors.white,
                                        onPressed: () => context.pop(),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              streamData.title ?? 'Live Stream',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (streamData.teamName != null)
                                              Text(
                                                streamData.teamName!,
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (streamData.isLive == true)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.live,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.circle, size: 8, color: Colors.white),
                                              SizedBox(width: 6),
                                              Text(
                                                'LIVE',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                // Play button
                                IconButton(
                                  iconSize: 64,
                                  icon: Icon(
                                    _isPlaying ? Icons.pause_circle : Icons.play_circle,
                                    color: Colors.white,
                                  ),
                                  onPressed: _togglePlayPause,
                                ),
                                const Spacer(),
                                // Bottom bar
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.visibility,
                                        color: Colors.white70,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${streamData.viewerCount ?? 0} watching',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: Icon(
                                          _isChatVisible
                                              ? Icons.chat_bubble
                                              : Icons.chat_bubble_outline,
                                          color: Colors.white,
                                        ),
                                        onPressed: () {
                                          setState(() => _isChatVisible = !_isChatVisible);
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.share, color: Colors.white),
                                        onPressed: () {
                                          _shareStream(streamData);
                                        },
                                      ),
                                      if (streamData.eventId != null)
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: AppTheme.goldGradient,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              onTap: () => context.push(
                                                '/events/${streamData.eventId}',
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 8,
                                                ),
                                                child: Text(
                                                  'PLACE BET',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Chat Section
                if (_isChatVisible)
                  Expanded(
                    flex: 5,
                    child: Container(
                      color: AppTheme.background,
                      child: Column(
                        children: [
                          // Chat header
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              border: Border(
                                bottom: BorderSide(
                                  color: AppTheme.surfaceLight,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 18,
                                  color: AppTheme.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Live Chat',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () {
                                    setState(() => _isChatVisible = false);
                                  },
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ),
                          // Chat messages
                          Expanded(
                            child: chat.when(
                              data: (messages) {
                                if (messages.isEmpty) {
                                  return const Center(
                                    child: Text(
                                      'No messages yet. Start the conversation!',
                                      style: TextStyle(color: AppTheme.textMuted),
                                    ),
                                  );
                                }
                                return ListView.builder(
                                  controller: _scrollController,
                                  reverse: true,
                                  padding: const EdgeInsets.all(16),
                                  itemCount: messages.length,
                                  itemBuilder: (context, index) {
                                    return _buildChatMessage(messages[index]);
                                  },
                                );
                              },
                              loading: () => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              error: (_, __) => const Center(
                                child: Text('Failed to load chat'),
                              ),
                            ),
                          ),
                          // Chat input
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              border: Border(
                                top: BorderSide(
                                  color: AppTheme.surfaceLight,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _chatController,
                                    decoration: InputDecoration(
                                      hintText: 'Type a message...',
                                      filled: true,
                                      fillColor: AppTheme.surfaceLight,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.send, color: Colors.white),
                                    onPressed: _sendMessage,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Failed to load stream'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatMessage(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.surfaceLight,
            backgroundImage: message.userPhoto != null
                ? CachedNetworkImageProvider(message.userPhoto!)
                : null,
            child: message.userPhoto == null
                ? Text(
                    message.userName?.substring(0, 1) ?? 'U',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.userName ?? 'User',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message.text ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    if (_chatController.text.trim().isEmpty) return;

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    final userData = await ref.read(authServiceProvider).getCurrentUserData();

    final message = ChatMessage(
      uid: user.uid,
      userName: userData?.displayName ?? user.displayName ?? 'User',
      userPhoto: userData?.photoUrl ?? user.photoURL,
      text: _chatController.text.trim(),
      createdAt: DateTime.now(),
    );

    await ref.read(streamsServiceProvider).sendChatMessage(
      widget.streamId,
      message,
    );

    _chatController.clear();
  }

  void _shareStream(StreamModel stream) {
    final shareText = '''
🎮 ${stream.title ?? 'Live Stream'}

${stream.isLive == true ? '🔴 LIVE NOW!' : '📅 Upcoming Stream'}
${stream.viewerCount != null ? '👥 ${stream.viewerCount} watching' : ''}

Join me on Next Era Betting - Win but Never Lose!

Watch now: https://nextErabetting.com/streams/${stream.id}
''';

    Share.share(
      shareText,
      subject: stream.title ?? 'Check out this stream!',
    );
  }
}
