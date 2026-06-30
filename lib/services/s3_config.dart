import 'package:flutter_dotenv/flutter_dotenv.dart';

class S3Config {
  const S3Config({
    required this.accessKeyId,
    required this.secretAccessKey,
    required this.region,
    required this.bucket,
    required this.prefix,
    required this.publicBaseUrl,
    required this.linkExpiresSeconds,
    required this.storageLimitBytes,
  });

  final String accessKeyId;
  final String secretAccessKey;
  final String region;
  final String bucket;
  final String prefix;
  final String publicBaseUrl;
  final int linkExpiresSeconds;
  final int storageLimitBytes;

  factory S3Config.fromEnv() {
    int parseInt(String key, int fallback) {
      return int.tryParse(dotenv.env[key] ?? '') ?? fallback;
    }

    final expires = parseInt('AWS_S3_LINK_EXPIRES_SECONDS', 604800).clamp(60, 604800);

    return S3Config(
      accessKeyId: dotenv.env['AWS_ACCESS_KEY_ID']?.trim() ?? '',
      secretAccessKey: dotenv.env['AWS_SECRET_ACCESS_KEY']?.trim() ?? '',
      region: dotenv.env['AWS_REGION']?.trim().isNotEmpty == true ? dotenv.env['AWS_REGION']!.trim() : 'eu-central-1',
      bucket: dotenv.env['AWS_S3_BUCKET']?.trim() ?? '',
      prefix: dotenv.env['AWS_S3_PREFIX']?.trim() ?? 'uploads',
      publicBaseUrl: dotenv.env['AWS_S3_PUBLIC_BASE_URL']?.trim() ?? '',
      linkExpiresSeconds: expires,
      storageLimitBytes: parseInt('STORAGE_LIMIT_BYTES', 5368709120),
    );
  }

  bool get isComplete => accessKeyId.isNotEmpty && secretAccessKey.isNotEmpty && bucket.isNotEmpty && region.isNotEmpty;

  String? get missingEnvMessage {
    final missing = <String>[];
    if (accessKeyId.isEmpty) missing.add('AWS_ACCESS_KEY_ID');
    if (secretAccessKey.isEmpty) missing.add('AWS_SECRET_ACCESS_KEY');
    if (bucket.isEmpty) missing.add('AWS_S3_BUCKET');
    if (region.isEmpty) missing.add('AWS_REGION');
    if (missing.isEmpty) return null;
    return 'Bitte in .env ergänzen: ${missing.join(', ')}';
  }

  String keyFor(String id, String fileName) {
    final cleanPrefix = prefix.replaceAll(RegExp(r'^/+|/+$'), '');
    final safeName = fileName
        .trim()
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final objectName = '$id-$safeName';
    return cleanPrefix.isEmpty ? objectName : '$cleanPrefix/$objectName';
  }

  Uri objectUri(String key) => Uri.https('$bucket.s3.$region.amazonaws.com', '/$key');

  String publicUrl(String key) {
    if (publicBaseUrl.isNotEmpty) {
      final base = publicBaseUrl.replaceAll(RegExp(r'/+$'), '');
      final cleanKey = key.replaceAll(RegExp(r'^/+'), '');
      return '$base/$cleanKey';
    }
    return objectUri(key).toString();
  }
}
