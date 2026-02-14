package com.eventbliss.backend.service;

import com.eventbliss.backend.config.JwtService;
import com.eventbliss.backend.dto.request.*;
import com.eventbliss.backend.dto.response.AuthResponse;
import com.eventbliss.backend.entity.*;
import com.eventbliss.backend.exception.*;
import com.eventbliss.backend.repository.OtpRepository;
import com.eventbliss.backend.repository.UserRepository;
import com.eventbliss.backend.util.AppConstants;
import com.eventbliss.backend.util.EmailValidator;
import com.eventbliss.backend.util.OtpGenerator;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Collections;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final OtpRepository otpRepository;
    private final EmailService emailService;
    private final JwtService jwtService;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;

    public String register(RegisterRequest request) {
        if (userRepository.findByUsername(request.getUsername()).isPresent()) {
            throw new BadRequestException("Username already exists");
        }
        if (userRepository.findByEmail(request.getEmail()).isPresent()) {
            throw new BadRequestException("Email already exists");
        }

        Role role;
        if (request.getEmail().startsWith("eventbliss") && request.getEmail().endsWith("@gmail.com")) {
            role = Role.ADMIN;
        } else {
            role = Role.CLIENT;
        }

        if (role == Role.ADMIN && !EmailValidator.isValidAdminEmail(request.getEmail())) {
            throw new BadRequestException("Admin email must be like eventbliss<name>@gmail.com");
        }
        if (role == Role.CLIENT && !EmailValidator.isValidClientEmail(request.getEmail())) {
            throw new BadRequestException("Client email is invalid");
        }

        String encodedPassword = passwordEncoder.encode(request.getPassword());

        User user = User.builder()
                .fullName(request.getFullName())
                .username(request.getUsername())
                .email(request.getEmail())
                .password(encodedPassword)
                .role(role)
                .clientType(role == Role.CLIENT ? ClientType.REGULAR : null)
                .enabled(false)
                .build();

        userRepository.save(user);

        String otp = OtpGenerator.generateOtp();
        OtpRecord otpRecord = OtpRecord.builder()
                .email(user.getEmail())
                .otp(otp)
                .expiryTime(LocalDateTime.now().plusMinutes(AppConstants.OTP_EXPIRATION_MINUTES))
                .build();
        otpRepository.save(otpRecord);

        emailService.sendOtpEmail(user.getEmail(), otp);
        return "Registered successfully! OTP sent to email for verification.";
    }

    public String verifyOtp(VerifyOtpRequest request) {
        OtpRecord otpRecord = otpRepository.findByEmailAndOtp(request.getEmail(), request.getOtp())
                .orElseThrow(() -> new InvalidOtpException("Invalid OTP"));

        if (otpRecord.getExpiryTime().isBefore(LocalDateTime.now())) {
            throw new InvalidOtpException("OTP has expired");
        }

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        user.setEnabled(true);
        userRepository.save(user);
        otpRepository.delete(otpRecord);

        return "Email verified successfully!";
    }

    public AuthResponse login(LoginRequest request) {
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            request.getUsername(),
                            request.getPassword()
                    )
            );
        } catch (Exception e) {
            throw new BadRequestException("Invalid username or password");
        }

        User user = userRepository.findByUsername(request.getUsername())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        if (!user.isEnabled()) {
            throw new BadRequestException("Email not verified");
        }

        String token = jwtService.generateToken(
                new org.springframework.security.core.userdetails.User(
                        user.getUsername(),
                        user.getPassword(),
                        Collections.singletonList(
                                new org.springframework.security.core.authority.SimpleGrantedAuthority("ROLE_" + user.getRole().name())
                        )
                )
        );

        // FIXED: Now returning fullName and email to Flutter
        return AuthResponse.builder()
                .token(token)
                .username(user.getUsername())
                .fullName(user.getFullName()) // FIXED
                .email(user.getEmail())       // FIXED
                .role(user.getRole().name())
                .message("Login successful")
                .build();
    }

    public String forgotPassword(ForgotPasswordRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        String otp = OtpGenerator.generateOtp();
        OtpRecord otpRecord = OtpRecord.builder()
                .email(user.getEmail())
                .otp(otp)
                .expiryTime(LocalDateTime.now().plusMinutes(AppConstants.OTP_EXPIRATION_MINUTES))
                .build();
        otpRepository.save(otpRecord);

        emailService.sendOtpEmail(user.getEmail(), otp);
        return "OTP sent to email for password reset";
    }

    public String resetPassword(ResetPasswordRequest request) {
        OtpRecord otpRecord = otpRepository.findByEmailAndOtp(request.getEmail(), request.getOtp())
                .orElseThrow(() -> new InvalidOtpException("Invalid OTP"));

        if (otpRecord.getExpiryTime().isBefore(LocalDateTime.now())) {
            throw new InvalidOtpException("OTP has expired");
        }

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
        otpRepository.delete(otpRecord);

        return "Password reset successfully!";
    }

    public void logout(String token) {
        // Implementation for token blacklisting can go here
    }

    public String changePassword(ChangePasswordRequest request) {
        User user = userRepository.findByUsername(request.getUsername())
                .orElseThrow(() -> new RuntimeException("User not found"));

        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPassword())) {
            throw new BadRequestException("Current password is incorrect");
        }

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        return "Password changed successfully!";
    }
}