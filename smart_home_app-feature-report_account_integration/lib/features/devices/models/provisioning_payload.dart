import 'dart:convert';

class ProvisioningPayload {
  final String raw;
  final String version;
  final String name;
  final String pop;
  final String transport;

  const ProvisioningPayload({
    required this.raw,
    required this.version,
    required this.name,
    required this.pop,
    required this.transport,
  });

  factory ProvisioningPayload.fromQrRaw(String raw) {
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid QR payload format');
    }

    final version = (decoded['ver'] ?? '').toString().trim();
    final name = (decoded['name'] ?? '').toString().trim();
    final pop = (decoded['pop'] ?? '').toString().trim();
    final transport = (decoded['transport'] ?? '').toString().trim();

    if (version.isEmpty || name.isEmpty || pop.isEmpty || transport.isEmpty) {
      throw const FormatException('Missing required provisioning fields');
    }

    return ProvisioningPayload(
      raw: raw,
      version: version,
      name: name,
      pop: pop,
      transport: transport,
    );
  }
}
