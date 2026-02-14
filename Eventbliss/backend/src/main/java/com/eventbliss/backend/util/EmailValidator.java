package com.eventbliss.backend.util;

import java.util.regex.Pattern;

public class EmailValidator {

    private static final Pattern ADMIN_PATTERN = Pattern.compile(AppConstants.ADMIN_EMAIL_PATTERN);
    private static final Pattern CLIENT_PATTERN = Pattern.compile(AppConstants.CLIENT_EMAIL_PATTERN);

    // Validate admin email
    public static boolean isValidAdminEmail(String email) {
        return ADMIN_PATTERN.matcher(email).matches();
    }

    // Validate client email
    public static boolean isValidClientEmail(String email) {
        return CLIENT_PATTERN.matcher(email).matches();
    }

    // Validate any email
    public static boolean isValidEmail(String email) {
        return isValidAdminEmail(email) || isValidClientEmail(email);
    }
}
