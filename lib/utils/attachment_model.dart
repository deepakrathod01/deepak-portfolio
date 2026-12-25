import 'dart:typed_data';

class PickedAttachment {
  final String name;
  final Uint8List bytes;
  final int sizeBytes;

  const PickedAttachment({
    required this.name,
    required this.bytes,
    required this.sizeBytes,
  });
}
