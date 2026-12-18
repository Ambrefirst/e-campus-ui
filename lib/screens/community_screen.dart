import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../theme.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _postController = TextEditingController();
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  String _selectedAudience = 'campus';
  String? _animatingHeartPostId;

  @override
  void dispose() {
    _postController.dispose();
    _replyController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _triggerDoubleTapLike(AppState state, String postId) {
    setState(() => _animatingHeartPostId = postId);
    state.toggleLikePost(postId);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _animatingHeartPostId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        if (scrollNotification is UserScrollNotification) {
          if (scrollNotification.direction == ScrollDirection.reverse) {
            state.setAppBarVisibility(false);
          } else if (scrollNotification.direction == ScrollDirection.forward) {
            state.setAppBarVisibility(true);
          }
        }
        return false;
      },
      child: AnimatedFadeSlide(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Heading (Wrapped in Expanded to prevent right overflow)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Communauté', style: TextStyle(fontFamily: 'Georgia', fontSize: 26, fontWeight: FontWeight.w600, color: Color(0xFF25303D))),
                        SizedBox(height: 4),
                        Text('Le fil des étudiants et vos messageries de classe et directes.', style: TextStyle(color: EcampusColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Messenger Floating Bubble Icon
                  GestureDetector(
                    onTap: () => state.setCommunityPanel(state.communityPanel == 'posts' ? 'messages' : 'posts'),
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: state.communityPanel == 'messages' ? EcampusColors.wine : EcampusColors.wineSoft,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: EcampusColors.wine.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        state.communityPanel == 'messages' ? Icons.forum_rounded : Icons.chat_bubble_outline_rounded,
                        color: state.communityPanel == 'messages' ? Colors.white : EcampusColors.wineDeep,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Main Segmented View Toggle (Fil vs Messages)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: EcampusColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EcampusColors.line),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => state.setCommunityPanel('posts'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: state.communityPanel == 'posts' ? EcampusColors.wine : Colors.transparent,
                          ),
                          child: Text(
                            'Fil communautaire',
                            style: TextStyle(
                              color: state.communityPanel == 'posts' ? Colors.white : EcampusColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: InkWell(
                        onTap: () => state.setCommunityPanel('messages'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: state.communityPanel == 'messages' ? EcampusColors.wine : Colors.transparent,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Messages',
                                style: TextStyle(
                                  color: state.communityPanel == 'messages' ? Colors.white : EcampusColors.muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: state.communityPanel == 'messages' ? Colors.white : EcampusColors.redBadge,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '3',
                                  style: TextStyle(
                                    color: state.communityPanel == 'messages' ? EcampusColors.wine : Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (state.communityPanel == 'posts') ...[
                // Filter chips
                Row(
                  children: [
                    _filterChip(context, 'Pour toi', 'all', state.communityFilter == 'all'),
                    const SizedBox(width: 8),
                    _filterChip(context, 'Mes classes', 'class', state.communityFilter == 'class'),
                    const SizedBox(width: 8),
                    _filterChip(context, 'Campus', 'campus', state.communityFilter == 'campus'),
                  ],
                ),
                const SizedBox(height: 16),

                // Liquid Glass Post Composer
                GlassContainer(
                  padding: const EdgeInsets.all(16),
                  borderRadius: 16,
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFE4D7C3), width: 1.5),
                              shape: BoxShape.circle,
                              color: const Color(0xFFF3EADC),
                            ),
                            child: Text(state.initials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _postController,
                              maxLines: 3,
                              maxLength: 500,
                              decoration: const InputDecoration(
                                hintText: 'Une question, un bon plan, une pensée…',
                                hintStyle: TextStyle(color: EcampusColors.muted, fontSize: 13),
                                border: InputBorder.none,
                                counterText: '',
                              ),
                              style: const TextStyle(fontSize: 13, color: EcampusColors.ink),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: Color(0xFFE8E3D9)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.public, size: 16, color: EcampusColors.muted),
                              const SizedBox(width: 4),
                              DropdownButton<String>(
                                value: _selectedAudience,
                                isDense: true,
                                underline: const SizedBox(),
                                style: const TextStyle(color: EcampusColors.muted, fontSize: 11, fontWeight: FontWeight.w500),
                                items: const [
                                  DropdownMenuItem(value: 'campus', child: Text('Étudiants eCampus')),
                                  DropdownMenuItem(value: 'class', child: Text('Ma classe · G1')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedAudience = val);
                                },
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              if (_postController.text.trim().isNotEmpty) {
                                state.addPost(_postController.text.trim(), _selectedAudience);
                                _postController.clear();
                                showFacebookToast(
                                  context,
                                  text: 'Publication partagée avec le campus.',
                                  onActionTap: () => state.setCommunityPanel('posts'),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: EcampusColors.wine,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 36),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            icon: const Icon(Icons.send_rounded, size: 14),
                            label: const Text('Publier', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Posts list (Filter out hidden posts)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.posts.where((p) {
                    if (state.hiddenPostIds.contains(p.id)) return false;
                    if (state.communityFilter == 'all') return true;
                    return p.feedScope == state.communityFilter;
                  }).length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final filteredPosts = state.posts.where((p) {
                      if (state.hiddenPostIds.contains(p.id)) return false;
                      if (state.communityFilter == 'all') return true;
                      return p.feedScope == state.communityFilter;
                    }).toList();
                    final post = filteredPosts[index];
                    final isLiked = state.likedPostIds.contains(post.id);
                    final isSaved = state.savedPostIds.contains(post.id);

                    return GestureDetector(
                      onDoubleTap: () => _triggerDoubleTapLike(state, post.id),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          GlassContainer(
                            padding: const EdgeInsets.all(16),
                            borderRadius: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: const Color(0xFFE4D7C3), width: 1.5),
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFF3EADC),
                                      ),
                                      child: Text(post.authorInitials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(post.authorName, style: const TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 2),
                                          Text(post.authorMeta, style: const TextStyle(color: EcampusColors.muted, fontSize: 11)),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_horiz, size: 18, color: EcampusColors.muted),
                                      onSelected: (val) {
                                        if (val == 'hide') {
                                          state.hidePost(post.id);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Publication masquée.'), duration: Duration(seconds: 1)),
                                          );
                                        }
                                      },
                                      itemBuilder: (ctx) => [
                                        const PopupMenuItem(value: 'hide', child: Text('Masquer ce post', style: TextStyle(fontSize: 12))),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(post.copy, style: const TextStyle(color: Color(0xFF354049), fontSize: 13, height: 1.5)),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: const Color(0xFFF0EDF4)),
                                  child: Text(post.topic, style: const TextStyle(color: Color(0xFF6B6177), fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(height: 14),
                                const Divider(height: 1, color: Color(0xFFF0EDE7)),
                                const SizedBox(height: 10),
                                // Overflow-safe responsive Action Row
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    _socialActionButton(
                                      isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                      isLiked ? 'Aimé' : 'Utile',
                                      isLiked ? EcampusColors.redBadge : const Color(0xFF6E7880),
                                      () => state.toggleLikePost(post.id),
                                    ),
                                    _socialActionButton(Icons.mode_comment_outlined, '${post.replyCount} réponses', const Color(0xFF6E7880), () {}),
                                    // Bookmark ribbon button
                                    GestureDetector(
                                      onTap: () {
                                        state.toggleSavePost(post.id);
                                        showFacebookToast(
                                          context,
                                          text: 'Enregistré.',
                                          onActionTap: () {
                                            state.setScreen('profile');
                                          },
                                        );
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                            size: 18,
                                            color: isSaved ? EcampusColors.wine : const Color(0xFF6E7880),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            isSaved ? 'Enregistré' : 'Enregistrer',
                                            style: TextStyle(
                                              color: isSaved ? EcampusColors.wine : const Color(0xFF6E7880),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.flag_outlined, size: 16, color: Color(0xFF8E7772)),
                                      onPressed: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Publication signalée'), duration: Duration(seconds: 1)),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Animated Double-Tap Heart Overlay (Instagram style)
                          if (_animatingHeartPostId == post.id)
                            TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 400),
                              tween: Tween(begin: 0.5, end: 1.4),
                              builder: (context, scale, child) {
                                return Transform.scale(
                                  scale: scale,
                                  child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 70),
                                );
                              },
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ] else ...[
                // Messages Panel
                Container(
                  padding: const EdgeInsets.all(4),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(border: Border.all(color: EcampusColors.line), borderRadius: BorderRadius.circular(10), color: EcampusColors.surface),
                  child: Row(
                    children: [
                      _messageTabBtn(context, 'Conversations · ${state.conversations.length}', 'inbox', state.messageView == 'inbox'),
                      _messageTabBtn(context, 'Demandes · ${state.friendRequests.length}', 'requests', state.messageView == 'requests'),
                    ],
                  ),
                ),
                if (state.messageView == 'inbox') ...[
                  if (state.activeConversationId == null || state.activeConversationId!.isEmpty)
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.conversations.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final conv = state.conversations[index];
                        return GlassContainer(
                          borderRadius: 12,
                          padding: const EdgeInsets.all(14),
                          child: InkWell(
                            onTap: () => state.openConversation(conv.id),
                            child: Row(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFF3EADC)),
                                      child: Text(conv.avatar, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 1.5),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(conv.title, style: const TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                                          if (conv.unread) ...[
                                            const SizedBox(width: 6),
                                            Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: EcampusColors.redBadge)),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(conv.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: EcampusColors.muted, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Text(conv.time, style: const TextStyle(color: EcampusColors.muted, fontSize: 10)),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  else ...[
                    // Active Thread View with auto-scroll and Typing Indicator
                    GlassContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () => state.openConversation(''),
                                child: const Row(
                                  children: [
                                    Icon(Icons.arrow_back, size: 16, color: EcampusColors.wine),
                                    SizedBox(width: 4),
                                    Text('Conversations', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                state.conversations.firstWhere((c) => c.id == state.activeConversationId).title,
                                style: const TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: EcampusColors.line),
                          const SizedBox(height: 10),
                          Container(
                            height: 280,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ListView(
                              controller: _chatScrollController,
                              children: state.conversations
                                  .firstWhere((c) => c.id == state.activeConversationId)
                                  .messages
                                  .map((msg) {
                                return Align(
                                  alignment: msg.isMine ? Alignment.centerRight : Alignment.centerLeft,
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    constraints: const BoxConstraints(maxWidth: 260),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      color: msg.isMine ? EcampusColors.wine : const Color(0xFFF0EDE6),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (msg.isMine ? EcampusColors.wine : Colors.black).withValues(alpha: 0.05),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          msg.text,
                                          style: TextStyle(color: msg.isMine ? Colors.white : const Color(0xFF354049), fontSize: 12, height: 1.4),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          msg.time,
                                          style: TextStyle(color: (msg.isMine ? Colors.white : const Color(0xFF354049)).withValues(alpha: 0.7), fontSize: 9),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _replyController,
                                  onSubmitted: (_) {
                                    if (_replyController.text.trim().isNotEmpty) {
                                      state.sendThreadMessage(state.activeConversationId!, _replyController.text.trim());
                                      _replyController.clear();
                                      _scrollToBottom();
                                    }
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Écrire un message…',
                                    hintStyle: const TextStyle(fontSize: 12, color: EcampusColors.muted),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                                    filled: true,
                                    fillColor: const Color(0xFFF4F0E6),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  ),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () {
                                  if (_replyController.text.trim().isNotEmpty) {
                                    state.sendThreadMessage(state.activeConversationId!, _replyController.text.trim());
                                    _replyController.clear();
                                    _scrollToBottom();
                                  }
                                },
                                icon: const Icon(Icons.send_rounded, color: EcampusColors.wine, size: 22),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ] else ...[
                  // Requests view
                  if (state.friendRequests.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Aucune demande en attente.', style: TextStyle(color: EcampusColors.muted, fontSize: 12))),
                    )
                  else
                    Column(
                      children: state.friendRequests.map((req) {
                        return GlassContainer(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          borderRadius: 14,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFF3EADC)),
                                    child: Text(req.authorInitials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(req.authorName, style: const TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                                      Text(req.authorMeta, style: const TextStyle(color: EcampusColors.muted, fontSize: 11)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: EcampusColors.blueSoft),
                                child: Text(req.kind, style: const TextStyle(color: Color(0xFF64788A), fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(height: 10),
                              Text(req.copy, style: const TextStyle(color: Color(0xFF59646C), fontSize: 12, height: 1.5)),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      state.ignoreFriendRequest(req);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Demande ignorée.'), duration: Duration(seconds: 1)),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                                    child: const Text('Ignorer', style: TextStyle(fontSize: 11)),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      state.acceptFriendRequest(req);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Demande acceptée ! La conversation est ouverte.'), duration: Duration(seconds: 2)),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: EcampusColors.wine,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                    child: const Text('Accepter', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _filterChip(BuildContext context, String label, String filterKey, bool isSelected) {
    final state = context.read<AppState>();
    return InkWell(
      onTap: () => state.setCommunityFilter(filterKey),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: isSelected ? const Color(0xFFDFCACA) : EcampusColors.line),
          borderRadius: BorderRadius.circular(16),
          color: isSelected ? EcampusColors.wineSoft : EcampusColors.surface,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? EcampusColors.wineDeep : EcampusColors.muted,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _messageTabBtn(BuildContext context, String label, String viewKey, bool isSelected) {
    final state = context.read<AppState>();
    return Expanded(
      child: InkWell(
        onTap: () => state.setMessageView(viewKey),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isSelected ? EcampusColors.wineSoft : Colors.transparent,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? EcampusColors.wineDeep : EcampusColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
