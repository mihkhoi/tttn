package smartfinance.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import smartfinance.entity.Role;
import smartfinance.entity.User;
import smartfinance.repository.UserRepository;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) {
        if (userRepository.findByEmail("admin@smartfinance.com").isEmpty()) {
            User admin = User.builder()
                    .fullName("System Admin")
                    .email("admin@smartfinance.com")
                    .password(passwordEncoder.encode("admin123"))
                    .role(Role.ADMIN)
                    .preferredCurrency("VND")
                    .build();

            userRepository.save(admin);
            log.info("Default admin created: admin@smartfinance.com / admin123");
        }
    }
}
