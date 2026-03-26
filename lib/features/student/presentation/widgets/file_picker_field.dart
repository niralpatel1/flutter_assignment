import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class FilePickerField extends StatelessWidget {
  final String label;
  final String? fileName;
  final String? errorText;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  const FilePickerField({
    super.key,
    required this.label,
    this.fileName,
    this.errorText,
    required this.onPick,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = fileName != null && fileName!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: errorText != null
                    ? Colors.red
                    : hasFile
                    ? Colors.green
                    : Colors.grey.shade300,
                width: errorText != null ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(10),
              color: hasFile
                  ? Colors.green.shade50
                  : Colors.grey.shade50,
            ),
            child: Row(
              children: [
                Icon(
                  hasFile ? Icons.insert_drive_file : Icons.upload_file,
                  color: hasFile ? Colors.green : Colors.grey,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hasFile ? fileName! : 'Tap to upload PDF or Image',
                    style: TextStyle(
                      fontSize: 14,
                      color: hasFile
                          ? Colors.green.shade700
                          : Colors.grey.shade600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasFile && onClear != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                    onPressed: onClear,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                else
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Colors.grey.shade400,
                  ),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  /// Open file picker — returns (path, fileName) or null
  static Future<({String path, String name})?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.single.path != null) {
      return (
      path: result.files.single.path!,
      name: result.files.single.name,
      );
    }
    return null;
  }
}