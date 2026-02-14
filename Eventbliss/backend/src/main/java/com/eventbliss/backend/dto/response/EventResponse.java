package com.eventbliss.backend.dto.response;

import lombok.*;
import java.time.LocalDateTime;
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class EventResponse {
    private Long id;
    private String title;
    private String description;
    private String location;
    private LocalDateTime eventDate;
    private double price;
    private int availableTickets;
    private String imageUrl;
    private int favoriteCount;   
    private boolean isFavorited; // Matches the service logic response
}