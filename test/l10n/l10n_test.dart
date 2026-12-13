import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/locale/locale_cubit.dart';
import 'package:give_and_take/l10n/l10n.dart';
import 'package:give_and_take/l10n/option_labels.dart';
import 'package:give_and_take/l10n/system_messages.dart';
import 'package:give_and_take/models/notification_target.dart';
import 'package:give_and_take/repositories/locale_store.dart';
import 'package:give_and_take/repositories/user_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  final th = lookupAppLocalizations(const Locale('th'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('Coins wording', () {
    test('Thai says คอยน์, English says Coins', () {
      expect(th.coinsUnit, 'คอยน์');
      expect(en.coinsUnit, 'Coins');
    });
  });

  group('chatText (system messages stored in Thai)', () {
    test('counter offers', () {
      const pay = 'Bob เสนอต่อรอง: ยินดีจ่ายเพิ่ม 50 Coins';
      expect(chatText(en, pay), 'Bob countered: will add 50 Coins');
      expect(chatText(th, pay), 'Bob เสนอต่อรอง: ยินดีจ่ายเพิ่ม 50 คอยน์');
    });

    test('fixed texts and declines translate', () {
      expect(chatText(en, 'สิ่งของในข้อเสนอนี้ถูกลบออกจากระบบแล้ว'),
          en.sysItemDeleted);
      expect(chatText(en, 'Ann ได้ปฏิเสธข้อเสนอนี้แล้ว'),
          en.sysOfferDeclined('Ann'));
    });

    test('giveaway messages translate', () {
      expect(chatText(en, 'Ann ตกลงให้ของชิ้นนี้แล้ว นัดส่งของกันได้เลย'),
          en.sysGiveawayChosen('Ann'));
      expect(chatText(en, 'เจ้าของเลือกผู้รับคนอื่นแล้ว ขอบคุณที่สนใจนะ'),
          en.sysGiveawayTaken);
      expect(chatText(en, 'ขอรับของฟรี'), en.sysNewRequest);
    });

    test("people's own messages stay as typed", () {
      expect(chatText(en, 'ยังว่างไหมครับ'), 'ยังว่างไหมครับ');
    });
  });

  group('walletText', () {
    test('old เหรียญ and new คอยน์ entries both translate', () {
      expect(walletText(en, 'ได้รับเหรียญจากระบบกองกลาง (แลกเปลี่ยนสำเร็จ)'),
          en.walletEscrowReceived);
      expect(walletText(en, 'คืนคอยน์จากระบบกองกลาง (ยกเลิกการแลกเปลี่ยน)'),
          en.walletEscrowRefund);
      expect(walletText(th, 'โบนัสพิเศษ'), 'โบนัสพิเศษ');
    });
    test('trade cancelled message, old and new wording', () {
      for (final w in ['เหรียญ', 'คอยน์']) {
        expect(
            chatText(en,
                'Ann ได้ยกเลิกการแลกเปลี่ยน ระบบได้ทำการคืนสิ่งของและ$wเรียบร้อยแล้ว'),
            en.sysTradeCancelled('Ann'));
      }
    });
  });

  group('optionLabelOf (stored Thai values)', () {
    test('categories and conditions', () {
      expect(optionLabelOf(th, 'มือหนึ่ง'), 'มือหนึ่ง');
      expect(optionLabelOf(en, 'มือหนึ่ง'), isNot('มือหนึ่ง'));
      expect(optionLabelOf(en, 'เกม & ของเล่น'), isNot('เกม & ของเล่น'));
    });

    test('unknown values come back unchanged', () {
      expect(optionLabelOf(en, 'something else'), 'something else');
    });
  });

  group('NotificationTarget', () {
    test('chat_message opens its room', () {
      final t = NotificationTarget.fromData(
          {'type': 'chat_message', 'room_id': 'r1'});
      expect(t?.destination, NotificationDestination.chatRoom);
      expect(t?.roomId, 'r1');
    });

    test('chat_message without a room opens nothing', () {
      expect(NotificationTarget.fromData({'type': 'chat_message'}), isNull);
    });
  });

  group('LocaleCubit', () {
    late Directory dir;
    late LocaleStore store;
    late MockUserRepository users;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('locale');
      store = LocaleStore(baseDir: () async => dir);
      users = MockUserRepository();
      when(() => users.setLanguage(any(), any())).thenAnswer((_) async {});
    });
    tearDown(() async {
      L10n.use(const Locale('th'));
      await dir.delete(recursive: true);
    });

    test('defaults to Thai; unknown codes fall back to Thai', () {
      expect(LocaleCubit(store: store, userRepository: users).state,
          const Locale('th'));
      expect(
          LocaleCubit(store: store, userRepository: users, initialCode: 'fr')
              .state,
          const Locale('th'));
    });

    test('setLanguage saves to the device and the account', () async {
      final cubit = LocaleCubit(store: store, userRepository: users);
      await cubit.setLanguage('en', uid: 'u1');
      expect(cubit.state, const Locale('en'));
      expect(L10n.t.coinsUnit, 'Coins');
      expect(await store.read(), 'en');
      verify(() => users.setLanguage('u1', 'en')).called(1);
    });

    test("the account's language wins after sign-in", () async {
      when(() => users.getLanguage('u1')).thenAnswer((_) async => 'en');
      final cubit = LocaleCubit(store: store, userRepository: users);
      await cubit.syncWithAccount('u1');
      expect(cubit.state, const Locale('en'));
      expect(await store.read(), 'en');
      verifyNever(() => users.setLanguage(any(), any()));
    });

    test('an account without a language takes the device one', () async {
      when(() => users.getLanguage('u1')).thenAnswer((_) async => null);
      final cubit = LocaleCubit(
          store: store, userRepository: users, initialCode: 'en');
      await cubit.syncWithAccount('u1');
      verify(() => users.setLanguage('u1', 'en')).called(1);
    });
  });
}
