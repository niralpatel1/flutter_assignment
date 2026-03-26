import 'package:flutter/material.dart';
import '../../data/models/subject_model.dart';

class SubjectSelector extends StatelessWidget {
  final List<SubjectModel> subjects;
  final List<String> selectedIds;
  final void Function(String id) onToggle;
  final String? errorText;
  final bool isLoading;

  const SubjectSelector({
    super.key,
    required this.subjects,
    required this.selectedIds,
    required this.onToggle,
    this.errorText,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Select Subjects',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            Text(
              '(Min. 4 required) *',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: errorText != null
                    ? Colors.red
                    : Colors.grey.shade300,
              ),
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey.shade50,
            ),
            child: Column(
              children: List.generate(subjects.length, (index) {
                final subject = subjects[index];
                final isSelected = selectedIds.contains(subject.subjectId);
                final isLast = index == subjects.length - 1;

                return Column(
                  children: [
                    CheckboxListTile(
                      value: isSelected,
                      onChanged: (_) => onToggle(subject.subjectId),
                      title: Text(
                        subject.subjectName,
                        style: const TextStyle(fontSize: 14),
                      ),
                      secondary: Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.1)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey,
                          ),
                        ),
                      ),
                      controlAffinity: ListTileControlAffinity.trailing,
                      activeColor: Theme.of(context).colorScheme.primary,
                      contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12),
                      dense: true,
                    ),
                    if (!isLast)
                      Divider(
                        height: 1,
                        indent: 12,
                        endIndent: 12,
                        color: Colors.grey.shade200,
                      ),
                  ],
                );
              }),
            ),
          ),

        // Subject count badge
        if (selectedIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(
                  selectedIds.length >= 4
                      ? Icons.check_circle
                      : Icons.info_outline,
                  size: 14,
                  color: selectedIds.length >= 4
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  '${selectedIds.length} subject${selectedIds.length == 1 ? '' : 's'} selected',
                  style: TextStyle(
                    fontSize: 12,
                    color: selectedIds.length >= 4
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ],
            ),
          ),

        // Error text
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
}