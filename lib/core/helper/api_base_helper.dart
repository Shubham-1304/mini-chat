import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class NoInternetException implements Exception {
  final String message;

  NoInternetException([this.message = 'No internet connection available']);

  @override
  String toString() => message;
}

class ConnectionTimeoutException implements Exception {
  final String message;

  ConnectionTimeoutException(
      [this.message = 'Connection timeout. Please try again']);

  @override
  String toString() => message;
}

class BadRequestException implements Exception {
  final String message;

  BadRequestException([this.message = 'Invalid request']);

  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException([this.message = 'Unauthorized access']);

  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;

  NotFoundException([this.message = 'Resource not found']);

  @override
  String toString() => message;
}

class InternalServerException implements Exception {
  final String message;

  InternalServerException([this.message = 'Internal server error']);

  @override
  String toString() => message;
}

class FetchDataException implements Exception {
  final String message;

  FetchDataException([this.message = 'Error occurred while fetching data']);

  @override
  String toString() => message;
}

class ApiBaseHelper {
  static const String baseUrl = 'https://api.example.com';

  static const Duration timeout = Duration(minutes: 1);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri _buildUri(String endpoint, bool exactEndpoint) {
    if (exactEndpoint) {
      return Uri.parse(endpoint);
    }
    return Uri.parse('$baseUrl$endpoint');
  }

  Future<dynamic> get({
    required String endpoint,
    Map<String, String>? headers,
    bool exactEndpoint = false,
  }) async {
    try {
      final uri = _buildUri(endpoint, exactEndpoint);
      final response = await http
          .get(
            uri,
            headers: headers ?? _headers,
          )
          .timeout(
            timeout,
            onTimeout: () => throw ConnectionTimeoutException(),
          );

      return _processResponse(response);
    } on SocketException {
      throw NoInternetException();
    } on TimeoutException {
      throw ConnectionTimeoutException();
    } on ConnectionTimeoutException {
      rethrow;
    } on NoInternetException {
      rethrow;
    } catch (e) {
      throw FetchDataException('GET request failed: ${e.toString()}');
    }
  }

  Future<dynamic> post({
    required String endpoint,
    required dynamic body,
    Map<String, String>? headers,
    bool exactEndpoint = false,
  }) async {
    try {
      final uri = _buildUri(endpoint, exactEndpoint);
      final response = await http
          .post(
            uri,
            headers: headers ?? _headers,
            body: json.encode(body),
          )
          .timeout(
            timeout,
            onTimeout: () => throw ConnectionTimeoutException(),
          );

      return _processResponse(response);
    } on SocketException {
      throw NoInternetException();
    } on TimeoutException {
      throw ConnectionTimeoutException();
    } on ConnectionTimeoutException {
      rethrow;
    } on NoInternetException {
      rethrow;
    } catch (e) {
      throw FetchDataException('POST request failed: ${e.toString()}');
    }
  }

  Future<dynamic> put({
    required String endpoint,
    required dynamic body,
    Map<String, String>? headers,
    bool exactEndpoint = false,
  }) async {
    try {
      final uri = _buildUri(endpoint, exactEndpoint);
      final response = await http
          .put(
            uri,
            headers: headers ?? _headers,
            body: json.encode(body),
          )
          .timeout(
            timeout,
            onTimeout: () => throw ConnectionTimeoutException(),
          );

      return _processResponse(response);
    } on SocketException {
      throw NoInternetException();
    } on TimeoutException {
      throw ConnectionTimeoutException();
    } on ConnectionTimeoutException {
      rethrow;
    } on NoInternetException {
      rethrow;
    } catch (e) {
      throw FetchDataException('PUT request failed: ${e.toString()}');
    }
  }

  Future<dynamic> patch({
    required String endpoint,
    required dynamic body,
    Map<String, String>? headers,
    bool exactEndpoint = false,
  }) async {
    try {
      final uri = _buildUri(endpoint, exactEndpoint);
      final response = await http
          .patch(
            uri,
            headers: headers ?? _headers,
            body: json.encode(body),
          )
          .timeout(
            timeout,
            onTimeout: () => throw ConnectionTimeoutException(),
          );

      return _processResponse(response);
    } on SocketException {
      throw NoInternetException();
    } on TimeoutException {
      throw ConnectionTimeoutException();
    } on ConnectionTimeoutException {
      rethrow;
    } on NoInternetException {
      rethrow;
    } catch (e) {
      throw FetchDataException('PATCH request failed: ${e.toString()}');
    }
  }

  Future<dynamic> delete({
    required String endpoint,
    Map<String, String>? headers,
    bool exactEndpoint = false,
  }) async {
    try {
      final uri = _buildUri(endpoint, exactEndpoint);
      final response = await http
          .delete(
            uri,
            headers: headers ?? _headers,
          )
          .timeout(
            timeout,
            onTimeout: () => throw ConnectionTimeoutException(),
          );

      return _processResponse(response);
    } on SocketException {
      throw NoInternetException();
    } on TimeoutException {
      throw ConnectionTimeoutException();
    } on ConnectionTimeoutException {
      rethrow;
    } on NoInternetException {
      rethrow;
    } catch (e) {
      throw FetchDataException('DELETE request failed: ${e.toString()}');
    }
  }

  dynamic _processResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
      case 202:
        try {
          if (response.body.isEmpty) {
            return null;
          }
          return json.decode(response.body);
        } catch (e) {
          throw FetchDataException(
              'Failed to parse response: ${e.toString()}');
        }

      case 400:
        throw BadRequestException(
            _getErrorMessage(response) ?? 'Bad request');

      case 401:
      case 403:
        throw UnauthorizedException(
            _getErrorMessage(response) ?? 'Unauthorized access');

      case 404:
        throw NotFoundException(
            _getErrorMessage(response) ?? 'Resource not found');

      case 500:
      case 502:
      case 503:
        throw InternalServerException(
            _getErrorMessage(response) ?? 'Internal server error');

      default:
        throw FetchDataException(
            'Error occurred with status code: ${response.statusCode}. ${_getErrorMessage(response) ?? ''}');
    }
  }

  String? _getErrorMessage(http.Response response) {
    try {
      if (response.body.isNotEmpty) {
        final responseJson = json.decode(response.body);
        return responseJson['message'] ??
            responseJson['error'] ??
            responseJson['detail'];
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}

