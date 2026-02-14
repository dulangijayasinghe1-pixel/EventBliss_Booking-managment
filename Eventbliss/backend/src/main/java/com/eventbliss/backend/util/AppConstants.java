package com.eventbliss.backend.util;

public class AppConstants {

    // -----------------------------
    // Email Patterns
    // -----------------------------
    // Admin emails: eventbliss<name>@gmail.com
    public static final String ADMIN_EMAIL_PATTERN = "^eventbliss[a-zA-Z0-9]+@gmail\\.com$";

    // Generic email pattern for clients/customers
    public static final String CLIENT_EMAIL_PATTERN =
            "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,6}$";

    // Password: minimum 8 characters, at least 1 letter and 1 number
    public static final String PASSWORD_PATTERN =
            "^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d]{8,}$";

    // -----------------------------
    // OTP Settings
    // -----------------------------
    public static final int OTP_LENGTH = 6;
    public static final int OTP_EXPIRATION_MINUTES = 10;

    // -----------------------------
    // User Roles
    // -----------------------------
    public static final String ROLE_ADMIN = "ADMIN";
    public static final String ROLE_CLIENT = "CLIENT";

    // -----------------------------
    // Client Types
    // -----------------------------
    public static final String CLIENT_VIP = "VIP";
    public static final String CLIENT_REGULAR = "REGULAR";
    public static final String CLIENT_GUEST = "GUEST";

    // -----------------------------
    // Status Codes
    // -----------------------------
    public static final String STATUS_SUCCESS = "SUCCESS";
    public static final String STATUS_FAILED = "FAILED";

    private AppConstants() {
        // Private constructor to prevent instantiation
    }
}
