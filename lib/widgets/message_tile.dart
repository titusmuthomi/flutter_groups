import 'package:flutter/material.dart';
import 'package:tito_groups/models/group.dart';
import 'package:tito_groups/shared/constants.dart';

class MessageTile extends StatelessWidget {
  final ChatMessage message;
  final bool mine;
  final VoidCallback? onLongPress;

  const MessageTile(
      {super.key,
      required this.message,
      required this.mine,
      this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: mine ? Themed.primaryColor : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mine)
              Text(message.senderName,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold)),
            Text(message.text,
                style: TextStyle(color: mine ? Colors.white : Colors.black87)),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                  '${message.edited ? 'edited · ' : ''}${formatTime(message.time)}',
                  style: TextStyle(
                      fontSize: 10,
                      color: mine ? Colors.white70 : Colors.black54)),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
