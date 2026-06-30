import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'aws_sig_v4.dart';
import 's3_config.dart';

class S3Service {
  S3Service(this.config) : _signer = AwsSigV4(config);

  final S3Config config;
  final AwsSigV4 _signer;

  Future<String> upload({
    required String key,
    required Uint8List bytes,
    required String contentType,
  }) async {
    _ensureConfigured();

    final uri = config.objectUri(key);
    final headers = _signer.signHeaders(
      method: 'PUT',
      uri: uri,
      body: bytes,
      contentType: contentType,
    );

    final response = await http.put(uri, headers: headers, body: bytes);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_cleanS3Error('S3 Upload fehlgeschlagen', response));
    }
    return config.publicUrl(key);
  }

  Future<void> delete(String key) async {
    _ensureConfigured();

    final uri = config.objectUri(key);
    final headers = _signer.signHeaders(method: 'DELETE', uri: uri, body: const []);
    final response = await http.delete(uri, headers: headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_cleanS3Error('S3 Delete fehlgeschlagen', response));
    }
  }

  String shareUrl(String key) {
    _ensureConfigured();

    if (config.publicBaseUrl.isNotEmpty) {
      return config.publicUrl(key);
    }

    return _signer
        .presignedGetUrl(
          uri: config.objectUri(key),
          expiresSeconds: config.linkExpiresSeconds,
        )
        .toString();
  }

  void _ensureConfigured() {
    final message = config.missingEnvMessage;
    if (message != null) throw Exception(message);
  }

  String _cleanS3Error(String title, http.Response response) {
    final body = response.body.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (body.isEmpty) return '$title (${response.statusCode}).';
    return '$title (${response.statusCode}): $body';
  }
}
