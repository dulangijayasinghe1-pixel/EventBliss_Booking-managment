package com.eventbliss.backend.dto.response;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class BookingResponse {
    private Long id;             // ✅ must match Flutter expectation
    private String eventTitle;
    private String eventImage;
    private int ticketCount;
    private double totalPrice;
    private String status;
    private LocalDateTime bookingDate;
}

