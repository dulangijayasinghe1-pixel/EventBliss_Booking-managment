package com.eventbliss.backend.controller;

import com.eventbliss.backend.dto.response.EventResponse;
import com.eventbliss.backend.entity.Event;
import com.eventbliss.backend.entity.Role;
import com.eventbliss.backend.entity.User;
import com.eventbliss.backend.service.EventService;
import com.eventbliss.backend.service.UserService;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/events")
@RequiredArgsConstructor
public class EventController {

    private final EventService eventService;
    private final UserService userService;
    private final ObjectMapper objectMapper;

    // Get authenticated user (null if guest)
    private User getAuthenticatedUser(Authentication auth) {
        if (auth == null || !auth.isAuthenticated()) return null;
        return userService.getByUsername(auth.getName());
    }

    // -------------------- PUBLIC ENDPOINTS --------------------

    @GetMapping("/all")
    public ResponseEntity<List<EventResponse>> getAll(Authentication auth) {
        return ResponseEntity.ok(eventService.getAllEvents(getAuthenticatedUser(auth)));
    }

    @GetMapping("/search")
    public ResponseEntity<List<EventResponse>> search(
            @RequestParam(value = "query", defaultValue = "") String query,
            Authentication auth) {
        return ResponseEntity.ok(eventService.searchEvents(query, getAuthenticatedUser(auth)));
    }

    @GetMapping("/upcoming")
    public ResponseEntity<List<EventResponse>> upcoming(Authentication auth) {
        return ResponseEntity.ok(eventService.getUpcomingEvents(getAuthenticatedUser(auth)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<EventResponse> getById(@PathVariable Long id, Authentication auth) {
        return ResponseEntity.ok(eventService.getEventById(id, getAuthenticatedUser(auth)));
    }

    // -------------------- FAVORITES --------------------

    @PostMapping("/{id}/favorite")
    public ResponseEntity<?> toggleFavorite(Authentication auth, @PathVariable Long id) {
        User user = getAuthenticatedUser(auth);

        if (user == null)
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("User must be logged in");

        if (user.getRole() != Role.CLIENT)
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body("Only clients can favorite events");

        eventService.toggleFavorite(user, id);
        return ResponseEntity.ok().build();
    }

    // -------------------- ADMIN ENDPOINTS --------------------

    @PreAuthorize("hasRole('ADMIN')")
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<EventResponse> create(
            @RequestPart("event") String json,
            @RequestPart(value = "image", required = false) MultipartFile image) throws Exception {
        Event event = objectMapper.readValue(json, Event.class);
        return ResponseEntity.status(HttpStatus.CREATED).body(eventService.createEvent(event, image));
    }

    @PreAuthorize("hasRole('ADMIN')")
    @PutMapping(value = "/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<EventResponse> update(
            @PathVariable Long id,
            @RequestPart("event") String json,
            @RequestPart(value = "image", required = false) MultipartFile image) throws Exception {
        Event event = objectMapper.readValue(json, Event.class);
        return ResponseEntity.ok(eventService.updateEvent(id, event, image));
    }

    @PreAuthorize("hasRole('ADMIN')")
    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(@PathVariable Long id) {
        eventService.deleteEvent(id);
        return ResponseEntity.noContent().build();
    }
}
