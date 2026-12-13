import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/message_model.dart';
import '../models/chat_room_model.dart';
import '../l10n/l10n.dart';

class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<ChatRoomModel>> getChatRoomsStream(String currentUserId) {
    return _firestore
        .collection('chat_rooms')
        .where('members', arrayContains: currentUserId)
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatRoomModel.fromJson(doc.data(), doc.id)).toList());
  }

  /// The chat room opened for [offerId], or null if there's none (yet).
  /// Filters the user's rooms locally instead of a members+offer query,
  /// which would need its own composite index.
  Future<String?> findRoomForOffer(String currentUserId, String offerId) async {
    final rooms = await _firestore
        .collection('chat_rooms')
        .where('members', arrayContains: currentUserId)
        .get();
    for (final doc in rooms.docs) {
      if (doc.data()['active_offer_id'] == offerId) return doc.id;
    }
    return null;
  }

  Stream<ChatRoomModel?> getChatRoomStream(String roomId) {
    return _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return ChatRoomModel.fromJson(snapshot.data()!, snapshot.id);
    });
  }

  Stream<List<MessageModel>> getMessagesStream(String roomId) {
    return _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => MessageModel.fromJson(doc.data(), doc.id)).toList());
  }

  Future<void> sendMessage(String roomId, MessageModel message, List<String> roomUsers, String currentUserId) async {
    try {
      WriteBatch batch = _firestore.batch();
      
      DocumentReference msgRef = _firestore.collection('chat_rooms').doc(roomId).collection('messages').doc();
      
      Map<String, dynamic> msgData = message.toJson();
      msgData['timestamp'] = FieldValue.serverTimestamp();
      batch.set(msgRef, msgData);
      
      DocumentReference roomRef = _firestore.collection('chat_rooms').doc(roomId);
      batch.update(roomRef, {
        'last_message_text': message.content,
        'last_message_type': message.type,
        'last_sender_id': currentUserId,
        'read_by': [currentUserId],
        'updated_at': FieldValue.serverTimestamp(),
        'members': FieldValue.arrayUnion(roomUsers),
        'read_timestamps.$currentUserId': FieldValue.serverTimestamp(),
      });
      
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception(L10n.t.noPermission);
      }
      throw Exception(L10n.t.errorWithDetail(e.message ?? e.code));
    } catch (e) {
      throw Exception(L10n.t.sendMessageFailed);
    }
  }

  Future<void> sendSystemMessage(String roomId, String text, String type, String? notiType, List<String> roomUsers, String currentUserId) async {
    try {
      WriteBatch batch = _firestore.batch();
      
      DocumentReference msgRef = _firestore.collection('chat_rooms').doc(roomId).collection('messages').doc();
      batch.set(msgRef, {
        'sender_id': 'system', 'content': text, 'timestamp': FieldValue.serverTimestamp(), 'type': type, 
      });
      
      DocumentReference roomRef = _firestore.collection('chat_rooms').doc(roomId);
      batch.update(roomRef, {
        'last_message_text': text, 
        'last_message_type': notiType ?? type, 
        'last_sender_id': currentUserId, 
        'read_by': [currentUserId], 
        'updated_at': FieldValue.serverTimestamp(),
        'members': FieldValue.arrayUnion(roomUsers), 
        'read_timestamps.$currentUserId': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception(L10n.t.noPermission);
      }
      throw Exception(L10n.t.errorWithDetail(e.message ?? e.code));
    } catch (e) {
      throw Exception(L10n.t.sendMessageFailed);
    }
  }

  Future<void> markRoomAsRead(String roomId, String currentUserId) async {
    try {
      await _firestore.collection('chat_rooms').doc(roomId).update({
        'read_by': FieldValue.arrayUnion([currentUserId]),
        'read_timestamps.$currentUserId': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Ignore
    }
  }

  Future<Map<String, dynamic>> getTargetItemInfo(String offerId, String currentUserId) async {
    if (offerId.isEmpty) return {};
    try {
      final offerDoc = await _firestore.collection('offers').doc(offerId).get();
      if (!offerDoc.exists) return {};
      final data = offerDoc.data()!;

      String targetId = data['target_listing_id'] ?? '';
      String offeredId = data['offered_listing_id'] ?? '';
      String senderId = data['sender_id'] ?? '';

      // A giveaway request has no offered item: both sides see the one
      // being given away.
      String itemToShowId =
          (currentUserId == senderId || data['kind'] == 'request')
              ? targetId
              : offeredId;
      if (itemToShowId.isNotEmpty) {
        final itemDoc = await _firestore.collection('listings').doc(itemToShowId).get();
        if (itemDoc.exists) {
          var itemData = itemDoc.data() as Map<String, dynamic>;
          itemData['listing_id'] = itemDoc.id;
          // The deal's own status (pending / accepted / completed /
          // rejected / cancelled), as opposed to the listing's.
          itemData['offer_status'] = data['status'] ?? '';
          itemData['offer_kind'] = data['kind'] ?? 'trade';
          return itemData;
        }
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  Future<List<String>> getRoomMembers(String roomId) async {
    try {
      final doc = await _firestore.collection('chat_rooms').doc(roomId).get();
      if (doc.exists) {
         final members = doc.data()?['members'] as List<dynamic>?;
         return members?.map((e) => e.toString()).toList() ?? [];
      }
    } catch (e) {
      debugPrint('Error getting room members: $e');
    }
    return [];
  }

  Future<void> removeMember(String roomId, String currentUserId) async {
    try {
      await _firestore.collection('chat_rooms').doc(roomId).update({
        'members': FieldValue.arrayRemove([currentUserId])
      });
    } catch (e) {
      debugPrint('Error removing member from chat room: $e');
    }
  }

  Future<bool> canDeleteChatRoom(String? offerId, String currentUserId) async {
    if (offerId == null || offerId.isEmpty) return true;

    try {
      final offerDoc = await _firestore.collection('offers').doc(offerId).get();
      if (!offerDoc.exists) return true;

      final data = offerDoc.data();
      if (data == null) return true;

      final status = data['status'] ?? '';
      if (status == 'completed' || status == 'cancelled' || status == 'rejected') {
        return true;
      }
      
      final targetListingId = data['target_listing_id'];
      if (targetListingId != null) {
        final listingDoc = await _firestore.collection('listings').doc(targetListingId).get();
        if (!listingDoc.exists) return true;
      }

      final offeredListingId = data['offered_listing_id'];
      if (offeredListingId != null) {
        final listingDoc = await _firestore.collection('listings').doc(offeredListingId).get();
        if (!listingDoc.exists) return true;
      }

      return false;
    } catch (e) {
      debugPrint('Error in canDeleteChatRoom: $e');
      return true; // Allow deletion if document is inaccessible or broken
    }
  }

  Stream<bool> hasUnreadNotifications(String userId) {
    return _firestore
        .collection('chat_rooms')
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      for (var doc in snapshot.docs) {
        final room = doc.data();
        final List readBy = room['read_by'] ?? [];
        final String msgType = room['last_message_type'] ?? 'text';
        if (msgType != 'text' && !readBy.contains(userId)) {
          return true;
        }
      }
      return false;
    });
  }

  Future<String> getChatRoomName(String? offerId) async {
    if (offerId == null || offerId.isEmpty) return L10n.t.trade;
    try {
      final offerDoc = await _firestore.collection('offers').doc(offerId).get();
      if (!offerDoc.exists) return L10n.t.trade;

      final targetItemId = offerDoc.data()?['target_listing_id'];
      if (targetItemId == null) return L10n.t.trade;

      final itemDoc = await _firestore.collection('listings').doc(targetItemId).get();
      if (!itemDoc.exists) return L10n.t.itemDeleted;

      return itemDoc.data()?['title'] ?? L10n.t.trade;
    } catch (e) {
      return L10n.t.trade;
    }
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('chat_rooms')
          .where('members', arrayContains: userId)
          .get();

      final batch = _firestore.batch();
      bool hasUpdates = false;

      for (var doc in querySnapshot.docs) {
        final room = doc.data();
        final List readBy = room['read_by'] ?? [];
        final String msgType = room['last_message_type'] ?? 'text';
        
        if (msgType != 'text' && !readBy.contains(userId)) {
          batch.update(doc.reference, {
            'read_by': FieldValue.arrayUnion([userId])
          });
          hasUpdates = true;
        }
      }

      if (hasUpdates) {
        await batch.commit(); 
      }
    } catch (e) {
      // Ignore
    }
  }
}
