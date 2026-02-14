package com.eventbliss.backend.dto.response;

import lombok.*;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PaymentHistoryResponse {

    private Long paymentId;
    private Long bookingId;

    private String eventName;
    private String eventImage;

    private int ticketCount;
    private double totalAmount;

    private String paymentStatus;
    private LocalDateTime paymentDate;
}
