class Failure implements Exception {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class AlreadyClaimedFailure extends Failure {
  const AlreadyClaimedFailure([super.message = 'Item has already been claimed.']);
}