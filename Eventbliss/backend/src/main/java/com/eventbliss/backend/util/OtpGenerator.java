package com.eventbliss.backend.util;

import java.security.SecureRandom;

public class OtpGenerator {

    private static final SecureRandom random = new SecureRandom();

    // Generate numeric OTP of configured length
    public static String generateOtp() {
        int length = AppConstants.OTP_LENGTH;
        int otp = random.nextInt((int) Math.pow(10, length));
        return String.format("%0" + length + "d", otp);
    }
}
