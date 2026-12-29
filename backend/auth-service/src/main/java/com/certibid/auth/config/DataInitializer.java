package com.certibid.auth.config;

import com.certibid.auth.entity.User;
import com.certibid.auth.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    private static final String DEFAULT_PASSWORD = "password123";

    @Override
    public void run(String... args) {
        seedOrRepairUser("usr-admin-001", "admin@certibid.com", "System Administrator", "ADMIN",
                "Chief Technology Officer", "IT Operations", "CertiBid AI Gov", null, "SA");
        seedOrRepairUser("usr-officer-001", "officer@certibid.com", "Sarah Connor", "OFFICER",
                "Senior Procurement Officer", "Infrastructure & Public Works", "Department of Transportation", null, "SC");
        seedOrRepairUser("usr-vendor-001", "vendor@certibid.com", "Acme Construction Services", "BIDDER",
                "Managing Director", "Commercial Bidding", "Acme Infrastructure Inc.", "VND-10029", "AC");
    }

    private void seedOrRepairUser(String id, String email, String name, String role,
                                  String roleTitle, String department, String organization,
                                  String vendorId, String avatar) {
        userRepository.findByEmail(email).ifPresentOrElse(existing -> {
            String hash = existing.getPasswordHash();
            if (hash == null || hash.length() != 60 || !hash.startsWith("$2")) {
                existing.setPasswordHash(passwordEncoder.encode(DEFAULT_PASSWORD));
                userRepository.save(existing);
                log.info("Repaired password hash for seed user: {}", email);
            }
        }, () -> {
            User user = User.builder()
                    .id(id)
                    .email(email)
                    .passwordHash(passwordEncoder.encode(DEFAULT_PASSWORD))
                    .name(name)
                    .role(role)
                    .roleTitle(roleTitle)
                    .department(department)
                    .organization(organization)
                    .vendorId(vendorId)
                    .avatar(avatar)
                    .status("Active")
                    .createdAt(LocalDateTime.now())
                    .build();
            userRepository.save(user);
            log.info("Seeded default user: {} ({})", email, role);
        });
    }
}
