import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/user_profile_screen.dart';
import '../models/message_model.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

class ChatBubbleWidget extends StatefulWidget {
  final MessageModel msg;
  final bool isMe;
  final String timeStr;
  final bool showTimeByDefault;
  final bool showAvatar;
  final bool isLatestRead;

  const ChatBubbleWidget({
    super.key,
    required this.msg,
    required this.isMe,
    required this.timeStr,
    required this.showTimeByDefault,
    required this.showAvatar,
    required this.isLatestRead,
  });

  @override
  State<ChatBubbleWidget> createState() => _ChatBubbleWidgetState();
}

class _ChatBubbleWidgetState extends State<ChatBubbleWidget> {
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    bool showTime = widget.showTimeByDefault || _isTapped;

    if (widget.isMe) {
      return Padding(
          padding: EdgeInsets.only(
              right: 16,
              left: 60,
              top: 2,
              bottom: widget.showTimeByDefault ? 8 : 2),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            GestureDetector(
              onTap: () => setState(() => _isTapped = !_isTapped),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppGradients.primary,
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        blurRadius: 10,
                        offset: const Offset(0, 4)),
                  ],
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: const Radius.circular(20),
                    bottomRight:
                        Radius.circular(widget.showTimeByDefault ? 6 : 20),
                  ),
                ),
                child: Text(widget.msg.content,
                    style: AppText.body
                        .copyWith(color: Colors.white, fontSize: 14.5)),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (showTime)
                    Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(widget.timeStr,
                            style: const TextStyle(
                                color: AppColors.inkTertiary, fontSize: 10))),
                  if (widget.isLatestRead)
                    Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.done_all_rounded,
                                size: 14, color: AppColors.primary),
                            const SizedBox(width: 2),
                            Text(context.l10n.chatRead,
                                style: const TextStyle(
                                    color: AppColors.inkTertiary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                          ],
                        )),
                ],
              ),
            )
          ]));
    } else {
      return Padding(
          padding: EdgeInsets.only(
              left: 16,
              right: 60,
              top: 2,
              bottom: widget.showTimeByDefault ? 8 : 2),
          // The avatar lines up with the bottom of the (last) bubble; the
          // time sits on its own line underneath, indented past the avatar.
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (widget.showAvatar) ...[
                GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              UserProfileScreen(userId: widget.msg.senderId))),
                  child: FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('public_profiles')
                          .doc(widget.msg.senderId)
                          .get(),
                      builder: (context, userSnap) {
                        String profileImg = '';
                        if (userSnap.hasData && userSnap.data!.exists) {
                          profileImg = (userSnap.data!.data()
                                  as Map<String, dynamic>)['profile_img_url'] ??
                              '';
                        }
                        return CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.hairline,
                          backgroundImage: profileImg.isNotEmpty
                              ? NetworkImage(profileImg)
                              : null,
                          child: profileImg.isEmpty
                              ? const Icon(Icons.person,
                                  size: 14, color: Colors.white)
                              : null,
                        );
                      }),
                ),
              ] else ...[
                const SizedBox(width: 28),
              ],
              const SizedBox(width: 8),
              Flexible(
                child: GestureDetector(
                  onTap: () => setState(() => _isTapped = !_isTapped),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      boxShadow: AppShadows.raised,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomRight: const Radius.circular(20),
                        bottomLeft:
                            Radius.circular(widget.showTimeByDefault ? 6 : 20),
                      ),
                    ),
                    child: Text(widget.msg.content,
                        style: AppText.body.copyWith(fontSize: 14.5)),
                  ),
                ),
              ),
            ]),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: showTime
                  ? Padding(
                      // 28 avatar + 8 gap
                      padding: const EdgeInsets.only(top: 4, left: 36),
                      child: Text(widget.timeStr,
                          style: const TextStyle(
                              color: AppColors.inkTertiary, fontSize: 10)))
                  : const SizedBox.shrink(),
            ),
          ]));
    }
  }
}
