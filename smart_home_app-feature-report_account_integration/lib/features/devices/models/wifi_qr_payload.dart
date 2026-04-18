class WifiQrPayload {
  final String raw;
  final String ssid;
  final String password;
  final String authenticationType;
  final bool hidden;

  const WifiQrPayload({
    required this.raw,
    required this.ssid,
    required this.password,
    required this.authenticationType,
    required this.hidden,
  });

  factory WifiQrPayload.fromQrRaw(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith('WIFI:')) {
      throw const FormatException('Invalid Wi-Fi QR payload format');
    }

    final content = trimmed.substring(5);
    final fields = _parseWifiFields(content);
    final ssid = fields['S']?.trim() ?? '';
    final password = fields['P'] ?? '';
    final authenticationType = (fields['T']?.trim().isNotEmpty ?? false)
        ? fields['T']!.trim().toUpperCase()
        : 'WPA';
    final hidden = _parseBool(fields['H']);

    if (ssid.isEmpty) {
      throw const FormatException('Wi-Fi QR missing SSID');
    }

    return WifiQrPayload(
      raw: raw,
      ssid: _unescapeValue(ssid),
      password: _unescapeValue(password),
      authenticationType: authenticationType,
      hidden: hidden,
    );
  }

  static Map<String, String> _parseWifiFields(String content) {
    final fields = <String, String>{};
    final buffer = StringBuffer();
    String? currentKey;
    bool escaping = false;

    void commitCurrentField() {
      if (currentKey != null) {
        fields[currentKey!] = buffer.toString();
      }
      buffer.clear();
    }

    for (var i = 0; i < content.length; i++) {
      final char = content[i];

      if (escaping) {
        buffer.write(char);
        escaping = false;
        continue;
      }

      if (char == '\\') {
        escaping = true;
        continue;
      }

      if (char == ':' && currentKey == null) {
        currentKey = buffer.toString();
        buffer.clear();
        continue;
      }

      if (char == ';') {
        commitCurrentField();
        currentKey = null;
        continue;
      }

      buffer.write(char);
    }

    commitCurrentField();
    return fields;
  }

  static bool _parseBool(String? value) {
    if (value == null) {
      return false;
    }

    final normalized = value.trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'yes';
  }

  static String _unescapeValue(String value) {
    return value
        .replaceAll(r'\\', r'\')
        .replaceAll(r'\;', ';')
        .replaceAll(r'\:', ':')
        .replaceAll(r'\,', ',');
  }
}