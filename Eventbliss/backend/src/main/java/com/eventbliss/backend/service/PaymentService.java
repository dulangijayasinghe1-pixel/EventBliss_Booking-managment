package com.eventbliss.backend.service;

import com.eventbliss.backend.dto.response.PaymentHistoryResponse;
import com.eventbliss.backend.entity.*;
import com.eventbliss.backend.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class PaymentService {

    private final PaymentRepository paymentRepository;
    private final BookingRepository bookingRepository;
    private final UserRepository userRepository;
    private final EventRepository eventRepository;
    private final EmailService emailService;

    // 🔹 Confirm payment manually
    @Transactional
    public void confirmPayment(Long bookingId) {

        Booking booking = bookingRepository.findById(bookingId)
                .orElseThrow(() -> new RuntimeException("Booking not found"));

        if ("CONFIRMED".equals(booking.getStatus())) return;

        Event event = booking.getEvent();

        if (event.getAvailableTickets() < booking.getTicketCount()) {
            throw new RuntimeException("Not enough tickets available");
        }

        booking.setStatus("CONFIRMED");
        bookingRepository.save(booking);

        event.setAvailableTickets(
                event.getAvailableTickets() - booking.getTicketCount()
        );
        eventRepository.save(event);

        Payment payment = Payment.builder()
                .user(booking.getUser())
                .booking(booking)
                .amount(booking.getTotalPrice())
                .currency("LKR")
                .status("SUCCESS")
                .paymentMethod("MANUAL")
                .paymentDate(LocalDateTime.now())
                .build();

        paymentRepository.save(payment);

        sendInvoiceEmail(booking, payment);
    }

    // 🔹 Send ticket invoice email
    private void sendInvoiceEmail(Booking booking, Payment payment) {

        User user = booking.getUser();
        Event event = booking.getEvent();

        String subject = "🎟 Ticket Invoice - " + event.getTitle();

        String body = String.format(
                "Hello %s,\n\n" +
                "Your booking has been successfully confirmed.\n\n" +
                "Event Name   : %s\n" +
                "Event Date   : %s\n" +
                "Ticket Price: %.2f LKR\n" +
                "Tickets     : %d\n" +
                "---------------------------\n" +
                "Total Paid  : %.2f LKR\n\n" +
                "Booking ID  : #%d\n" +
                "Payment     : SUCCESS\n\n" +
                "Thank you for choosing EventBliss!",
                user.getFullName(),
                event.getTitle(),
                event.getEventDate(),
                event.getPrice(),
                booking.getTicketCount(),
                payment.getAmount(),
                booking.getId()
        );

        emailService.sendEmail(user.getEmail(), subject, body);
    }

    // 🔹 Payment history for logged-in user
    public List<PaymentHistoryResponse> getPaymentHistory(String username) {

        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return paymentRepository.findByUser(user)
                .stream()
                .map(payment -> PaymentHistoryResponse.builder()
                        .paymentId(payment.getId())
                        .bookingId(payment.getBooking().getId())
                        .eventName(payment.getBooking().getEvent().getTitle())
                        .eventImage(payment.getBooking().getEvent().getImageUrl())
                        .ticketCount(payment.getBooking().getTicketCount())
                        .totalAmount(payment.getAmount())
                        .paymentStatus(payment.getStatus())
                        .paymentDate(payment.getPaymentDate())
                        .build()
                )
                .toList();
    }
}
