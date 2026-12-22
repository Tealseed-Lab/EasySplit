import 'dart:convert';

import 'package:easysplit_flutter/modules/friends/widgets/color_circle.dart';
import 'package:flutter/material.dart';

/// The avatars of a saved split's friends: the first 7, then the 8th or a
/// "+N" circle. [friendsListJson] is `History.friendsList`
/// (`[{"name": ..., "color": "ffRRGGBB"}, ...]`), decoded once per build.
class HistoryFriendsRow extends StatelessWidget {
  const HistoryFriendsRow({super.key, required this.friendsListJson});

  final String friendsListJson;

  static const _shown = 7;

  @override
  Widget build(BuildContext context) {
    final friends = [
      for (final f in json.decode(friendsListJson) as List)
        (
          initial: (f['name'] as String).substring(0, 1),
          color: Color(int.parse(f['color'], radix: 16)),
        ),
    ];

    ColorCircle avatar(({String initial, Color color}) friend) => ColorCircle(
          size: 24,
          text: friend.initial,
          color: friend.color,
          fontSize: 12,
        );

    return Row(
      children: [
        for (final friend in friends.take(_shown))
          Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: avatar(friend),
          ),
        if (friends.length == _shown + 1)
          avatar(friends[_shown])
        else if (friends.length > _shown + 1)
          ColorCircle(
            size: 24,
            text: '+${friends.length - _shown}',
            color: const Color.fromRGBO(255, 255, 255, 1),
            fontSize: 12,
            textColor: Colors.black,
            textWeight: FontWeight.w400,
          ),
      ],
    );
  }
}
