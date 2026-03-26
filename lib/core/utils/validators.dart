class Validators {
  // ── Exercise 1 ──────────────────────────────────────────

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 4) return 'Password must be at least 4 characters';
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  // ── Exercise 2 ──────────────────────────────────────────

  /// Max 50 chars, required
  static String? validateStudentName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Student name is required';
    if (value.trim().length > 50) return 'Name cannot exceed 50 characters';
    return null;
  }

  /// Only digits, exactly 10
  static String? validateMobile(String? value) {
    if (value == null || value.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^\d+$').hasMatch(value)) return 'Only numbers allowed';
    if (value.length != 10) return 'Mobile number must be exactly 10 digits';
    return null;
  }

  /// DOB must be before admission date
  static String? validateDob(DateTime? dob, DateTime? admissionDate) {
    if (dob == null) return 'Date of birth is required';
    if (admissionDate != null && dob.isAfter(admissionDate)) {
      return 'Date of birth cannot be after admission date';
    }
    return null;
  }

  static String? validateAdmissionDate(DateTime? admissionDate) {
    if (admissionDate == null) return 'Admission date & time is required';
    return null;
  }

  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) return 'Address is required';
    return null;
  }

  static String? validateBirthCertificate(String? base64Value) {
    if (base64Value == null || base64Value.isEmpty) {
      return 'Birth certificate is required';
    }
    return null;
  }

  static String? validateSubjects(List<dynamic> selected) {
    if (selected.length < 4) return 'Please select at least 4 subjects';
    return null;
  }
}