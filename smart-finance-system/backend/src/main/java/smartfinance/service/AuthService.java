package smartfinance.service;

import smartfinance.dto.request.ForgotPasswordRequest;
import smartfinance.dto.request.LoginRequest;
import smartfinance.dto.request.RegisterRequest;
import smartfinance.dto.request.ResetPasswordRequest;
import smartfinance.dto.request.VerifyOtpRequest;
import smartfinance.dto.response.AuthResponse;

public interface AuthService {

    AuthResponse register(RegisterRequest request);

    AuthResponse login(LoginRequest request);

    String forgotPassword(ForgotPasswordRequest request);

    String verifyOtp(VerifyOtpRequest request);

    String resetPassword(ResetPasswordRequest request);
}