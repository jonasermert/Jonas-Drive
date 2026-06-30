import 'dart:convert';

import 'package:crypto/crypto.dart';

import 's3_config.dart';

class AwsSigV4 {
  AwsSigV4(this.config);

  final S3Config config;

  Map<String, String> signHeaders({
    required String method,
    required Uri uri,
    required List<int> body,
    String contentType = 'application/octet-stream',
  }) {
    final now = DateTime.now().toUtc();
    final amzDate = _amzDate(now);
    final dateStamp = _dateStamp(now);
    final payloadHash = sha256.convert(body).toString();
    final headers = <String, String>{
      'content-type': contentType,
      'host': uri.host,
      'x-amz-content-sha256': payloadHash,
      'x-amz-date': amzDate,
    };

    final canonicalHeaders = _canonicalHeaders(headers);
    final signedHeaders = _signedHeaders(headers);
    final canonicalRequest = [
      method,
      _canonicalUri(uri),
      _canonicalQuery(uri.queryParametersAll),
      canonicalHeaders,
      signedHeaders,
      payloadHash,
    ].join('\n');

    final credentialScope = '$dateStamp/${config.region}/s3/aws4_request';
    final stringToSign = [
      'AWS4-HMAC-SHA256',
      amzDate,
      credentialScope,
      sha256.convert(utf8.encode(canonicalRequest)).toString(),
    ].join('\n');

    final signature = Hmac(sha256, _signingKey(dateStamp)).convert(utf8.encode(stringToSign)).toString();

    return {
      ...headers,
      'Authorization': 'AWS4-HMAC-SHA256 Credential=${config.accessKeyId}/$credentialScope, SignedHeaders=$signedHeaders, Signature=$signature',
    };
  }

  Uri presignedGetUrl({required Uri uri, required int expiresSeconds}) {
    final now = DateTime.now().toUtc();
    final amzDate = _amzDate(now);
    final dateStamp = _dateStamp(now);
    final credentialScope = '$dateStamp/${config.region}/s3/aws4_request';

    final query = <String, List<String>>{
      'X-Amz-Algorithm': ['AWS4-HMAC-SHA256'],
      'X-Amz-Credential': ['${config.accessKeyId}/$credentialScope'],
      'X-Amz-Date': [amzDate],
      'X-Amz-Expires': [expiresSeconds.toString()],
      'X-Amz-SignedHeaders': ['host'],
    };

    final canonicalRequest = [
      'GET',
      _canonicalUri(uri),
      _canonicalQuery(query),
      'host:${uri.host}\n',
      'host',
      'UNSIGNED-PAYLOAD',
    ].join('\n');

    final stringToSign = [
      'AWS4-HMAC-SHA256',
      amzDate,
      credentialScope,
      sha256.convert(utf8.encode(canonicalRequest)).toString(),
    ].join('\n');

    final signature = Hmac(sha256, _signingKey(dateStamp)).convert(utf8.encode(stringToSign)).toString();
    query['X-Amz-Signature'] = [signature];

    return uri.replace(query: _canonicalQuery(query));
  }

  String _canonicalHeaders(Map<String, String> headers) {
    final sorted = Map.fromEntries(headers.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
    return sorted.entries.map((entry) => '${entry.key.toLowerCase()}:${entry.value.trim()}\n').join();
  }

  String _signedHeaders(Map<String, String> headers) {
    final keys = headers.keys.map((key) => key.toLowerCase()).toList()..sort();
    return keys.join(';');
  }

  String _canonicalUri(Uri uri) {
    return uri.pathSegments.map(_encode).join('/').replaceFirst(RegExp(r'^'), '/');
  }

  String _canonicalQuery(Map<String, List<String>> parameters) {
    final pairs = <MapEntry<String, String>>[];
    for (final entry in parameters.entries) {
      for (final value in entry.value) {
        pairs.add(MapEntry(entry.key, value));
      }
    }
    pairs.sort((a, b) {
      final keyCompare = _encode(a.key).compareTo(_encode(b.key));
      if (keyCompare != 0) return keyCompare;
      return _encode(a.value).compareTo(_encode(b.value));
    });
    return pairs.map((entry) => '${_encode(entry.key)}=${_encode(entry.value)}').join('&');
  }

  String _encode(String value) {
    return Uri.encodeComponent(value).replaceAll('+', '%20').replaceAll('*', '%2A').replaceAll('%7E', '~');
  }

  List<int> _signingKey(String dateStamp) {
    final kDate = Hmac(sha256, utf8.encode('AWS4${config.secretAccessKey}')).convert(utf8.encode(dateStamp)).bytes;
    final kRegion = Hmac(sha256, kDate).convert(utf8.encode(config.region)).bytes;
    final kService = Hmac(sha256, kRegion).convert(utf8.encode('s3')).bytes;
    return Hmac(sha256, kService).convert(utf8.encode('aws4_request')).bytes;
  }

  String _amzDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${date.year}${two(date.month)}${two(date.day)}T${two(date.hour)}${two(date.minute)}${two(date.second)}Z';
  }

  String _dateStamp(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${date.year}${two(date.month)}${two(date.day)}';
  }
}
