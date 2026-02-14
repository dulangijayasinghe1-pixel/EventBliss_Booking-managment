class Validators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return "Email is required";
    if (!value.contains("@")) return "Invalid email";
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return "Password is required";
    if (value.length < 6) return "Minimum 6 characters";
    return null;
  }

  static String? username(String? value) {
    if (value == null || value.isEmpty) return "Username required";
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.length != 6) return "Invalid OTP";
    return null;
  }
}
