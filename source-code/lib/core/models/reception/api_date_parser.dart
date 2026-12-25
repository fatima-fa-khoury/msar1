
DateTime? parseApiDate(dynamic value) {
  if (value == null) return null;

  if (value is! String) {
    throw FormatException('Invalid API date: $value');
  }

  final normalized = value.trim().replaceFirst(' ', 'T');

  final hasTimezone =
      RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(normalized);

  final date = DateTime.parse(
    hasTimezone ? normalized : '${normalized}Z',
  );

  return date.toUtc();
}

DateTime parseRequiredApiDate(dynamic value, String fieldName) {
  final date = parseApiDate(value);

  if (date == null) {
    throw FormatException('$fieldName is required');
  }

  return date;
}

//حتى نوحّد طريقة قراءة التواريخ بكل الموديلات، بدل ما نكرر نفس الكود بكل ملف.
/*التواريخ اللي عندنا مثل:

2026-11-10 08:00:00

ما فيها تحديد للمنطقة الزمنية. عقد المشروع بيطلب اعتبار أوقات SQL على أنها UTC، وبعدها عرضها بتوقيت دمشق. لذلك ما بدنا Dart يفسرها حسب توقيت الجهاز
  */