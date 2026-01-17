import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static String? userToken =
      'eyJhbGciOiJIUzI1NiIsImtpZCI6Im5JTnM1eDVlL054WkFjQkYiLCJ0eXAiOiJKV1QifQ.eyJpc3MiOiJodHRwczovL3lqaGp0YXhldHhud2prdGJvYXB6LnN1cGFiYXNlLmNvL2F1dGgvdjEiLCJzdWIiOiI2ZjVmYmNiYi0wOTVhLTQyNjYtODViNi04OTM5NjY4ZWMwYTMiLCJhdWQiOiJhdXRoZW50aWNhdGVkIiwiZXhwIjoxNzY4NTkwMjY5LCJpYXQiOjE3Njg1ODY2NjksImVtYWlsIjoic3R1ZGVudCsxNzY4NTg2NjY4QGV4YW1wbGUuY29tIiwicGhvbmUiOiIiLCJhcHBfbWV0YWRhdGEiOnsicHJvdmlkZXIiOiJlbWFpbCIsInByb3ZpZGVycyI6WyJlbWFpbCJdfSwidXNlcl9tZXRhZGF0YSI6eyJlbWFpbCI6InN0dWRlbnQrMTc2ODU4NjY2OEBleGFtcGxlLmNvbSIsImVtYWlsX3ZlcmlmaWVkIjp0cnVlLCJncmFkZSI6IjEwIiwibmFtZSI6IlRlc3QgU3R1ZGVudCIsInBob25lX3ZlcmlmaWVkIjpmYWxzZSwicm9sZSI6InN0dWRlbnQiLCJzY2hvb2wiOiJUZXN0IEhpZ2giLCJzdWIiOiI2ZjVmYmNiYi0wOTVhLTQyNjYtODViNi04OTM5NjY4ZWMwYTMifSwicm9sZSI6ImF1dGhlbnRpY2F0ZWQiLCJhYWwiOiJhYWwxIiwiYW1yIjpbeyJtZXRob2QiOiJwYXNzd29yZCIsInRpbWVzdGFtcCI6MTc2ODU4NjY2OX1dLCJzZXNzaW9uX2lkIjoiMTIzNzM4NGEtNDIyYS00ZjUwLThhZmEtODRmMTkxYWNiNjg1IiwiaXNfYW5vbnltb3VzIjpmYWxzZX0.pzo2DdD0GDLPnrR8xsm6Q0ruDtD-c49rJoaiRekv2yA';
  static String? _appSubdomain;

  static int? _currentUserId; // Current user ID variable

  static int? get currentUserId => _currentUserId;

  static int? _currentAppId;

  static String? get appSubdomain => _appSubdomain;

  static int? get currentAppId => _currentAppId;

  static void setUserId(int id) {
    _currentUserId = id;
  }

  static void setAppId(int id) {
    _currentAppId = id;
  }

  static void setToken(String token) {
    userToken = token;
  }

  static void setAppSubdomain(String subdomain) {
    _appSubdomain = subdomain;
  }

  static Map<String, String> _getHeaders({
    Map<String, String>? additionalHeaders,
  }) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (userToken != null) 'Authorization': 'Bearer ${userToken!}',
      if (_appSubdomain != null) 'x-app': _appSubdomain!,
      if (_currentAppId != null) 'X-App-Id': _currentAppId!.toString(),
    };
    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }
    return headers;
  }

  static Future<http.Response> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    return await http.get(
      Uri.parse(url),
      headers: _getHeaders(additionalHeaders: headers),
    );
  }

  static Future<http.Response> post(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    return await http.post(
      Uri.parse(url),
      headers: _getHeaders(additionalHeaders: headers),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  static Future<http.Response> put(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    return await http.put(
      Uri.parse(url),
      headers: _getHeaders(additionalHeaders: headers),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  static Future<http.Response> delete(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    return await http.delete(
      Uri.parse(url),
      headers: _getHeaders(additionalHeaders: headers),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  static Future<http.Response> postMultipart(
    String url, {
    required Map<String, dynamic> data,
    List<File> files = const [],
    String fieldName = 'attachments',
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse(url));
    request.headers.addAll(_getHeaders());
    request.fields.addAll(
      data.map((key, value) => MapEntry(key, value.toString())),
    );
    for (var file in files) {
      request.files.add(
        await http.MultipartFile.fromPath(fieldName, file.path),
      );
    }
    var streamedResponse = await request.send();
    return http.Response.fromStream(streamedResponse);
  }

  static Future<http.Response> putMultipart(
    String url, {
    required Map<String, dynamic> data,
    List<File> files = const [],
    String fieldName = 'attachments',
  }) async {
    var request = http.MultipartRequest('PUT', Uri.parse(url));
    request.headers.addAll(_getHeaders());
    request.fields.addAll(
      data.map((key, value) => MapEntry(key, value.toString())),
    );
    for (var file in files) {
      request.files.add(
        await http.MultipartFile.fromPath(fieldName, file.path),
      );
    }
    var streamedResponse = await request.send();
    return http.Response.fromStream(streamedResponse);
  }

  static void clear() {
    userToken = null;
    _appSubdomain = null;
  }
}
