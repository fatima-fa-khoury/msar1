import 'package:flutter_test/flutter_test.dart';
import 'package:msar1/core/theme/department_head_theme.dart';

void main() {
  test('Brand theme uses the supplied Arabic font and primary color', () {
    final theme = DepartmentHeadTheme.light;
    expect(theme.textTheme.bodyMedium?.fontFamily, 'NotoSansArabic');
    expect(theme.colorScheme.primary, DepartmentHeadColors.forest);
  });
}
