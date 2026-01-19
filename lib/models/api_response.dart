class ApiResponse<T> {
  final T? data;
  final String? error;
  final int statusCode;
  final bool success;

  ApiResponse({
    this.data,
    this.error,
    required this.statusCode,
  }) : success = statusCode >= 200 && statusCode < 300;

  factory ApiResponse.success(T data, {int statusCode = 200}) {
    return ApiResponse(
      data: data,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.error(String message, {int statusCode = 500}) {
    return ApiResponse(
      error: message,
      statusCode: statusCode,
    );
  }
}
