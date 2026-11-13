import 'dart:convert';
import 'dart:typed_data';

/// Cryptographic License Verification module.
///
/// Verifies build-time injected license tokens (`--dart-define=LICENSE_TOKEN=...`)
/// using HMAC-SHA256 signature verification without external package dependencies.
class LicenseVerifier {
  /// Internal HMAC secret key used for verifying license tokens.
  /// This key ensures tokens cannot be forged without the generator tool.
  static const String _hmacSecret =
      'CPMA_SECURE_HMAC_LICENSE_KEY_v1_9f83a27b4e109d6c';

  /// Injected token passed via `--dart-define=LICENSE_TOKEN=...` at build/run time.
  static const String _rawToken = String.fromEnvironment('LICENSE_TOKEN');

  /// Evaluates whether the current license is expired or invalid.
  ///
  /// Returns [true] if the license is expired, missing, or has an invalid signature.
  /// Returns [false] ONLY if a valid, unexpired, signed token is provided.
  static bool get isLicenseExpired {
    if (_rawToken.isEmpty) {
      // No token supplied via --dart-define=LICENSE_TOKEN=...
      return true;
    }

    final tokenParts = _rawToken.split('.');
    if (tokenParts.length != 2) {
      // Malformed token format
      return true;
    }

    final payloadBase64 = tokenParts[0];
    final providedSignature = tokenParts[1];

    // 1. Verify HMAC-SHA256 signature
    final expectedSignature = _generateHmac(payloadBase64, _hmacSecret);
    if (expectedSignature != providedSignature) {
      // Signature mismatch - token was tampered with or forged
      return true;
    }

    // 2. Decode payload & check expiration date
    try {
      final jsonString = utf8.decode(
        base64Url.decode(base64Url.normalize(payloadBase64)),
      );
      final payload = jsonDecode(jsonString) as Map<String, dynamic>;

      final expiryStr = payload['expiry'] as String?;
      if (expiryStr == null) return true;

      final expiryDate = DateTime.parse(expiryStr);
      // License is expired if current time is after expiryDate (end of expiry day)
      final endOfExpiryDay = DateTime(
        expiryDate.year,
        expiryDate.month,
        expiryDate.day,
        23,
        59,
        59,
      );

      return DateTime.now().isAfter(endOfExpiryDay);
    } catch (_) {
      // Error decoding payload or parsing date
      return true;
    }
  }

  /// Calculates HMAC-SHA256 signature string.
  static String _generateHmac(String data, String key) {
    return _Sha256Hmac.hmacHex(
      Uint8List.fromList(utf8.encode(data)),
      Uint8List.fromList(utf8.encode(key)),
    );
  }

  /// Creates a signed license token string for a given expiry date and secret key.
  static String createToken(
    String expiryDate, {
    String secretKey = _hmacSecret,
  }) {
    final payloadMap = {
      'expiry': expiryDate,
      'iat': DateTime.now().toIso8601String(),
    };
    final payloadJson = jsonEncode(payloadMap);
    final payloadBase64 = base64Url
        .encode(utf8.encode(payloadJson))
        .replaceAll('=', '');
    final signature = _generateHmac(payloadBase64, secretKey);
    return '$payloadBase64.$signature';
  }
}

/// Pure Dart SHA-256 and HMAC-SHA256 engine with zero external dependencies.
class _Sha256Hmac {
  static const List<int> _k = [
    0x428a2f98,
    0x71374491,
    0xb5c0fbcf,
    0xe9b5dba5,
    0x3956c25b,
    0x59f111f1,
    0x923f82a4,
    0xab1c5ed5,
    0xd807aa98,
    0x12835b01,
    0x243185be,
    0x550c7dc3,
    0x72be5d74,
    0x80deb1fe,
    0x9bdc06a7,
    0xc19bf174,
    0xe49b69c1,
    0xefbe4786,
    0x0fc19dc6,
    0x240ca1cc,
    0x2de92c6f,
    0x4a7484aa,
    0x5cb0a9dc,
    0x76f988da,
    0x983e5152,
    0xa831c66d,
    0xb00327c8,
    0xbf597fc7,
    0xc6e00bf3,
    0xd5a79147,
    0x06ca6351,
    0x14292967,
    0x27b70a85,
    0x2e1b2138,
    0x4d2c6dfc,
    0x53380d13,
    0x650a7354,
    0x766a0abb,
    0x81c2c92e,
    0x92722c85,
    0xa2bfe8a1,
    0xa81a664b,
    0xc24b8b70,
    0xc76c51a3,
    0xd192e819,
    0xd6990624,
    0xf40e3585,
    0x106aa070,
    0x19a4c116,
    0x1e376c08,
    0x2748774c,
    0x34b0bcb5,
    0x391c0cb3,
    0x4ed8aa4a,
    0x5b9cca4f,
    0x682e6ff3,
    0x748f82ee,
    0x78a5636f,
    0x84c87814,
    0x8cc70208,
    0x90befffa,
    0xa4506ceb,
    0xbef4a3f7,
    0xc67178f2,
  ];

