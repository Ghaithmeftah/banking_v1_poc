sealed class CardFailure implements Exception {
  const CardFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class CardNotFound extends CardFailure {
  const CardNotFound() : super('Card not found.');
}

class InvalidCardState extends CardFailure {
  const InvalidCardState() : super('This action is not allowed for this card.');
}

class AuthenticationRequired extends CardFailure {
  const AuthenticationRequired() : super('Verification failed or cancelled.');
}
