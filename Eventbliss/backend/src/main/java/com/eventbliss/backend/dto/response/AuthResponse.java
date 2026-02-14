package com.eventbliss.backend.dto.response;

import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class AuthResponse {

    private String token;
    private String username;
    private String fullName; // ADDED
    private String email;    // ADDED
    private String role;
    private String message;
}