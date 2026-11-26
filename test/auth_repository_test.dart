import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supawash/models/user.dart';
import 'package:supawash/repositories/auth_repository.dart';

void main() {
  const password = 'KampalaWash2025';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'updating details replaces sign-in identifiers and preserves password',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final repository = AuthRepository(prefs);
      await repository.ensureSeed();
      final signedIn = await repository.signIn('772123456', password);
      final original = signedIn.user!;

      final error = await repository.updateUser(
        User(
          id: original.id,
          fullName: 'Taylor O’Connor',
          phone: '701234567',
          email: 'taylor@example.com',
          createdAt: original.createdAt,
        ),
      );

      expect(error, isNull);
      expect((await repository.signIn('772123456', password)).error, isNotNull);
      expect(
        (await repository.signIn('brian.kigozi@gmail.com', password)).error,
        isNotNull,
      );
      expect(
        (await repository.signIn('701234567', password)).user?.fullName,
        'Taylor O’Connor',
      );
      expect(
        (await repository.signIn('taylor@example.com', password)).user?.phone,
        '701234567',
      );
    },
  );

  test(
    'does not overwrite another account when an email is already in use',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final repository = AuthRepository(prefs);
      await repository.ensureSeed();
      final original = (await repository.signIn('772123456', password)).user!;
      await repository.signUp(
        fullName: 'Other User',
        phone: '701111111',
        email: 'other@example.com',
        password: password,
      );

      final error = await repository.updateUser(
        User(
          id: original.id,
          fullName: original.fullName,
          phone: original.phone,
          email: 'other@example.com',
          createdAt: original.createdAt,
        ),
      );

      expect(error, 'This email is already registered');
      expect(
        (await repository.signIn('772123456', password)).user?.id,
        original.id,
      );
      expect(
        (await repository.signIn('other@example.com', password)).user?.fullName,
        'Other User',
      );
    },
  );
}
