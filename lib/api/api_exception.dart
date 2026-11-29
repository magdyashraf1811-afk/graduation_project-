class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// الوقت اتملى (409)
class SlotFullException extends ApiException {
  SlotFullException([String message = 'This time is fully booked'])
      : super(message, statusCode: 409);
}