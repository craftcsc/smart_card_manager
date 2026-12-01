import 'package:equatable/equatable.dart';
import 'smart_card.dart';

final class AuthorizationOutcome extends Equatable {
  const AuthorizationOutcome({
    required this.approved,
    required this.reasonCode,
    required this.message,
    required this.updatedCard,
    this.authorizationCode,
  });

  final bool approved;
  final String reasonCode;
  final String message;
  final SmartCard updatedCard;
  final String? authorizationCode;

  @override
  List<Object?> get props => [
        approved,
        reasonCode,
        message,
        updatedCard,
        authorizationCode,
      ];
}
