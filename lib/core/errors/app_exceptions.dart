enum RateLimitKind { likes, messages }

class RateLimitException implements Exception {
  const RateLimitException(this.kind);

  final RateLimitKind kind;

  @override
  String toString() => 'RateLimitException(${kind.name})';
}
