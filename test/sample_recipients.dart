import 'package:strung/features/dashboard/data/models/recipient.dart';

RecipientModel sampleRecipient(String name, {String? id}) {
  final words = name.split(' ');
  return RecipientModel(
    id: id ?? name,
    firstName: words.first,
    lastName: words.length > 1 ? words.last : null,
    username: words.first.toLowerCase(),
  );
}

/// Six saved recipients, then three recent ones.
final sampleRecipients = [
  for (final name in [
    'James',
    'Mathew',
    'Mary',
    'Justin',
    'Sali',
    'Ada',
    'Shunsui Kyoraku',
    'Paul Mackenzie',
    'Theresa Henry',
  ])
    sampleRecipient(name),
];
