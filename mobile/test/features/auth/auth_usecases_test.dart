import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_card_manager/core/error/app_failure.dart';
import 'package:smart_card_manager/core/error/result.dart';
import 'package:smart_card_manager/features/auth/domain/entities/auth_user.dart';
import 'package:smart_card_manager/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_card_manager/features/auth/domain/usecases/auth_usecases.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late LoginUseCase loginUseCase;
  late RegisterUseCase registerUseCase;

  setUp(() {
    repository = _MockAuthRepository();
    loginUseCase = LoginUseCase(repository);
    registerUseCase = RegisterUseCase(repository);
  });

  group('Auth UseCases', () {
    test('LoginUseCase rejects invalid email without hitting repository',
        () async {
      final result = await loginUseCase(email: 'invalid', password: 'Bam2026!');

      expect(result.isFailure, isTrue);
      result.when(
        success: (_) => fail('Expected failure'),
        failure: (f) => expect(f, isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });

    test('LoginUseCase delegates valid credentials to repository', () async {
      const user = AuthUser(
        id: 'usr_1',
        email: 'cliente@bam.com.gt',
        fullName: 'Estuardo Santos',
        role: 'customer',
      );
      when(
        () => repository.login(
          email: 'cliente@bam.com.gt',
          password: 'Bam2026!',
        ),
      ).thenAnswer((_) async => const Success(user));

      final result = await loginUseCase(
        email: ' cliente@bam.com.gt ',
        password: 'Bam2026!',
      );

      expect(result.isSuccess, isTrue);
      result.when(
        success: (u) => expect(u, user),
        failure: (_) => fail('Expected success'),
      );
    });

    test('RegisterUseCase enforces strong password rules', () async {
      final result = await registerUseCase(
        fullName: 'Estuardo Santos',
        email: 'nuevo@bam.com.gt',
        password: 'weakpassword',
      );

      expect(result.isFailure, isTrue);
      verifyZeroInteractions(repository);
    });
  });
}
