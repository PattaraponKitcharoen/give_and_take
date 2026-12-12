import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/chat_list/chat_list_cubit.dart';
import 'package:give_and_take/cubits/chat_list/chat_list_state.dart';
import 'package:give_and_take/models/chat_room_model.dart';
import 'package:give_and_take/models/public_profile.dart';
import 'package:give_and_take/repositories/chat_repository.dart';
import 'package:give_and_take/repositories/user_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockChatRepository extends Mock implements ChatRepository {}

class MockUserRepository extends Mock implements UserRepository {}

ChatRoomModel room(String id, List<String> members) =>
    ChatRoomModel.fromJson({'members': members, 'last_message_text': 'hi'}, id);

PublicProfile profile(String uid, String name) =>
    PublicProfile.fromJson({'name': name, 'profile_img_url': 'img-$uid'}, uid);

void main() {
  late MockChatRepository chats;
  late MockUserRepository users;
  late StreamController<List<ChatRoomModel>> rooms;

  setUp(() {
    chats = MockChatRepository();
    users = MockUserRepository();
    rooms = StreamController<List<ChatRoomModel>>();
    when(() => chats.getChatRoomsStream('me')).thenAnswer((_) => rooms.stream);
    when(() => users.getPublicProfileStream('bob'))
        .thenAnswer((_) => Stream.value(profile('bob', 'Bob')));
  });

  tearDown(() => rooms.close());

  Future<ChatListLoaded> nextLoaded(ChatListCubit cubit) async =>
      await cubit.stream.firstWhere((s) => s is ChatListLoaded)
          as ChatListLoaded;

  test('each room carries the other member\'s name and photo', () async {
    final cubit = ChatListCubit(repository: chats, userRepository: users)
      ..listenToChatRooms('me');
    final loaded = nextLoaded(cubit);
    rooms.add([room('r1', ['me', 'bob'])]);

    final item = (await loaded).items.single;
    expect(item.partnerName, 'Bob');
    expect(item.partnerImg, 'img-bob');
    await cubit.close();
  });

  test('a profile is fetched once, not on every room update', () async {
    final cubit = ChatListCubit(repository: chats, userRepository: users)
      ..listenToChatRooms('me');
    var loaded = nextLoaded(cubit);
    rooms.add([room('r1', ['me', 'bob'])]);
    await loaded;
    loaded = nextLoaded(cubit);
    rooms.add([room('r1', ['me', 'bob'])]);
    await loaded;

    verify(() => users.getPublicProfileStream('bob')).called(1);
    await cubit.close();
  });

  test('a room the other person left has no partner name', () async {
    final cubit = ChatListCubit(repository: chats, userRepository: users)
      ..listenToChatRooms('me');
    final loaded = nextLoaded(cubit);
    rooms.add([room('r1', ['me'])]);

    expect((await loaded).items.single.partnerName, '');
    await cubit.close();
  });
}
