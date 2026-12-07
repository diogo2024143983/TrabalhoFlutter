String _two(int n) => n.toString().padLeft(2, '0');

/// dd/MM/yyyy
String formatDate(DateTime? date) {
  if (date == null) return '';
  final d = date.toLocal();
  return '${_two(d.day)}/${_two(d.month)}/${d.year}';
}

/// dd/MM/yyyy HH:mm
String formatDateTime(DateTime? date) {
  if (date == null) return '';
  final d = date.toLocal();
  return '${formatDate(d)} ${_two(d.hour)}:${_two(d.minute)}';
}
