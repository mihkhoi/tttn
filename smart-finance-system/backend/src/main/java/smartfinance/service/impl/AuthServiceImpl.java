package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import smartfinance.dto.request.ForgotPasswordRequest;
import smartfinance.dto.request.LoginRequest;
import smartfinance.dto.request.RegisterRequest;
import smartfinance.dto.request.ResetPasswordRequest;
import smartfinance.dto.request.VerifyOtpRequest;
import smartfinance.dto.response.AuthResponse;
import smartfinance.entity.PasswordResetToken;
import smartfinance.entity.User;
import smartfinance.repository.PasswordResetTokenRepository;
import smartfinance.repository.UserRepository;
import smartfinance.security.JwtService;
import smartfinance.service.AuthService;

import java.security.SecureRandom;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final PasswordResetTokenRepository passwordResetTokenRepository;
    private final JavaMailSender mailSender;

    @Value("${spring.mail.username}")
    private String fromEmail;

    private static final int OTP_EXPIRY_MINUTES = 5;

    @Override
    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("Email already exists");
        }

        User user = User.builder()
                .fullName(request.getFullName())
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .build();

        User savedUser = userRepository.save(user);
        String accessToken = jwtService.generateToken(savedUser);

        return AuthResponse.builder()
                .userId(savedUser.getId())
                .fullName(savedUser.getFullName())
                .email(savedUser.getEmail())
                .role(savedUser.getRole().name())
                .accessToken(accessToken)
                .tokenType("Bearer")
                .message("Register successfully")
                .build();
    }

    @Override
    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("Invalid email or password"));

        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new RuntimeException("Invalid email or password");
        }

        String accessToken = jwtService.generateToken(user);

        return AuthResponse.builder()
                .userId(user.getId())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .role(user.getRole().name())
                .accessToken(accessToken)
                .tokenType("Bearer")
                .message("Login successfully")
                .build();
    }

    @Override
    public String forgotPassword(ForgotPasswordRequest request) {
        if (!userRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("Email not found");
        }

        String otp = String.format("%06d", new SecureRandom().nextInt(999999));

        PasswordResetToken token = PasswordResetToken.builder()
                .email(request.getEmail())
                .otp(otp)
                .expiryDate(LocalDateTime.now().plusMinutes(OTP_EXPIRY_MINUTES))
                .build();

        passwordResetTokenRepository.save(token);

        try {
            sendOtpEmail(request.getEmail(), otp);
        } catch (Exception e) {
            throw new RuntimeException("Failed to send OTP email: " + e.getMessage());
        }

        return "OTP sent to email";
    }

    private void sendOtpEmail(String toEmail, String otp) {
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(fromEmail);
        message.setTo(toEmail);
        message.setSubject("Smart Finance - Password Reset OTP");
        message.setText("Your OTP to reset password is: " + otp + "\n\nThis code expires in 5 minutes.");
        mailSender.send(message);
    }

    @Override
    public String verifyOtp(VerifyOtpRequest request) {
        PasswordResetToken token = passwordResetTokenRepository
                .findByEmailAndOtpAndUsedFalseAndExpiryDateAfter(
                        request.getEmail(), request.getOtp(), LocalDateTime.now()
                )
                .orElseThrow(() -> new RuntimeException("Invalid or expired OTP"));

        token.setVerified(true);
        passwordResetTokenRepository.save(token);

        return "OTP verified successfully";
    }

    @Override
    public String resetPassword(ResetPasswordRequest request) {
        PasswordResetToken token = passwordResetTokenRepository
                .findByEmailAndVerifiedTrueAndUsedFalseAndExpiryDateAfter(
                        request.getEmail(), LocalDateTime.now()
                )
                .orElseThrow(() -> new RuntimeException("Please verify OTP first"));

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("User not found"));

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        token.setUsed(true);
        passwordResetTokenRepository.save(token);

        return "Password reset successfully";
    }
}