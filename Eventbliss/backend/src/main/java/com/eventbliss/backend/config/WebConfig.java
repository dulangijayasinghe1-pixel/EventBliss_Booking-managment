package com.eventbliss.backend.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import java.io.File;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // Find the absolute root path of your project
        String rootPath = System.getProperty("user.dir");
        String uploadPath = rootPath + File.separator + "uploads" + File.separator;

        // Log this path in your console so you can check if your images are actually there
        System.out.println("DEBUG: Registering Resource Handler for: " + uploadPath);

        // Map the URL /uploads/ to the physical folder
        registry.addResourceHandler("/uploads/**")
                .addResourceLocations("file:" + uploadPath)
                .setCachePeriod(0); // Set to 0 to see changes immediately without browser cache issues
    }

    @Bean
    @Primary
    public ObjectMapper objectMapper() {
        // Crucial for parsing ISO 8601 'eventDate' strings from Flutter
        ObjectMapper mapper = new ObjectMapper();
        mapper.registerModule(new JavaTimeModule());
        return mapper;
    }
}