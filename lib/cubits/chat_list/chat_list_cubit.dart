import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/public_profile.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/user_repository.dart';
import '../../models/chat_room_model.dart';
import 'chat_list_state.dart';
import '../../l10n/l10n.dart';

class ChatListCubit extends Cubit<ChatListState> {
  final ChatRepository _repository;
  final UserRepository? _userRepository;
  StreamSubscription? _subscription;

  /// Other people's public profiles, fetched once per person: the room
  /// stream fires on every new message, and names/photos rarely change.
  final Map<String, PublicProfile?> _profiles = {};

  ChatListCubit({
    required ChatRepository repository,
    UserRepository? userRepository,
  })  : _repository = repository,
        _userRepository = userRepository,
        super(ChatListInitial());

  Future<PublicProfile?> _partnerProfile(String uid) async {
    final users = _userRepository;
    if (users == null) return null;
    if (_profiles.containsKey(uid)) return _profiles[uid];
    try {
      final profile = await users
          .getPublicProfileStream(uid)
          .first
          .timeout(const Duration(seconds: 5));
      return _profiles[uid] = profile;
    } catch (_) {
      return null; // not cached: try again on the next update
    }
  }

  void listenToChatRooms(String currentUserId) {
    emit(ChatListLoading());
    _subscription?.cancel();
    _subscription = _repository.getChatRoomsStream(currentUserId).listen(
      (rooms) async {
        try {
          List<ChatListItem> items = [];
          for (var room in rooms) {
            String title = L10n.t.privateChat;
            String status = '';
            String thumbnail = '';
            bool isRequest = false;
            
            if (room.activeOfferId != null && room.activeOfferId!.isNotEmpty) {
              try {
                final itemData = await _repository.getTargetItemInfo(room.activeOfferId!, currentUserId);
                if (itemData.isNotEmpty) {
                  title = itemData['title'] ?? L10n.t.untitledItem;
                  thumbnail = itemData['thumbnail_url'] ?? '';
                  // Status of the deal in this room, not of the listing:
                  // a listing goes back to active when a deal is cancelled.
                  status = itemData['offer_status'] ?? itemData['status'] ?? '';
                  isRequest = itemData['offer_kind'] == 'request';
                } else {
                  title = L10n.t.chatNotFound;
                }
              } catch (e) {
                title = L10n.t.chat;
              }
            }
            
            bool isUnread = !room.readBy.contains(currentUserId) && room.lastMessageText.isNotEmpty;

            final partnerId = room.members
                .where((m) => m != currentUserId)
                .firstOrNull;
            final partner =
                partnerId == null ? null : await _partnerProfile(partnerId);

            items.add(ChatListItem(
              room: room,
              title: title,
              status: status,
              thumbnail: thumbnail,
              isUnread: isUnread,
              partnerName: partner?.name ?? '',
              partnerImg: partner?.profileImgUrl ?? '',
              isRequest: isRequest,
            ));
          }
          if (!isClosed) emit(ChatListLoaded(items));
        } catch (e) {
          if (!isClosed) emit(ChatListError(e.toString()));
        }
      },
      onError: (error) {
        debugPrint('\n=== FIREBASE INDEX URL ===\n$error\n==========================\n');
        if (!isClosed) emit(ChatListError(error.toString()));
      },
    );
  }

  Future<void> removeMember(String roomId, String currentUserId) async {
    await _repository.removeMember(roomId, currentUserId);
  }

  Future<bool> canDeleteChatRoom(String? offerId, String currentUserId) async {
    return await _repository.canDeleteChatRoom(offerId, currentUserId);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
