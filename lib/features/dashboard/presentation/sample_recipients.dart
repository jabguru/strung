import 'package:equatable/equatable.dart';
import 'package:strung/gen/assets.gen.dart';

/// A Strung user money can be sent to. The search endpoint's model replaces
/// this once there is one.
class Recipient extends Equatable {
  const Recipient({
    required this.name,
    required this.username,
    required this.image,
    this.hasBadge = true,
  });

  final String name;

  /// Without the @.
  final String username;
  final AssetGenImage image;

  /// Whether lists show the Strung badge on their photo.
  final bool hasBadge;

  @override
  List<Object?> get props => [name, username];
}

/// Stands in for the people the API will return.
class SampleRecipients {
  SampleRecipients._();

  static final saved = [
    Recipient(
      name: 'James',
      username: 'james',
      image: Assets.images.avatarJames,
    ),
    Recipient(
      name: 'Mathew',
      username: 'mathew',
      image: Assets.images.avatarMathew,
    ),
    Recipient(name: 'Mary', username: 'mary', image: Assets.images.avatarMary),
    Recipient(
      name: 'Justin',
      username: 'justin',
      image: Assets.images.avatarJustin,
    ),
    Recipient(
      name: 'Sali',
      username: 'sali',
      image: Assets.images.avatarSali,
      hasBadge: false,
    ),
    Recipient(
      name: 'Justin',
      username: 'justin2',
      image: Assets.images.avatarMary,
      hasBadge: false,
    ),
  ];

  static final recent = [
    Recipient(
      name: 'Shunsui Kyoraku',
      username: 'kyōkotsu',
      image: Assets.images.avatarShunsui,
    ),
    Recipient(
      name: 'Paul Mackenzie',
      username: 'maczie',
      image: Assets.images.avatarJames,
    ),
    Recipient(
      name: 'Theresa Henry',
      username: 'pinky12',
      image: Assets.images.avatarTheresa,
    ),
  ];

  /// Everyone who can be found by searching.
  static final all = [
    ...recent,
    Recipient(
      name: 'Sam Hunt',
      username: 'maczie',
      image: Assets.images.avatarJames,
    ),
    Recipient(
      name: 'Sarah Hill',
      username: 'pinky12',
      image: Assets.images.avatarTheresa,
    ),
    ...saved,
  ];
}