  static Uint8List _hash(Uint8List bytes) {
    int h0 = 0x6a09e667;
    int h1 = 0xbb67ae85;
    int h2 = 0x3c6ef372;
    int h3 = 0xa54ff53a;
    int h4 = 0x510e527f;
    int h5 = 0x9b05688c;
    int h6 = 0x1f83d9ab;
    int h7 = 0x5be0cd19;

    final bitLength = bytes.length * 8;
    final paddedLength = ((bytes.length + 9 + 63) ~/ 64) * 64;
    final padded = Uint8List(paddedLength);
    padded.setRange(0, bytes.length, bytes);
    padded[bytes.length] = 0x80;

    final bd = ByteData.view(padded.buffer);
    bd.setUint64(paddedLength - 8, bitLength, Endian.big);

    final w = Int32List(64);

    for (int i = 0; i < paddedLength; i += 64) {
      for (int t = 0; t < 16; t++) {
        w[t] = bd.getInt32(i + t * 4, Endian.big);
      }
      for (int t = 16; t < 64; t++) {
        final s0 =
            _rotr(w[t - 15], 7) ^ _rotr(w[t - 15], 18) ^ (w[t - 15] >>> 3);
        final s1 =
            _rotr(w[t - 2], 17) ^ _rotr(w[t - 2], 19) ^ (w[t - 2] >>> 10);
        w[t] = (w[t - 16] + s0 + w[t - 7] + s1) & 0xFFFFFFFF;
      }

      int a = h0, b = h1, c = h2, d = h3, e = h4, f = h5, g = h6, h = h7;

      for (int t = 0; t < 64; t++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ (~e & g);
        final temp1 = (h + s1 + ch + _k[t] + w[t]) & 0xFFFFFFFF;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xFFFFFFFF;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xFFFFFFFF;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xFFFFFFFF;
      }

      h0 = (h0 + a) & 0xFFFFFFFF;
      h1 = (h1 + b) & 0xFFFFFFFF;
      h2 = (h2 + c) & 0xFFFFFFFF;
      h3 = (h3 + d) & 0xFFFFFFFF;
      h4 = (h4 + e) & 0xFFFFFFFF;
      h5 = (h5 + f) & 0xFFFFFFFF;
      h6 = (h6 + g) & 0xFFFFFFFF;
      h7 = (h7 + h) & 0xFFFFFFFF;
    }

    final result = ByteData(32);
    result.setInt32(0, h0, Endian.big);
    result.setInt32(4, h1, Endian.big);
    result.setInt32(8, h2, Endian.big);
    result.setInt32(12, h3, Endian.big);
    result.setInt32(16, h4, Endian.big);
    result.setInt32(20, h5, Endian.big);
    result.setInt32(24, h6, Endian.big);
    result.setInt32(28, h7, Endian.big);
    return result.buffer.asUint8List();
  }

  static int _rotr(int x, int n) => ((x >>> n) | (x << (32 - n))) & 0xFFFFFFFF;

  static String hmacHex(Uint8List data, Uint8List key) {
    Uint8List k = key;
    if (k.length > 64) {
      k = _hash(k);
    }
    if (k.length < 64) {
      final paddedK = Uint8List(64);
      paddedK.setRange(0, k.length, k);
      k = paddedK;
    }

    final oPad = Uint8List(64);
    final iPad = Uint8List(64);
    for (int i = 0; i < 64; i++) {
      oPad[i] = k[i] ^ 0x5c;
      iPad[i] = k[i] ^ 0x36;
    }

    final inner = Uint8List(64 + data.length);
    inner.setRange(0, 64, iPad);
    inner.setRange(64, inner.length, data);
    final innerHash = _hash(inner);

    final outer = Uint8List(64 + 32);
    outer.setRange(0, 64, oPad);
    outer.setRange(64, outer.length, innerHash);
    final outerHash = _hash(outer);

    return outerHash.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
