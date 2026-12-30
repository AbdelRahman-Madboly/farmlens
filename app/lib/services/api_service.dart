import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/cycle_log.dart';
import '../models/fusion_settings.dart';
import '../models/live_data.dart';
import '../models/node_status.dart';

/// Thin client for the node REST API (node/rpi/api.py).
///
/// Every call returns null / empty / false on any network or parse error, so
/// callers only have to handle "no data". Pass [client] in tests to stub HTTP.
/// [apiKey] is sent as X-API-Key on write requests when it is not empty.
class ApiService {
  final String baseUrl;
  final String apiKey;
  final http.Client _client;
  final Duration _timeout;

  ApiService(
    this.baseUrl, {
    http.Client? client,
    this.apiKey = '',
    Duration? timeout,
  })  : _client = client ?? http.Client(),
        _timeout = timeout ??
            const Duration(seconds: FarmLensConstants.apiTimeoutSeconds);

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  String imageUrl(String cycleId) => '$baseUrl/api/image/$cycleId';

  Map<String, String> _headers({bool json = false}) {
    final headers = <String, String>{};
    if (json) headers['Content-Type'] = 'application/json';
    if (apiKey.isNotEmpty) headers['X-API-Key'] = apiKey;
    return headers;
  }

  Future<Map<String, dynamic>?> _getJson(String path) async {
    try {
      final res = await _client.get(_uri(path)).timeout(_timeout);
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      return body is Map<String, dynamic> ? body : null;
    } catch (_) {
      return null;
    }
  }

  Future<NodeStatus?> getStatus() async {
    final json = await _getJson('/api/status');
    return json == null ? null : NodeStatus.fromJson(json);
  }

  Future<LiveData?> getLive() async {
    final json = await _getJson('/api/live');
    return json == null ? null : LiveData.fromJson(json);
  }

  Future<List<CycleLog>> getLogs({int limit = 50}) async {
    final json = await _getJson('/api/logs?limit=$limit');
    final logs = json?['logs'];
    if (logs is! List) return [];
    return logs
        .whereType<Map<String, dynamic>>()
        .map(CycleLog.fromJson)
        .toList();
  }

  Future<FusionSettings?> getSettings() async {
    final json = await _getJson('/api/settings');
    return json == null ? null : FusionSettings.fromJson(json);
  }

  Future<bool> postSettings(FusionSettings s) async {
    try {
      final res = await _client
          .post(
            _uri('/api/settings'),
            headers: _headers(json: true),
            body: jsonEncode(s.toJson()),
          )
          .timeout(_timeout);
      if (res.statusCode != 200) return false;
      final body = jsonDecode(res.body);
      return body is Map && body['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Triggers an immediate capture-infer-fuse-log cycle on the node.
  Future<LiveData?> triggerScan() async {
    try {
      final scanTimeout = _timeout > const Duration(seconds: 15)
          ? _timeout
          : const Duration(seconds: 15);
      final res = await _client
          .post(_uri('/api/scan'), headers: _headers())
          .timeout(scanTimeout);
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      return body is Map<String, dynamic> ? LiveData.fromJson(body) : null;
    } catch (_) {
      return null;
    }
  }

  /// Uploads a JPEG/PNG leaf photo for immediate inference & fusion on the node.
  Future<LiveData?> uploadAndScan(
    Uint8List imageBytes, {
    String filename = 'leaf.jpg',
  }) async {
    try {
      final req = http.MultipartRequest('POST', _uri('/api/scan/upload'));
      req.headers.addAll(_headers());
      req.files.add(
        http.MultipartFile.fromBytes('file', imageBytes, filename: filename),
      );
      final scanTimeout = _timeout > const Duration(seconds: 20)
          ? _timeout
          : const Duration(seconds: 20);
      final streamed = await _client.send(req).timeout(scanTimeout);
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      return body is Map<String, dynamic> ? LiveData.fromJson(body) : null;
    } catch (_) {
      return null;
    }
  }

  /// Requests synthesized WAV audio from the node's local Piper TTS endpoint.
  /// Returns null on HTTP 501 (Piper not installed), errors, or invalid WAV.
  Future<Uint8List?> fetchTtsAudio(String text, {String lang = 'ar'}) async {
    if (baseUrl.isEmpty || text.trim().isEmpty) return null;
    try {
      final ttsTimeout = _timeout > const Duration(seconds: 25)
          ? _timeout
          : const Duration(seconds: 25);
      final res = await _client
          .post(
            _uri('/api/tts'),
            headers: _headers(json: true),
            body: jsonEncode({'text': text, 'lang': lang}),
          )
          .timeout(ttsTimeout);
      if (res.statusCode != 200 || res.bodyBytes.length <= 44) return null;
      return res.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}
