import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tito_groups/models/group.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _groups =>
      _db.collection('groups');

  /// Groups the user belongs to, most recently active first.
  Stream<List<Group>> userGroups(String uid) {
    return _groups
        .where('members', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list =
          snap.docs.map((d) => Group.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => b.recentMessageTime.compareTo(a.recentMessageTime));
      return list;
    });
  }

  Stream<Group?> watchGroup(String groupId) {
    return _groups.doc(groupId).snapshots().map((d) {
      final data = d.data();
      return (!d.exists || data == null) ? null : Group.fromMap(d.id, data);
    });
  }

  Future<void> createGroup(String name, String uid, String userName) async {
    await _groups.add({
      'groupName': name.trim(),
      'adminId': uid,
      'adminName': userName,
      'members': [uid],
      'memberNames': {uid: userName},
      'recentMessage': '',
      'recentMessageSender': '',
      'recentSenderId': '',
      'recentMessageTime': 0,
      'lastRead': {uid: DateTime.now().millisecondsSinceEpoch},
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Case-insensitive "contains" search over group names.
  Future<List<Group>> searchGroups(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final snap = await _groups.limit(200).get();
    return snap.docs
        .map((d) => Group.fromMap(d.id, d.data()))
        .where((g) => g.name.toLowerCase().contains(q))
        .toList();
  }

  Future<void> joinGroup(String groupId, String uid, String userName) {
    return _groups.doc(groupId).update({
      'members': FieldValue.arrayUnion([uid]),
      'memberNames.$uid': userName,
    });
  }

  /// Leaves a group. If the admin leaves, admin passes to another member; if
  /// nobody is left the group and its messages are deleted.
  Future<void> leaveGroup(String groupId, String uid) async {
    final ref = _groups.doc(groupId);
    final doc = await ref.get();
    final data = doc.data();
    if (!doc.exists || data == null) return;
    final group = Group.fromMap(doc.id, data);
    final remaining = group.memberNames.keys.where((k) => k != uid).toList();
    if (remaining.isEmpty) {
      final msgs = await ref.collection('messages').get();
      final batch = _db.batch();
      for (final m in msgs.docs) {
        batch.delete(m.reference);
      }
      batch.delete(ref);
      await batch.commit();
      return;
    }
    final update = <String, dynamic>{
      'members': FieldValue.arrayRemove([uid]),
      'memberNames.$uid': FieldValue.delete(),
      'lastRead.$uid': FieldValue.delete(),
    };
    if (group.adminId == uid) {
      final next = remaining.first;
      update['adminId'] = next;
      update['adminName'] = group.memberNames[next] ?? '';
    }
    await ref.update(update);
  }

  Stream<List<ChatMessage>> messages(String groupId) {
    return _groups
        .doc(groupId)
        .collection('messages')
        .orderBy('time', descending: true)
        .limit(200)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => ChatMessage.fromMap(d.id, d.data())).toList());
  }

  Future<void> sendMessage(
      String groupId, String uid, String userName, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final ref = _groups.doc(groupId);
    await ref.collection('messages').add({
      'message': trimmed,
      'senderId': uid,
      'senderName': userName,
      'time': now,
    });
    await ref.update({
      'recentMessage': trimmed,
      'recentMessageSender': userName,
      'recentSenderId': uid,
      'recentMessageTime': now,
      'lastRead.$uid': now,
    });
  }

  /// Marks the group's chat as read for [uid].
  Future<void> markRead(String groupId, String uid) async {
    try {
      await _groups.doc(groupId).update(
          {'lastRead.$uid': DateTime.now().millisecondsSinceEpoch});
    } catch (_) {
      // Group may have been deleted or the user removed; nothing to mark.
    }
  }

  /// Edits the text of a message and keeps the group preview in sync.
  Future<void> editMessage(
      String groupId, ChatMessage message, String newText) async {
    final trimmed = newText.trim();
    if (trimmed.isEmpty) return;
    final ref = _groups.doc(groupId);
    await ref
        .collection('messages')
        .doc(message.id)
        .update({'message': trimmed, 'edited': true});
    final g = await ref.get();
    if ((g.data()?['recentMessageTime'] as num?)?.toInt() == message.time) {
      await ref.update({'recentMessage': trimmed});
    }
  }

  /// Deletes a message and refreshes the group preview from the newest
  /// remaining message.
  Future<void> deleteMessage(String groupId, ChatMessage message) async {
    final ref = _groups.doc(groupId);
    await ref.collection('messages').doc(message.id).delete();
    final g = await ref.get();
    if ((g.data()?['recentMessageTime'] as num?)?.toInt() != message.time) {
      return;
    }
    final latest = await ref
        .collection('messages')
        .orderBy('time', descending: true)
        .limit(1)
        .get();
    if (latest.docs.isEmpty) {
      await ref.update({
        'recentMessage': '',
        'recentMessageSender': '',
        'recentSenderId': '',
        'recentMessageTime': 0,
      });
    } else {
      final m = ChatMessage.fromMap(latest.docs.first.id, latest.docs.first.data());
      await ref.update({
        'recentMessage': m.text,
        'recentMessageSender': m.senderName,
        'recentSenderId': m.senderId,
        'recentMessageTime': m.time,
      });
    }
  }

  /// Admin only (enforced in the UI and should be in security rules).
  Future<void> removeMember(String groupId, String uid) {
    return _groups.doc(groupId).update({
      'members': FieldValue.arrayRemove([uid]),
      'memberNames.$uid': FieldValue.delete(),
      'lastRead.$uid': FieldValue.delete(),
    });
  }

  /// Admin only: deletes the group and all its messages.
  Future<void> deleteGroup(String groupId) async {
    final ref = _groups.doc(groupId);
    final msgs = await ref.collection('messages').get();
    final batch = _db.batch();
    for (final m in msgs.docs) {
      batch.delete(m.reference);
    }
    batch.delete(ref);
    await batch.commit();
  }
}
