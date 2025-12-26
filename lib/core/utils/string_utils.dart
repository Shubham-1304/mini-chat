extension StringUtils on String {
  String get initials {
    return split(' ').map((word) => word[0]).join('');
  }
}