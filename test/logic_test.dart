import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tito_groups/helper/helper_function.dart';
import 'package:tito_groups/models/group.dart';
import 'package:tito_groups/shared/validators.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email(' a@b.co '), isNull);
      expect(Validators.email('nope'), isNotNull);
      expect(Validators.email(null), isNotNull);
    });
    test('password', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password(null), isNotNull);
    });
    test('name and groupName', () {
      expect(Validators.name('Ann'), isNull);
      expect(Validators.name('  '), isNotNull);
      expect(Validators.groupName('Team'), isNull);
      expect(Validators.groupName(''), isNotNull);
      expect(Validators.groupName('x' * 41), isNotNull);
    });
  });

  group('Group model', () {
    test('parses a map', () {
      final g = Group.fromMap('g1', {
        'groupName': 'dart',
        'adminId': 'u1',
        'adminName': 'Ann',
        'memberNames': {'u1': 'Ann', 'u2': 'Bob'},
        'recentMessageTime': 5,
      });
      expect(g.id, 'g1');
      expect(g.memberCount, 2);
      expect(g.hasMember('u2'), isTrue);
      expect(g.hasMember('u3'), isFalse);
      expect(g.isAdmin('u1'), isTrue);
      expect(g.initial, 'D');
      expect(g.recentMessage, '');
    });
    test('tolerates missing fields', () {
      final g = Group.fromMap('g2', {});
      expect(g.name, '');
      expect(g.initial, '?');
      expect(g.memberCount, 0);
    });
    test('unread state', () {
      final g = Group.fromMap('g', {
        'recentMessageTime': 100,
        'recentSenderId': 'u2',
        'lastRead': {'u1': 50, 'u3': 100},
      });
      expect(g.isUnreadFor('u1'), isTrue);
      expect(g.isUnreadFor('u2'), isFalse); // sender
      expect(g.isUnreadFor('u3'), isFalse); // already read
      expect(g.isUnreadFor('u4'), isTrue); // never read
      expect(Group.fromMap('x', {}).isUnreadFor('u1'), isFalse);
    });
    test('edited flag', () {
      expect(ChatMessage.fromMap('m', {'edited': true}).edited, isTrue);
      expect(ChatMessage.fromMap('m', {}).edited, isFalse);
    });
    test('message parsing and time format', () {
      final m = ChatMessage.fromMap('m', {'message': 'hi', 'senderId': 'u1'});
      expect(m.isMine('u1'), isTrue);
      expect(m.isMine('u2'), isFalse);
      expect(formatTime(0), '');
      expect(formatTime(DateTime(2024, 1, 1, 9, 5).millisecondsSinceEpoch),
          '09:05');
    });
  });

  group('HelperFunctions', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('saves and clears user data', () async {
      expect(await HelperFunctions.getUserLoggedInStatus(), isNull);
      await HelperFunctions.saveUserLoggedInStatus(true);
      await HelperFunctions.saveUserName('Ann');
      await HelperFunctions.saveUserEmail('a@b.co');
      expect(await HelperFunctions.getUserLoggedInStatus(), isTrue);
      expect(await HelperFunctions.getUserName(), 'Ann');
      expect(await HelperFunctions.getUserEmail(), 'a@b.co');
      await HelperFunctions.clearUser();
      expect(await HelperFunctions.getUserLoggedInStatus(), isNull);
      expect(await HelperFunctions.getUserName(), isNull);
    });
  });
}
