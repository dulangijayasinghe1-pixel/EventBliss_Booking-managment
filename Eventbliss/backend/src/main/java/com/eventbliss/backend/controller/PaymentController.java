package com.eventbliss.backend.controller;

import com.eventbliss.backend.service.PaymentService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

   @PostMapping("/confirm/{bookingId}")
public ResponseEntity<?> confirmPayment(
        @PathVariable Long bookingId,
        Authentication authentication
) {
    if (authentication == null) {
        return ResponseEntity.status(401).body("Unauthorized");
    }

    paymentService.confirmPayment(bookingId);
    return ResponseEntity.ok("Payment confirmed");
}

    @GetMapping("/history")
    public ResponseEntity<?> paymentHistory(Authentication authentication) {
        return ResponseEntity.ok(
                paymentService.getPaymentHistory(authentication.getName())
        );
    }
}
