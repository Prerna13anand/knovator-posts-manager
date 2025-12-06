import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../error/exceptions.dart';

class NetworkService {
  final http.Client client;

  NetworkService({http.Client? client}) : client = client ?? http.Client();

  Future<dynamic> get(String url) async {
    try {
      final response = await client.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw NetworkException('Request timeout. Please check your internet connection.');
        },
      );

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw NetworkException('Unable to connect to server.');
    } catch (e) {
      if (e is NetworkException || e is ServerException) {
        rethrow;
      }
      throw NetworkException('Unexpected error occurred: ${e.toString()}');
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return json.decode(response.body);
      } catch (e) {
        throw ServerException('Invalid response format from server.');
      }
    } else if (response.statusCode >= 400 && response.statusCode < 500) {
      throw ServerException('Client error: ${response.statusCode}');
    } else if (response.statusCode >= 500) {
      throw ServerException('Server error. Please try again later.');
    } else {
      throw ServerException('Unexpected error: ${response.statusCode}');
    }
  }
}
