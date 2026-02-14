package com.eventbliss.backend.repository;

import com.eventbliss.backend.entity.OtpRecord;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface OtpRepository extends JpaRepository<OtpRecord, Long> {
    Optional<OtpRecord> findByEmailAndOtp(String email, String otp);
}
