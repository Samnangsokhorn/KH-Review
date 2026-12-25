import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/app/chat/views/widgets/message_list/chat_shimmer_loading_widget.dart';

class ChatMessagesShimmer extends StatelessWidget {
  const ChatMessagesShimmer({super.key});

  static const _bubbleWidths = <double>[190, 245, 155, 220, 270, 175, 235];

  static const _bubbleHeights = <double>[58, 78, 58, 98, 78, 58, 78];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      reverse: true,
      padding: EdgeInsets.fromLTRB(
        16,
        40,
        16,
        MediaQuery.of(context).viewPadding.bottom + 80,
      ),
      itemCount: _bubbleWidths.length,
      separatorBuilder: (_, _) => const Gap(10),
      itemBuilder: (context, index) {
        final isMine = index % 3 != 0;

        return Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: ChatShimmerLoadingWidget(
            width: _bubbleWidths[index],
            height: _bubbleHeights[index],
            radius: 30,
          ),
        );
      },
    );
  }
}
