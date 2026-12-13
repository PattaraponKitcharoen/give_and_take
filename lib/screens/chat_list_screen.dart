import 'package:flutter/material.dart';
import '../widgets/ui/segmented_filter_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/auth_repository.dart';
import '../cubits/chat_list/chat_list_cubit.dart';
import '../cubits/chat_list/chat_list_state.dart';
import '../repositories/chat_repository.dart';
import '../repositories/user_repository.dart';
import '../models/chat_room_model.dart';
import 'chat_screen.dart';
import '../widgets/ui/skeleton.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/app_dialog.dart';
import '../widgets/ui/empty_state.dart';
import '../widgets/ui/coach_tour.dart';
import '../onboarding/tours.dart';
import '../cubits/onboarding/onboarding_cubit.dart';
import '../l10n/l10n.dart';
import '../l10n/system_messages.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String get currentUserId =>
      context.read<AuthRepository>().currentUser?.uid ?? '';
  final Color tealColor = AppColors.primary;

  String _selectedFilter = 'All'; // ตัวกรองสถานะแชท

  // Search lives behind the magnifier in the header; tapping it expands a
  // field over the title, closing it clears the query.
  bool _searching = false;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searching = true);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _searchFocus.requestFocus());
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocus.unfocus();
    setState(() {
      _searching = false;
      _query = '';
    });
  }

  Widget _buildHeaderTitle() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      // The field grows out from the right, where the magnifier was.
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SizeTransition(
          sizeFactor: animation,
          axis: Axis.horizontal,
          alignment: Alignment.centerRight,
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerRight,
        children: [...previous, if (current != null) current],
      ),
      child: _searching
          ? Container(
              key: const ValueKey('search'),
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.hairline),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded,
                      size: 20, color: AppColors.inkSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocus,
                      style: AppText.body,
                      textInputAction: TextInputAction.search,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      decoration: InputDecoration(
                        hintText: context.l10n.searchConversations,
                        isDense: true,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Align(
              key: const ValueKey('title'),
              alignment: Alignment.centerLeft,
              child: Text(context.l10n.messages, style: AppText.title),
            ),
    );
  }

  String _formatTimestamp(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0 && date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1 || (diff.inDays == 0 && date.day != now.day)) {
      return context.l10n.yesterday;
    } else {
      return '${date.day}/${date.month}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatListCubit(
          repository: context.read<ChatRepository>(),
          userRepository: context.read<UserRepository>())
        ..listenToChatRooms(currentUserId),
      child: Scaffold(
        appBar: AppBar(
          title: _buildHeaderTitle(),
          centerTitle: false,
          titleSpacing: AppSpace.page,
          actions: [
            IconButton(
              onPressed: _searching ? _closeSearch : _openSearch,
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, a) => RotationTransition(
                    turns: Tween(begin: 0.75, end: 1.0).animate(a),
                    child: FadeTransition(opacity: a, child: child)),
                child: Icon(
                  _searching ? Icons.close_rounded : Icons.search_rounded,
                  key: ValueKey(_searching),
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoachTarget(id: 'chats.filters', child: _buildFilterTabs()),
            const SizedBox(height: 8),
            Expanded(
              child: BlocBuilder<ChatListCubit, ChatListState>(
                builder: (context, state) {
                  if (state is ChatListInitial || state is ChatListLoading) {
                    return const ListRowSkeleton(
                        leadingSize: 64,
                        padding: EdgeInsets.symmetric(
                            horizontal: AppSpace.page, vertical: 4));
                  }
                  if (state is ChatListError) {
                    return Center(
                        child: Text(context.l10n.errorNewline(state.error),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.danger)));
                  }
                  if (state is ChatListLoaded) {
                    List<ChatListItem> items = state.items;

                    if (_selectedFilter == 'Unread') {
                      items = items.where((item) => item.isUnread).toList();
                    } else if (_selectedFilter == 'Completed') {
                      items = items
                          .where((item) => item.status == 'completed')
                          .toList();
                    } else if (_selectedFilter == 'Active Trades') {
                      items = items
                          .where((item) =>
                              item.status != 'completed' &&
                              item.status != 'rejected' &&
                              item.status != 'cancelled' &&
                              item.status.isNotEmpty)
                          .toList();
                    }

                    if (_query.isNotEmpty) {
                      final q = _query.toLowerCase();
                      items = items
                          .where((item) =>
                              item.title.toLowerCase().contains(q) ||
                              item.partnerName.toLowerCase().contains(q) ||
                              item.room.lastMessageText
                                  .toLowerCase()
                                  .contains(q))
                          .toList();
                    }

                    if (items.isEmpty) {
                      if (_query.isNotEmpty) {
                        return EmptyState(
                            icon: Icons.search_off_rounded,
                            title: context.l10n.noChatSearchResults,
                            message: context.l10n.noChatSearchHint);
                      }
                      return switch (_selectedFilter) {
                        'Unread' => EmptyState(
                            icon: Icons.mark_chat_read_outlined,
                            title: context.l10n.allChatsRead,
                            message: context.l10n.noUnreadMessages),
                        'Active Trades' => EmptyState(
                            icon: Icons.swap_horiz_rounded,
                            title: context.l10n.noActiveDeals,
                            message: context.l10n.noActiveDealsHint),
                        'Completed' => EmptyState(
                            icon: Icons.check_circle_outline_rounded,
                            title: context.l10n.noCompletedDeals,
                            message: context.l10n.noCompletedDealsHint),
                        _ => EmptyState(
                            icon: Icons.chat_bubble_outline_rounded,
                            title: context.l10n.noChats,
                            message: context.l10n.noChatsHint),
                      };
                    }

                    return ListView.builder(
                      padding: EdgeInsets.only(
                          top: 4,
                          bottom: 16 + MediaQuery.paddingOf(context).bottom),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final String roomId = item.room.id;
                        final String? offerId = item.room.activeOfferId;

                        final String lastMessage = item
                                .room.lastMessageText.isEmpty
                            ? context.l10n.startConversation
                            : chatText(context.l10n, item.room.lastMessageText);
                        final String timeString =
                            _formatTimestamp(item.room.updatedAt);
                        final String status = item.status;
                        final String thumbnail = item.thumbnail;
                        final bool isUnread = item.isUnread;

                        return Dismissible(
                          key: Key(roomId),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            color: AppColors.danger,
                            child: const Icon(Icons.delete_outline_rounded,
                                color: Colors.white),
                          ),
                          confirmDismiss: (direction) async {
                            final cubit = context.read<ChatListCubit>();
                            bool canDelete = await cubit.canDeleteChatRoom(
                                offerId, currentUserId);

                            if (!canDelete) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text(context.l10n.deleteChatFailed),
                                        behavior: SnackBarBehavior.floating,
                                        margin: const EdgeInsets.only(
                                            bottom: 20, left: 16, right: 16),
                                        backgroundColor: AppColors.warning));
                              }
                              return false;
                            }

                            if (!context.mounted) return false;

                            final confirmDelete = await showConfirmDialog(
                              context,
                              icon: Icons.delete_outline_rounded,
                              title: context.l10n.deleteChatTitle,
                              message: context.l10n.deleteChatMessage,
                              confirmLabel: context.l10n.deleteChat,
                              destructive: true,
                            );

                            return confirmDelete;
                          },
                          onDismissed: (direction) async {
                            context
                                .read<ChatListCubit>()
                                .removeMember(roomId, currentUserId);
                          },
                          child: _coachFirst(
                            index,
                            _buildChatRow(
                              roomId: roomId,
                              partnerName: item.partnerName,
                              partnerImg: item.partnerImg,
                              lastMessage: lastMessage,
                              timeString: timeString,
                              status: status,
                              thumbnail: thumbnail,
                              isUnread: isUnread,
                              isRequest: item.isRequest,
                              isLast: index == items.length - 1,
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coachFirst(int index, Widget row) => index == 0
      ? FirstCardTip(
          id: 'chats.firstRoom', guide: Guide.tipChatsRoom, child: row)
      : row;

  Widget _buildFilterTabs() {
    const filters = ['All', 'Unread', 'Active Trades', 'Completed'];
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpace.page, vertical: 8),
      child: SegmentedFilterBar(
        filters: filters,
        selected: _selectedFilter,
        keyPrefix: 'chat-filter',
        onSelected: (filter) => setState(() => _selectedFilter = filter),
        labelFor: (filter) => switch (filter) {
          'Unread' => context.l10n.filterUnread,
          'Active Trades' => context.l10n.filterActiveTrades,
          'Completed' => context.l10n.filterCompleted,
          _ => context.l10n.filterAll,
        },
      ),
    );
  }

  /// Deal status as a small round badge on the item photo's top-right
  /// corner: yellow ⇄ while the deal is open, green ✓ when traded, red ✕
  /// when it was rejected or cancelled. None for rooms without a deal.
  /// Open giveaway requests get a terracotta hand instead of ⇄.
  Widget? _statusBadge(String status, {bool isRequest = false}) {
    if (status.isEmpty) return null;
    final (IconData icon, Color color) = switch (status) {
      'completed' => (Icons.check_rounded, AppColors.success),
      'rejected' || 'cancelled' => (Icons.close_rounded, AppColors.danger),
      _ when isRequest =>
        (Icons.volunteer_activism_rounded, AppColors.giveaway),
      _ => (Icons.swap_horiz_rounded, const Color(0xFFE0A100)),
    };
    return Container(
      key: Key('chat-status-$status'),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.background, width: 2),
      ),
      child: Icon(icon, size: 12, color: Colors.white),
    );
  }

  Widget _buildChatRow({
    required String roomId,
    required String partnerName,
    required String partnerImg,
    required String lastMessage,
    required String timeString,
    required String status,
    required String thumbnail,
    required bool isUnread,
    required bool isLast,
    bool isRequest = false,
  }) {
    const double thumbSize = 64;
    final statusBadge = _statusBadge(status, isRequest: isRequest);
    final name = partnerName.isEmpty ? context.l10n.chatPartner : partnerName;
    return Material(
      color: AppColors.background,
      child: InkWell(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ChatScreen(roomId: roomId))),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpace.page),
          child: Row(
            children: [
              // Square item photo with the deal status on its top-right
              // corner.
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      image: thumbnail.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(thumbnail), fit: BoxFit.cover)
                          : null,
                    ),
                    child: thumbnail.isEmpty
                        ? const Icon(Icons.inventory_2_outlined,
                            color: AppColors.primary)
                        : null,
                  ),
                  if (statusBadge != null)
                    Positioned(top: -6, right: -6, child: statusBadge),
                ],
              ),
              const SizedBox(width: 16),
              // Text column carries the divider, so it starts after the
              // photo like the reference.
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(0, 16, AppSpace.page, 16),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : const Border(
                            bottom: BorderSide(color: AppColors.hairline)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: AppColors.surfaceMuted,
                            backgroundImage: partnerImg.isNotEmpty
                                ? NetworkImage(partnerImg)
                                : null,
                            child: partnerImg.isEmpty
                                ? const Icon(Icons.person,
                                    size: 14, color: AppColors.inkTertiary)
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(name,
                                style: AppText.subtitle.copyWith(
                                    fontSize: 17,
                                    fontWeight: isUnread
                                        ? FontWeight.w700
                                        : FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ),
                          if (isRequest) ...[
                            const SizedBox(width: 6),
                            Container(
                              key: const Key('chat-request-tag'),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                  color: AppColors.giveawaySoft,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill)),
                              child: Text(context.l10n.giveawayTag,
                                  style: AppText.caption.copyWith(
                                      color: AppColors.giveaway,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ],
                          const SizedBox(width: 8),
                          Text(timeString,
                              style: AppText.caption.copyWith(
                                  color: isUnread
                                      ? AppColors.ink
                                      : AppColors.inkTertiary)),
                          if (isUnread) ...[
                            const SizedBox(width: 6),
                            Container(
                              key: const Key('chat-unread-dot'),
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                  color: AppColors.danger,
                                  shape: BoxShape.circle),
                            ),
                          ],
                        ],
                      ),
                      // The item is the photo on the left; its name is in
                      // the room's header, so the row stays two lines.
                      const SizedBox(height: 6),
                      Text(lastMessage,
                          style: AppText.bodySecondary.copyWith(
                              color: isUnread
                                  ? AppColors.ink
                                  : AppColors.inkSecondary,
                              fontWeight:
                                  isUnread ? FontWeight.w500 : FontWeight.w400),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
