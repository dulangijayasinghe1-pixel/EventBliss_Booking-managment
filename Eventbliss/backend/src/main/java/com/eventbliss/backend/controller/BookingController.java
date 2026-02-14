package com.eventbliss.backend.controller;

import com.eventbliss.backend.dto.request.BookingRequest;
import com.eventbliss.backend.dto.response.BookingResponse;
import com.eventbliss.backend.entity.Role;
import com.eventbliss.backend.entity.User;
import com.eventbliss.backend.service.BookingService;
import com.eventbliss.backend.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/bookings")
@RequiredArgsConstructor
public class BookingController {

    private final BookingService bookingService;
    private final UserService userService;

    // CLIENT: Book an event
    @PostMapping
    public ResponseEntity<BookingResponse> bookEvent(Authentication authentication,
                                                     @RequestBody BookingRequest request) {
        if (authentication == null) return ResponseEntity.status(401).build();

        User user = userService.getByUsername(authentication.getName());
        if (user.getRole() != Role.CLIENT) return ResponseEntity.status(403).build();

        BookingResponse response = bookingService.bookEvent(user.getUsername(), request);
        return ResponseEntity.ok(response);
    }

    // CLIENT: View my bookings
    @GetMapping("/my")
    public ResponseEntity<List<BookingResponse>> getMyBookings(Authentication authentication) {
        if (authentication == null) return ResponseEntity.status(401).build();

        User user = userService.getByUsername(authentication.getName());
        if (user.getRole() != Role.CLIENT) return ResponseEntity.status(403).build();

        List<BookingResponse> bookings = bookingService.getBookingsByUser(user.getUsername());
        return ResponseEntity.ok(bookings);
    }

    // ADMIN: View all bookings
    @PreAuthorize("hasRole('ADMIN')")
    @GetMapping
    public ResponseEntity<List<BookingResponse>> getAllBookings() {
        return ResponseEntity.ok(bookingService.getAllBookings());
    }
}
