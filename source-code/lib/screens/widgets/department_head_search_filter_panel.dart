import '../../core/theme/geometric_background.dart';
import 'package:flutter/material.dart';

import '../../core/theme/department_head_theme.dart';

Future<T?> showDepartmentHeadFilterPanel<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool compact = false,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: compact ? 'إغلاق البحث' : 'إغلاق لوحة البحث والتصفية',
    barrierColor: const Color(0x55002623),
    transitionDuration: const Duration(milliseconds: 280),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return child;
    },
    pageBuilder: (context, animation, secondaryAnimation) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 640;
          final slideFrom = isMobile
              ? const Offset(0, 1)
              : const Offset(-1.1, 0);
          final position = animation.drive(
            Tween<Offset>(
              begin: slideFrom,
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeInOutCubic)),
          );

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SafeArea(
              minimum: isMobile
                  ? const EdgeInsets.only(top: 16)
                  : const EdgeInsets.all(20),
              child: Align(
                alignment: isMobile
                    ? Alignment.bottomCenter
                    : Alignment.topLeft,
                child: SlideTransition(
                  position: position,
                  child: SizedBox(
                    width: isMobile ? double.infinity : (compact ? 400 : 420),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Material(
                        color: DepartmentHeadColors.canvas,
                        elevation: 12,
                        borderRadius: isMobile
                            ? const BorderRadius.vertical(
                                top: Radius.circular(20),
                              )
                            : BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: GeometricBackground(
                          child: Builder(builder: builder),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class DepartmentHeadSearchFilterPanel extends StatelessWidget {
  const DepartmentHeadSearchFilterPanel({
    super.key,
    required this.fields,
    required this.onReset,
    required this.onApply,
    this.compact = false,
    this.errorMessage,
  });

  final Widget fields;
  final VoidCallback onReset;
  final VoidCallback onApply;
  final bool compact;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: DepartmentHeadColors.wheatPale,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  compact ? Icons.search : Icons.tune,
                  color: DepartmentHeadColors.forestDeep,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  compact ? 'البحث في المعاملات' : 'بحث وتصفية',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'إغلاق',
                icon: const Icon(Icons.close),
                onPressed: () {
                  if (ModalRoute.of(context)?.isCurrent == true) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Flexible(
          fit: FlexFit.loose,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: fields,
          ),
        ),
        if (!compact) const Divider(height: 1),
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(16, 0, 16, 16)
              : const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReset,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    shape: buttonShape,
                  ),
                  child: const Text('إعادة تعيين', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: onApply,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    shape: buttonShape,
                  ),
                  child: Text(
                    compact ? 'بحث' : 'تطبيق',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
