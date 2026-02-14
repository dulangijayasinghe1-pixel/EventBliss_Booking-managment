package com.eventbliss.backend.service;

import com.eventbliss.backend.dto.request.BookingRequest;
import com.eventbliss.backend.dto.response.BookingResponse;
import com.eventbliss.backend.entity.Booking;
import com.eventbliss.backend.entity.Event;
import com.eventbliss.backend.entity.Role;
import com.eventbliss.backend.entity.User;
import com.eventbliss.backend.repository.BookingRepository;
import com.eventbliss.backend.repository.EventRepository;
import com.eventbliss.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class BookingService {

    private final BookingRepository bookingRepository;
    private final EventRepository eventRepository;
    private final UserRepository userRepository;

    @Transactional
    public BookingResponse bookEvent(String username, BookingRequest request) {
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));

        if (user.getRole() != Role.CLIENT) {
            throw new RuntimeException("Only clients can book events");
        }

        Event event = eventRepository.findById(request.getEventId())
                .orElseThrow(() -> new RuntimeException("Event not found"));

        if (event.getAvailableTickets() < request.getTicketCount()) {
            throw new RuntimeException("Not enough tickets available");
        }

        double totalPrice = event.getPrice() * request.getTicketCount();

        Booking booking = Booking.builder()
                .user(user)
                .event(event)
                .ticketCount(request.getTicketCount())
                .totalPrice(totalPrice)
                .status("PENDING") // Start as PENDING
                .bookingDate(LocalDateTime.now())
                .build();

        Booking savedBooking = bookingRepository.save(booking);

        return mapToResponse(savedBooking);
    }

    public List<BookingResponse> getAllBookings() {
        return bookingRepository.findAll().stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    public List<BookingResponse> getBookingsByUser(String username) {
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return bookingRepository.findByUser(user).stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    private BookingResponse mapToResponse(Booking booking) {
        return BookingResponse.builder()
                .id(booking.getId())
                .eventTitle(booking.getEvent().getTitle())
                .eventImage(booking.getEvent().getImageUrl()) // <-- include image URL
                .ticketCount(booking.getTicketCount())
                .totalPrice(booking.getTotalPrice())
                .status(booking.getStatus())
                .bookingDate(booking.getBookingDate())
                .build();
    }
}
