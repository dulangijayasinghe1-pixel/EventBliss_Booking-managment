package com.eventbliss.backend.repository;

import com.eventbliss.backend.entity.Payment;
import com.eventbliss.backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
    List<Payment> findByUser(User user);
}
