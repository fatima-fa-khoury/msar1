import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';

/// Shared RTL list footer. Page numbers are navigation controls, not queue ranks.
class DepartmentHeadPagination extends StatelessWidget {
  const DepartmentHeadPagination({
    super.key,
    required this.page,
    required this.lastPage,
    required this.busy,
    required this.onPage,
    this.total,
    this.pageSize = 25,
    this.itemCount,
    this.itemLabel = 'معاملة',
  });

  final int page, lastPage;
  final bool busy;
  final ValueChanged<int> onPage;
  final int? total, itemCount;
  final int pageSize;
  final String itemLabel;

  static const _numberStyle = TextStyle(
    fontFamily: 'NotoSansArabic',
    fontSize: 14,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  List<int?> _pages(int current, int last, int slots) {
    if (last <= slots) return [for (var i = 1; i <= last; i++) i];
    if (slots == 1) return [current];
    if (slots == 3) {
      final start = (current - 1).clamp(1, last - 2);
      return [start, start + 1, start + 2];
    }
    if (slots == 5) {
      if (current <= 3) return [1, 2, 3, null, last];
      if (current >= last - 2) return [1, null, last - 2, last - 1, last];
      return [1, null, current, null, last];
    }
    if (current <= 4) return [1, 2, 3, 4, 5, null, last];
    if (current >= last - 3) {
      return [1, null, last - 4, last - 3, last - 2, last - 1, last];
    }
    return [1, null, current - 1, current, current + 1, null, last];
  }

  ButtonStyle _style({bool selected = false}) => OutlinedButton.styleFrom(
    minimumSize: const Size(44, 44),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    foregroundColor: selected ? Colors.white : DepartmentHeadColors.forestDeep,
    backgroundColor: selected ? DepartmentHeadColors.forestDeep : Colors.white,
    disabledForegroundColor: selected
        ? Colors.white
        : DepartmentHeadColors.forestDeep.withValues(alpha: 0.35),
    disabledBackgroundColor: selected
        ? DepartmentHeadColors.forestDeep
        : DepartmentHeadColors.canvas,
    side: BorderSide(
      color: selected
          ? DepartmentHeadColors.forestDeep
          : DepartmentHeadColors.border,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    textStyle: _numberStyle.copyWith(fontSize: 13),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );

  Widget _step({
    required bool previous,
    required int current,
    required int last,
    required bool compact,
  }) {
    final label = previous ? 'السابق' : 'التالي';
    final tooltip = previous ? 'الصفحة السابقة' : 'الصفحة التالية';
    final enabled = !busy && (previous ? current > 1 : current < last);
    final VoidCallback? callback = enabled
        ? () => onPage(current + (previous ? -1 : 1))
        : null;
    final icon = Icon(
      previous ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
      size: 20,
      textDirection: TextDirection.ltr,
    );
    return Tooltip(
      message: tooltip,
      child: compact
          ? SizedBox(
              width: 44,
              height: 44,
              child: OutlinedButton(
                style: _style().copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                onPressed: callback,
                child: Semantics(
                  label: tooltip,
                  child: ExcludeSemantics(child: icon),
                ),
              ),
            )
          : OutlinedButton(
              style: _style(),
              onPressed: callback,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (previous) ...[icon, const SizedBox(width: 6)],
                  Text(label),
                  if (!previous) ...[const SizedBox(width: 6), icon],
                ],
              ),
            ),
    );
  }

  Widget _number(int value, int current) {
    final selected = value == current;
    return Semantics(
      selected: selected,
      label: selected ? 'الصفحة $value، الحالية' : 'الانتقال إلى الصفحة $value',
      child: SizedBox(
        width: 44,
        height: 44,
        child: OutlinedButton(
          key: ValueKey('pagination-page-$value'),
          style: _style(
            selected: selected,
          ).copyWith(padding: const WidgetStatePropertyAll(EdgeInsets.zero)),
          onPressed: busy || selected ? null : () => onPage(value),
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$value', style: _numberStyle, maxLines: 1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(int current, int last) {
    final count = total;
    final size = pageSize < 1 ? 25 : pageSize;
    final start = (current - 1) * size + 1;
    final visible = itemCount ?? size;
    final end = count == null
        ? 0
        : (start + visible - 1).clamp(0, count < 0 ? 0 : count);
    final range = count != null && count > 0 && visible > 0 && start <= end
        ? 'عرض $start إلى $end • '
        : '';
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count == null
                ? 'الصفحة $current من $last'
                : 'الإجمالي: $count $itemLabel',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: DepartmentHeadColors.forestDeep,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          if (count != null || busy) ...[
            const SizedBox(height: 4),
            Text(
              busy ? 'جارٍ تحديث القائمة…' : '$rangeالصفحة $current من $last',
              style: const TextStyle(
                fontSize: 12,
                color: DepartmentHeadColors.muted,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final last = lastPage < 1 ? 1 : lastPage;
        final current = page.clamp(1, last);
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
        final compact = constraints.maxWidth < 850 || largeText;
        final slots = compact
            ? (constraints.maxWidth < 320 || largeText ? 1 : 3)
            : (constraints.maxWidth >= 1000 ? 7 : 5);
        final controls = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _step(
              previous: true,
              current: current,
              last: last,
              compact: compact,
            ),
            const SizedBox(width: 8),
            for (final (index, value) in _pages(
              current,
              last,
              slots,
            ).indexed) ...[
              if (index > 0) const SizedBox(width: 6),
              if (value == null)
                const SizedBox(
                  width: 22,
                  child: ExcludeSemantics(
                    child: Text(
                      '…',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: DepartmentHeadColors.forestSoft),
                    ),
                  ),
                )
              else
                _number(value, current),
            ],
            const SizedBox(width: 8),
            _step(
              previous: false,
              current: current,
              last: last,
              compact: compact,
            ),
          ],
        );
        return Container(
          padding: EdgeInsets.all(compact ? 12 : 16),
          decoration: BoxDecoration(
            color: DepartmentHeadColors.canvas,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: DepartmentHeadColors.border),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _summary(current, last),
                    const SizedBox(height: 14),
                    Center(child: controls),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _summary(current, last)),
                    const SizedBox(width: 24),
                    controls,
                  ],
                ),
        );
      },
    ),
  );
}
