/// Reusable field validators — pass directly to [AppTextField.validator].
abstract class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$');
    if (!re.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? required(String label) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return '$label is required';
      return null;
    };
  }

  static String? minLength(int min) {
    return (String? value) {
      if (value == null || value.length < min) {
        return 'Minimum $min characters required';
      }
      return null;
    };
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final re = RegExp(r'^\+?[0-9]{7,15}$');
    if (!re.hasMatch(value.trim())) return 'Enter a valid phone number';
    return null;
  }
}
