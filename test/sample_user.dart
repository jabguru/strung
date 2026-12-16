import 'package:strung/features/authentication/data/models/user.dart';

UserModel sampleUser({
  double balance = 2000000.50,
  String? accountNumber = '1234567890',
}) => UserModel(
  id: 'user-1',
  firstName: 'Jason',
  username: 'bigshark001',
  email: 'jason@example.com',
  balance: balance,
  accountNumber: accountNumber,
);
