/// Pure form validators, returning an error message or null when valid.
class Validators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? val) =>
      _email.hasMatch(val?.trim() ?? '') ? null : "Please enter a valid email";

  static String? password(String? val) => (val == null || val.length < 6)
      ? "Password must be at least 6 characters"
      : null;

  static String? name(String? val) =>
      (val == null || val.trim().isEmpty) ? "Name cannot be empty" : null;

  static String? groupName(String? val) {
    final v = val?.trim() ?? '';
    if (v.isEmpty) return "Group name cannot be empty";
    if (v.length > 40) return "Group name must be 40 characters or fewer";
    return null;
  }
}
