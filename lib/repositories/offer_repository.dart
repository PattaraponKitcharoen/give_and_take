import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../constants/firebase_config.dart';
import 'package:flutter/foundation.dart';
import '../models/offer_model.dart';

class OfferRepository {
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  OfferRepository({FirebaseFirestore? firestore, FirebaseFunctions? functions})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? appFunctions();

  Stream<OfferModel> getOfferStream(String offerId) {
    return _firestore
        .collection('offers')
        .doc(offerId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return OfferModel.fromJson(snapshot.data()!, snapshot.id);
      }
      throw Exception('Offer not found');
    });
  }

  Future<OfferModel> getOffer(String offerId) async {
    final snapshot = await _firestore.collection('offers').doc(offerId).get();
    if (snapshot.exists && snapshot.data() != null) {
      return OfferModel.fromJson(snapshot.data()!, snapshot.id);
    }
    throw Exception('Offer not found');
  }

  Future<void> updateOfferStatus(String offerId, String status) async {
    await _firestore
        .collection('offers')
        .doc(offerId)
        .update({'status': status, 'updated_at': FieldValue.serverTimestamp()});
  }

  Stream<List<OfferModel>> getIncomingOffers(String userId) {
    return _firestore
        .collection('offers')
        .where('target_user_id', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OfferModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Whether [userId] is already in an open deal (pending or accepted)
  /// over [listingId]: either they offered on it, or its owner offered it
  /// to them. Used to stop a second offer on the same item.
  Stream<bool> watchOpenOfferOn(String listingId, String userId) {
    bool isOpen(QuerySnapshot<Map<String, dynamic>> snap) => snap.docs.any(
        (d) => d.data()['status'] == 'pending' || d.data()['status'] == 'accepted');
    final sent = _firestore
        .collection('offers')
        .where('sender_id', isEqualTo: userId)
        .where('target_listing_id', isEqualTo: listingId)
        .snapshots()
        .map(isOpen);
    final received = _firestore
        .collection('offers')
        .where('target_user_id', isEqualTo: userId)
        .where('offered_listing_id', isEqualTo: listingId)
        .snapshots()
        .map(isOpen);
    return _either(sent, received);
  }

  static Stream<bool> _either(Stream<bool> a, Stream<bool> b) {
    late StreamController<bool> controller;
    StreamSubscription<bool>? subA, subB;
    bool? lastA, lastB;
    void emit() {
      if (lastA != null && lastB != null) controller.add(lastA! || lastB!);
    }

    controller = StreamController<bool>(
      onListen: () {
        subA = a.listen((v) {
          lastA = v;
          emit();
        }, onError: controller.addError);
        subB = b.listen((v) {
          lastB = v;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await subA?.cancel();
        await subB?.cancel();
      },
    );
    return controller.stream.distinct();
  }

  Stream<List<OfferModel>> getOutgoingOffers(String userId) {
    return _firestore
        .collection('offers')
        .where('sender_id', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OfferModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<int> getSuccessfulTradesCount(String userId) async {
    // Counted from the user's own listings rather than from offers: every
    // completed deal flips exactly one listing of each party to 'completed',
    // and listings are readable by any signed-in user — offers (and
    // transactions) are readable only by the two parties, so the old
    // offers-based count silently came back as 0 for anyone viewing someone
    // else's profile.
    try {
      final snap = await _firestore
          .collection('listings')
          .where('owner_id', isEqualTo: userId)
          .where('status', isEqualTo: 'completed')
          .count()
          .get();
      return snap.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<String> createOfferAndChatRoom({
    required OfferModel offer,
    required Map<String, dynamic> targetItemData,
    required Map<String, dynamic> offeredItemData,
    required String coinText,
  }) async {
    try {
      DocumentReference offerRef = _firestore.collection('offers').doc();
      var offerData = offer.toJson();
      offerData['created_at'] = FieldValue.serverTimestamp();
      offerData['updated_at'] = FieldValue.serverTimestamp();
      offerData['last_offer_by'] = offer.senderId;

      debugPrint('----- Create Offer Payload -----');
      debugPrint('Offer Payload: $offerData');

      DocumentReference roomRef = _firestore.collection('chat_rooms').doc();
      var chatRoomData = {
        'members': [offer.senderId, offer.targetUserId],
        'active_offer_id': offerRef.id,
        'last_message_text': 'ยื่นข้อเสนอแลกเปลี่ยนสิ่งของใหม่',
        'last_message_type': 'system_offer',
        'last_sender_id': offer.senderId,
        'read_by': [offer.senderId],
        'read_timestamps': {offer.senderId: FieldValue.serverTimestamp()},
        'updated_at': FieldValue.serverTimestamp(),
        'created_at': FieldValue.serverTimestamp(),
      };

      debugPrint('Chat Room Payload: $chatRoomData');

      DocumentReference msgRef = roomRef.collection('messages').doc();
      var messageData = {
        'sender_id': offer.senderId,
        'content': 'สวัสดีครับ! ผมขอเสนอแลกสิ่งของ$coinText ครับ',
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'system_offer',
        'offer_data': {
          'target_item': targetItemData,
          'offered_item': offeredItemData,
        }
      };

      debugPrint('Message Payload: $messageData');

      try {
        await offerRef.set(offerData);
      } catch (e) {
        debugPrint('Offer Error (offers): $e');
        throw Exception('ไม่มีสิทธิ์สร้างข้อเสนอ (offers)');
      }

      try {
        await roomRef.set(chatRoomData);
      } catch (e) {
        debugPrint('Offer Error (chat_rooms): $e');
        throw Exception('ไม่มีสิทธิ์สร้างห้องแชท (chat_rooms)');
      }

      try {
        await msgRef.set(messageData);
      } catch (e) {
        debugPrint('Offer Error (messages): $e');
        throw Exception('ไม่มีสิทธิ์ส่งข้อความระบบ (messages)');
      }

      return roomRef.id;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('ไม่มีสิทธิ์สร้างข้อเสนอ');
      }
      throw Exception('เกิดข้อผิดพลาดจากระบบ: ${e.message}');
    } catch (e) {
      throw Exception('เกิดข้อผิดพลาดในการสร้างข้อเสนอ: $e');
    }
  }

  Future<void> cancelOffer(String offerId, String roomId, String currentUserId,
      String userName) async {
    try {
      WriteBatch batch = _firestore.batch();
      DocumentReference offerRef = _firestore.collection('offers').doc(offerId);
      batch.delete(offerRef);

      DocumentReference roomRef =
          _firestore.collection('chat_rooms').doc(roomId);
      batch.update(roomRef, {
        'last_message_type': 'system_cancel',
        'updated_at': FieldValue.serverTimestamp(),
      });

      DocumentReference msgRef = roomRef.collection('messages').doc();
      batch.set(msgRef, {
        'sender_id': 'system',
        'content': '$userName ได้ยกเลิกข้อเสนอนี้แล้ว',
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'system_cancel',
      });
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('ไม่มีสิทธิ์ยกเลิกข้อเสนอ');
      }
      throw Exception('เกิดข้อผิดพลาดจากระบบ: ${e.message}');
    } catch (e) {
      throw Exception('เกิดข้อผิดพลาดในการยกเลิกข้อเสนอ: $e');
    }
  }

  Future<void> rejectOffer(String offerId, String roomId, String currentUserId,
      String userName) async {
    try {
      WriteBatch batch = _firestore.batch();
      DocumentReference offerRef = _firestore.collection('offers').doc(offerId);
      batch.update(offerRef,
          {'status': 'rejected', 'updated_at': FieldValue.serverTimestamp()});

      DocumentReference roomRef =
          _firestore.collection('chat_rooms').doc(roomId);
      batch.update(roomRef, {
        'last_message_type': 'system_reject',
        'updated_at': FieldValue.serverTimestamp(),
      });

      DocumentReference msgRef = roomRef.collection('messages').doc();
      batch.set(msgRef, {
        'sender_id': 'system',
        'content': '$userName ได้ปฏิเสธข้อเสนอนี้แล้ว',
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'system_reject',
      });
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('ไม่มีสิทธิ์ปฏิเสธข้อเสนอ');
      }
      throw Exception('เกิดข้อผิดพลาดจากระบบ: ${e.message}');
    } catch (e) {
      throw Exception('เกิดข้อผิดพลาดในการปฏิเสธข้อเสนอ: $e');
    }
  }

  Future<void> submitCounterOffer(
      String offerId,
      Map<String, dynamic> offerData,
      int amount,
      bool iWillPay,
      String roomId,
      String currentUserId,
      String userName) async {
    try {
      WriteBatch batch = _firestore.batch();
      bool iAmSender = (currentUserId == offerData['sender_id']);
      int newCoinOffset = iWillPay ? amount : -amount;
      if (!iAmSender) newCoinOffset = -newCoinOffset;

      DocumentReference offerRef = _firestore.collection('offers').doc(offerId);
      batch.update(offerRef, {
        'coin_offset': newCoinOffset,
        'last_offer_by': currentUserId,
        'updated_at': FieldValue.serverTimestamp(),
      });

      DocumentReference roomRef =
          _firestore.collection('chat_rooms').doc(roomId);
      batch.update(roomRef, {
        'last_message_type': 'system_counter',
        'updated_at': FieldValue.serverTimestamp(),
      });

      String content = '$userName เสนอต่อรอง: ';
      content += iWillPay
          ? 'ยินดีจ่ายเพิ่ม $amount Coins'
          : 'ขอรับเงินเพิ่ม $amount Coins';

      DocumentReference msgRef = roomRef.collection('messages').doc();
      batch.set(msgRef, {
        'sender_id': 'system',
        'content': content,
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'system_counter',
      });
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('ไม่มีสิทธิ์ยื่นข้อเสนอต่อรอง');
      }
      throw Exception('เกิดข้อผิดพลาดจากระบบ: ${e.message}');
    } catch (e) {
      throw Exception('เกิดข้อผิดพลาดในการยื่นข้อเสนอต่อรอง: $e');
    }
  }

  /// Accepting an offer used to run entirely client-side (escrow debit,
  /// wallet log, transaction/OTP-code creation, status flips) with no
  /// server-side check that the caller actually owned the listing — any
  /// signed-in user could accept an offer on someone else's item. That
  /// whole transaction now lives in the `acceptTradeOffer` Cloud Function,
  /// which re-verifies ownership against `listings/{id}.owner_id` before
  /// doing anything. [listingId] isn't required here: the function derives
  /// the authoritative listing id from the offer document itself and only
  /// uses a client-supplied one as an optional consistency check.
  Future<void> acceptOffer(String offerId, String roomId) async {
    try {
      final callable = _functions.httpsCallable('acceptTradeOffer');
      await callable.call(<String, dynamic>{
        'offerId': offerId,
        'roomId': roomId,
      });
    } on FirebaseFunctionsException catch (e) {
      throw Exception(_describeFunctionsError(e));
    } catch (e) {
      throw Exception('เกิดข้อผิดพลาดในการรับข้อเสนอ กรุณาลองใหม่อีกครั้ง');
    }
  }

  String _describeFunctionsError(FirebaseFunctionsException e) {
    switch (e.code) {
      case 'unauthenticated':
        return 'กรุณาล็อกอินก่อนทำรายการ';
      case 'permission-denied':
        return 'คุณไม่มีสิทธิ์ตอบรับข้อเสนอนี้';
      case 'not-found':
      case 'failed-precondition':
      case 'invalid-argument':
        return e.message ?? 'ไม่สามารถรับข้อเสนอนี้ได้';
      default:
        return e.message ??
            'เกิดข้อผิดพลาดในการรับข้อเสนอ กรุณาลองใหม่อีกครั้ง';
    }
  }
}
