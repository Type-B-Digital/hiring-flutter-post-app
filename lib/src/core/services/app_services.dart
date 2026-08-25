class AppServices {
  AppServices._();

  static String getInitials(String fullName) {
    if (fullName.trim().isEmpty) return '?';

    List<String> nameParts = fullName.trim().split(' ');
    String initials = '';

    if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
      initials += nameParts[0][0];
    }

    if (nameParts.length > 1 && nameParts.last.isNotEmpty) {
      initials += nameParts.last[0];
    }

    return initials.toUpperCase();
  }
}
