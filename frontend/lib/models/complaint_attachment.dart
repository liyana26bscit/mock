import 'dart:typed_data';

enum ComplaintAttachmentFormat { pdf, jpg, png }

extension ComplaintAttachmentFormatLabel on ComplaintAttachmentFormat {
  String get label => switch (this) {
        ComplaintAttachmentFormat.pdf => 'PDF',
        ComplaintAttachmentFormat.jpg => 'JPG',
        ComplaintAttachmentFormat.png => 'PNG',
      };
}

class ComplaintAttachment {
  ComplaintAttachment({
    required this.id,
    required this.name,
    required this.format,
    required Uint8List bytes,
  }) : bytes = Uint8List.fromList(bytes);

  final String id;
  final String name;
  final ComplaintAttachmentFormat format;
  final Uint8List bytes;

  int get sizeInBytes => bytes.length;
}

class ComplaintAttachmentValidation {
  const ComplaintAttachmentValidation.valid(this.format) : errorMessage = null;

  const ComplaintAttachmentValidation.invalid(this.errorMessage) : format = null;

  final ComplaintAttachmentFormat? format;
  final String? errorMessage;

  bool get isValid => format != null && errorMessage == null;
}

const maxComplaintAttachmentBytes = 5 * 1024 * 1024;
const maxComplaintAttachments = 5;

ComplaintAttachmentValidation validateComplaintAttachment({
  required String fileName,
  required Uint8List bytes,
}) {
  if (bytes.isEmpty) {
    return const ComplaintAttachmentValidation.invalid(
      'The selected file is empty.',
    );
  }
  if (bytes.length > maxComplaintAttachmentBytes) {
    return const ComplaintAttachmentValidation.invalid(
      'Each file must be 5 MB or smaller.',
    );
  }

  final extension = fileName.split('.').last.toLowerCase();
  final format = switch (extension) {
    'pdf' => ComplaintAttachmentFormat.pdf,
    'jpg' || 'jpeg' => ComplaintAttachmentFormat.jpg,
    'png' => ComplaintAttachmentFormat.png,
    _ => null,
  };
  if (format == null) {
    return const ComplaintAttachmentValidation.invalid(
      'Choose a PDF, JPG, or PNG file.',
    );
  }

  final hasValidSignature = switch (format) {
    ComplaintAttachmentFormat.pdf =>
      _startsWith(bytes, const [0x25, 0x50, 0x44, 0x46, 0x2d]),
    ComplaintAttachmentFormat.jpg =>
      bytes.length >= 3 &&
          bytes[0] == 0xff &&
          bytes[1] == 0xd8 &&
          bytes[2] == 0xff,
    ComplaintAttachmentFormat.png => _startsWith(
        bytes,
        const [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
      ),
  };
  if (!hasValidSignature) {
    return const ComplaintAttachmentValidation.invalid(
      'The file contents do not match its extension.',
    );
  }

  return ComplaintAttachmentValidation.valid(format);
}

bool _startsWith(Uint8List bytes, List<int> signature) {
  if (bytes.length < signature.length) {
    return false;
  }
  for (var index = 0; index < signature.length; index++) {
    if (bytes[index] != signature[index]) {
      return false;
    }
  }
  return true;
}
