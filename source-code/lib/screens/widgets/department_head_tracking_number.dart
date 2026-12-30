import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DepartmentHeadTrackingNumber extends StatelessWidget {
  const DepartmentHeadTrackingNumber({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    if (number.trim().isEmpty) return const Text('—');

    return Row(
      children: [
        Expanded(
          child: Tooltip(
            message: number,
            child: Text(
              number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        IconButton(
          tooltip: 'نسخ رقم المعاملة',
          icon: const Icon(Icons.content_copy_outlined, size: 18),
          onPressed: () async {
            String message;

            try {
              await Clipboard.setData(ClipboardData(text: number));
              message = 'تم نسخ رقم المعاملة';
            } catch (_) {
              message = 'تعذّر نسخ رقم المعاملة';
            }

            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          },
        ),
      ],
    );
  }
}
