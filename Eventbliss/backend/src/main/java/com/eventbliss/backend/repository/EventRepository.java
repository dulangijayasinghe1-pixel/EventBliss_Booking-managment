package com.eventbliss.backend.repository;

import com.eventbliss.backend.entity.Event;
import com.eventbliss.backend.entity.User;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface EventRepository extends JpaRepository<Event, Long> {

    List<Event> findByTitleContainingIgnoreCase(String query);

    @Query("SELECT e FROM Event e WHERE e.eventDate > CURRENT_TIMESTAMP ORDER BY e.eventDate ASC")
    List<Event> findUpcomingEvents();

    // Check if a specific user has favorited a specific event
    @Query("SELECT CASE WHEN COUNT(u) > 0 THEN true ELSE false END " +
           "FROM Event e JOIN e.favoritedBy u " +
           "WHERE e.id = :eventId AND u.id = :userId")
    boolean isFavoritedByUser(@Param("eventId") Long eventId, @Param("userId") Long userId);

}

