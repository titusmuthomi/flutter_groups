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
      'recentMessageTime': 0,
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
      'recentMessageTime': now,
    });
  }
}
