class Validators {
  // ── Email ──────────────────────────────────────────────────────────────────
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required.';
    }
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  // ── Password ───────────────────────────────────────────────────────────────
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    return null;
  }

  // ── Username ───────────────────────────────────────────────────────────────
  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required.';
    }
    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters long.';
    }
    return null;
  }

  // ── Required field ─────────────────────────────────────────────────────────
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  // ── Price ──────────────────────────────────────────────────────────────────
  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required.';
    }
    final price = double.tryParse(value.trim());
    if (price == null) {
      return 'Please enter a valid number.';
    }
    if (price <= 0) {
      return 'Price must be greater than zero.';
    }
    return null;
  }

  // ── Stock ──────────────────────────────────────────────────────────────────
  static String? validateStock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stock quantity is required.';
    }
    final stock = int.tryParse(value.trim());
    if (stock == null) {
      return 'Stock must be a whole number.';
    }
    if (stock < 1) {
      return 'Stock must be at least 1.';
    }
    return null;
  }

  // ── Light cone name ────────────────────────────────────────────────────────
  static String? validateLightConeName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Light cone name is required.';
    }
    if (value.trim().length < 2) {
      return 'Light cone name must be at least 2 characters.';
    }
    return null;
  }

  // ── Description ────────────────────────────────────────────────────────────
  static String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Description is required.';
    }
    if (value.trim().length < 10) {
      return 'Description must be at least 10 characters.';
    }
    return null;
  }

  // ── Star rating ────────────────────────────────────────────────────────────
  static String? validateStarRating(int? value) {
    if (value == null) {
      return 'Please select a star rating.';
    }
    if (![3, 4, 5].contains(value)) {
      return 'Star rating must be 3, 4, or 5.';
    }
    return null;
  }

  // ── Image ──────────────────────────────────────────────────────────────────
  static String? validateImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return 'Please select an image for the light cone.';
    }
    return null;
  }
}