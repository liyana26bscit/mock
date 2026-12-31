import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../models/complaint_attachment.dart';

class ComplaintAttachmentPicker extends StatefulWidget {
  const ComplaintAttachmentPicker({
    required this.attachments,
    required this.onChanged,
    super.key,
  });

  final List<ComplaintAttachment> attachments;
  final ValueChanged<List<ComplaintAttachment>> onChanged;

  @override
  State<ComplaintAttachmentPicker> createState() =>
      _ComplaintAttachmentPickerState();
}

class _ComplaintAttachmentPickerState extends State<ComplaintAttachmentPicker> {
  bool _isPicking = false;
  String? _errorMessage;
  int _nextAttachmentId = 0;

  Future<void> _pickFile() async {
    if (_isPicking) {
      return;
    }
    if (widget.attachments.length >= maxComplaintAttachments) {
      setState(() {
        _errorMessage =
            'You can attach up to $maxComplaintAttachments documents.';
      });
      return;
    }

    setState(() {
      _isPicking = true;
      _errorMessage = null;
    });

    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Choose a complaint document',
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (!mounted || file == null) {
        return;
      }

      final fileSize = file.lengthSync() ?? await file.length();
      if (!mounted) {
        return;
      }
      if (fileSize == null || fileSize <= 0) {
        setState(
          () => _errorMessage = 'The selected file is empty or unreadable.',
        );
        return;
      }
      if (fileSize > maxComplaintAttachmentBytes) {
        setState(() => _errorMessage = 'Each file must be 5 MB or smaller.');
        return;
      }

      final bytes = await file.readAsBytes();
      if (!mounted) {
        return;
      }
      if (bytes.length != fileSize) {
        setState(
          () => _errorMessage =
              'The selected file changed while it was being read. Choose it again.',
        );
        return;
      }

      final validation = validateComplaintAttachment(
        fileName: file.name,
        bytes: bytes,
      );
      if (!validation.isValid) {
        setState(
          () => _errorMessage =
              validation.errorMessage ?? 'The selected file is invalid.',
        );
        return;
      }

      final format = validation.format;
      if (format == null) {
        setState(
          () => _errorMessage = 'The selected file is invalid.',
        );
        return;
      }

      widget.onChanged([
        ...widget.attachments,
        ComplaintAttachment(
          id: 'complaint-attachment-${_nextAttachmentId++}',
          name: file.name,
          format: format,
          bytes: bytes,
        ),
      ]);
    } on PlatformException {
      if (mounted) {
        setState(
          () => _errorMessage =
              'The selected file could not be opened. Choose another file.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _remove(ComplaintAttachment attachment) {
    widget.onChanged(
      List.unmodifiable(
        widget.attachments.where((item) => item.id != attachment.id),
      ),
    );
  }

  Future<void> _preview(ComplaintAttachment attachment) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final screenSize = MediaQuery.sizeOf(dialogContext);
        final previewWidth =
            (screenSize.width - 140).clamp(120.0, 640.0).toDouble();
        final previewHeight =
            (screenSize.height - 220).clamp(180.0, 480.0).toDouble();

        return AlertDialog(
          title: Text(
            attachment.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          content: SizedBox(
            width: previewWidth,
            height: previewHeight,
            child: attachment.format == ComplaintAttachmentFormat.pdf
                ? PdfViewer.data(
                    attachment.bytes,
                    sourceName: attachment.id,
                    params: PdfViewerParams(
                      linkHandlerParams: PdfLinkHandlerParams(
                        onLinkTap: (_) {},
                        enableAutoLinkDetection: false,
                      ),
                      errorBannerBuilder: (context, error, stackTrace, ref) =>
                          const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'This PDF could not be previewed. It may be damaged '
                            'or password-protected.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  )
                : Image.memory(
                    attachment.bytes,
                    fit: BoxFit.contain,
                    cacheWidth: 1280,
                    cacheHeight: 1280,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Text(
                        'This image could not be previewed. Remove it and '
                        'choose another file.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close preview'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Supporting documents',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'PDF, JPG, or PNG; up to 5 MB each, with a maximum of '
          '$maxComplaintAttachments files. Files are checked and previewed on '
          'this device only; this demo does not upload them.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isPicking ||
                  widget.attachments.length >= maxComplaintAttachments
              ? null
              : _pickFile,
          icon: _isPicking
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.attach_file),
          label: Text(
            _isPicking
                ? 'Checking file...'
                : widget.attachments.length >= maxComplaintAttachments
                    ? 'Maximum files reached'
                    : 'Add document',
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorMessage!,
            style: TextStyle(color: colors.error),
          ),
        ],
        for (final attachment in widget.attachments)
          Card(
            child: ListTile(
              leading: Icon(
                attachment.format == ComplaintAttachmentFormat.pdf
                    ? Icons.picture_as_pdf_outlined
                    : Icons.image_outlined,
                color: colors.primary,
              ),
              title: Text(
                attachment.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${attachment.format.label} · '
                '${_formatFileSize(attachment.sizeInBytes)}',
              ),
              trailing: Wrap(
                spacing: 0,
                children: [
                  IconButton(
                    tooltip: 'Preview ${attachment.name}',
                    onPressed: () => _preview(attachment),
                    icon: const Icon(Icons.visibility_outlined),
                  ),
                  IconButton(
                    tooltip: 'Remove ${attachment.name}',
                    onPressed: () => _remove(attachment),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).round()} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
