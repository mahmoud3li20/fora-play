import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum AvatarSize {
  s(28, 11),
  m(40, 13),
  l(56, 17),
  xl(96, 28);

  const AvatarSize(this.dimension, this.fontSize);
  final double dimension;
  final double fontSize;
}

/// Figma `Avatar` component: illustrated photo, or initials when the
/// person has none (groups).
class Avatar extends StatelessWidget {
  const Avatar(
    this.person, {
    super.key,
    this.size = AvatarSize.m,
    this.ring,
    this.ringWidth = 2,
    this.background,
    this.foreground,
  });

  final Person person;
  final AvatarSize size;
  final Color? ring;
  final double ringWidth;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final d = size.dimension;
    final asset = person.avatarAsset;
    return Semantics(
      label: person.name,
      image: true,
      child: Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (background ?? AppColors.brandSoft),
          border: ring == null ? null : Border.all(color: ring!, width: ringWidth),
        ),
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        child: asset != null
            ? SizedBox.expand(
                child: ClipOval(child: Image.asset(asset, fit: BoxFit.cover)),
              )
            : Text(
                person.initials,
                style: AppText.labelS.copyWith(
                  fontSize: size.fontSize,
                  fontWeight: FontWeight.w700,
                  color: (foreground ?? AppColors.brand),
                ),
              ),
      ),
    );
  }
}

/// Overlapping avatars used in game cards.
class AvatarStack extends StatelessWidget {
  const AvatarStack(this.people, {super.key, this.size = AvatarSize.s, this.overlap = 6});

  final List<Person> people;
  final AvatarSize size;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    final d = size.dimension;
    final step = d - overlap;
    return SizedBox(
      width: step * (people.length - 1) + d,
      height: d,
      child: Stack(
        children: [
          for (var i = 0; i < people.length; i++)
            PositionedDirectional(
              start: step * i,
              child: Avatar(people[i], size: size, ring: AppColors.base),
            ),
        ],
      ),
    );
  }
}
