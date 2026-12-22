import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/tabs_view/standings/leader_board_provider.dart';
import 'package:lingafriq/screens/tabs_view/tabs_view.dart';
import 'package:lingafriq/utils/constants.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/avatars/avatars.dart';

class StandingItem extends ConsumerWidget {
  final ProfileModel profile;
  const StandingItem({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMe =
        ref.watch(userProvider.select((value) => value?.id ?? 0)) == profile.id;
    final facts = ref.watch(leaderboardProvider).facts[profile.id];
    final username = facts?.username;
    final points = facts?.points;
    final rank = facts?.rank;
    final nationality = facts?.nationality ?? profile.nationality;
    return Card(
      color: context.isDarkMode ? context.cardColor : Theme.of(context).colorScheme.surface,
      elevation: 12,
      shadowColor: Colors.black38,
      shape: isMe
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(color: context.primaryColor, width: 2),
            )
          : null,
      child: Row(
        children: [
          InkWell(
            onTap: isMe
                ? () {
                    ref.read(tabIndexProvider.notifier).setIndex(3);
                  }
                : null,
            child: isMe
                ? const LingAfriqAvatar(size: 56)
                : username == null
                    ? const SizedBox(width: 56, height: 56)
                    : LingAfriqAvatar.fromInitials(
                        username: username,
                        size: 56,
                      ),
          ).expand(flex: 2),
          16.widthBox,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (username != null)
                username.firstLetterUpperCase().text.xl.medium.make(),
              if (points != null) ...[
                4.heightBox,
                InkWell(
                  onTap: () {
                    ref.read(tabIndexProvider.notifier).setIndex(1);
                  },
                  child: points.text.xl2.color(context.adaptive54).make(),
                ),
              ],
            ],
          ).expand(flex: 6),
          12.widthBox,
          if (rank != null && rank >= 1 && rank < 4) ...[
            Image.asset(
              "assets/images/position_$rank.png",
              width: 42,
              height: 42,
            ),
          ],
          Column(
            children: [
              if (rank != null)
                Chip(
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  label: Text(toOrdinal(rank)),
                ),
              4.heightBox,
              if (kCountries.containsKey(nationality))
                kCountries[nationality]!.text.xl3.make(),
            ],
          ).expand(flex: 3)
        ],
      ).p12(),
    ).pOnly(bottom: 12);
  }

  String toOrdinal(int number) {
    if (number < 0) throw Exception('Invalid Number');

    if (number >= 11 && number <= 13) {
      return '${number}th';
    }

    switch (number % 10) {
      case 1:
        return '${number}st';
      case 2:
        return '${number}nd';
      case 3:
        return '${number}rd';
      default:
        return '${number}th';
    }
  }
}
