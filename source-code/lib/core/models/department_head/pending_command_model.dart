class DepartmentHeadPendingCommand {
  const DepartmentHeadPendingCommand({
    required this.path,
    required this.body,
    required this.key,
    this.fileBytes,
    this.fileName,
  });
  final String path, key;
  final Map<String, dynamic> body;
  final List<int>? fileBytes;
  final String? fileName;
}
