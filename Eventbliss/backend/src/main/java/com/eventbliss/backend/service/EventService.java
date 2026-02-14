package com.eventbliss.backend.service;

import com.eventbliss.backend.dto.response.EventResponse;
import com.eventbliss.backend.entity.Event;
import com.eventbliss.backend.entity.User;
import com.eventbliss.backend.repository.EventRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class EventService {

    private final EventRepository eventRepository;
    private static final String UPLOAD_DIR = "uploads/events/";

    // ------------------------------------------------------------------
    // READ METHODS
    // ------------------------------------------------------------------

    @Transactional(readOnly = true)
    public List<EventResponse> getAllEvents(User user) {
        return eventRepository.findAll()
                .stream()
                .map(event -> mapToResponse(event, user))
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<EventResponse> searchEvents(String query, User user) {
        return eventRepository.findByTitleContainingIgnoreCase(query)
                .stream()
                .map(event -> mapToResponse(event, user))
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<EventResponse> getUpcomingEvents(User user) {
        return eventRepository.findUpcomingEvents()
                .stream()
                .map(event -> mapToResponse(event, user))
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public EventResponse getEventById(Long id, User user) {
        Event event = eventRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Event not found"));
        return mapToResponse(event, user);
    }

    // ------------------------------------------------------------------
    // WRITE METHODS
    // ------------------------------------------------------------------

    @Transactional
    public EventResponse createEvent(Event event, MultipartFile image) throws IOException {
        if (image != null && !image.isEmpty()) {
            event.setImageUrl(saveImage(image));
        }
        return mapToResponse(eventRepository.save(event), null);
    }

    @Transactional
    public EventResponse updateEvent(Long id, Event updated, MultipartFile image) throws IOException {
        Event event = eventRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Event not found"));

        event.setTitle(updated.getTitle());
        event.setDescription(updated.getDescription());
        event.setLocation(updated.getLocation());
        event.setPrice(updated.getPrice());
        event.setAvailableTickets(updated.getAvailableTickets());
        event.setEventDate(updated.getEventDate());

        if (image != null && !image.isEmpty()) {
            event.setImageUrl(saveImage(image));
        }

        return mapToResponse(eventRepository.save(event), null);
    }

    @Transactional
    public void deleteEvent(Long id) {
        eventRepository.deleteById(id);
    }

    // ------------------------------------------------------------------
    // FAVORITE TOGGLE
    // ------------------------------------------------------------------

    @Transactional
    public void toggleFavorite(User user, Long eventId) {
        Event event = eventRepository.findById(eventId)
                .orElseThrow(() -> new RuntimeException("Event not found"));

        boolean alreadyFavorited = event.getFavoritedBy().stream()
                .anyMatch(u -> u.getId().equals(user.getId()));

        if (alreadyFavorited) {
            event.getFavoritedBy().removeIf(u -> u.getId().equals(user.getId()));
        } else {
            event.getFavoritedBy().add(user);
        }

        eventRepository.save(event);
    }

    // ------------------------------------------------------------------
    // HELPER METHODS
    // ------------------------------------------------------------------

    private String saveImage(MultipartFile file) throws IOException {
        Path uploadPath = Paths.get(UPLOAD_DIR);
        if (!Files.exists(uploadPath)) {
            Files.createDirectories(uploadPath);
        }
        String fileName = UUID.randomUUID() + "_" + file.getOriginalFilename();
        Path filePath = uploadPath.resolve(fileName);
        Files.copy(file.getInputStream(), filePath);
        return "/uploads/events/" + fileName;
    }

    private EventResponse mapToResponse(Event event, User user) {
        boolean isFavorite = false;

        if (user != null) {
            // DB-level favorite check to persist after logout/login
            isFavorite = eventRepository.isFavoritedByUser(event.getId(), user.getId());
        }

        return EventResponse.builder()
                .id(event.getId())
                .title(event.getTitle())
                .description(event.getDescription())
                .location(event.getLocation())
                .price(event.getPrice())
                .imageUrl(event.getImageUrl())
                .availableTickets(event.getAvailableTickets())
                .eventDate(event.getEventDate())
                .favoriteCount(event.getFavoritedBy() != null ? event.getFavoritedBy().size() : 0)
                .isFavorited(isFavorite)
                .build();
    }
}
