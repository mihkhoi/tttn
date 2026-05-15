package smartfinance.controller;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import smartfinance.dto.request.LoginRequest;
import smartfinance.dto.request.RegisterRequest;
import smartfinance.dto.response.AuthResponse;
import smartfinance.service.AuthService;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc(addFilters = false)
class AuthControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private AuthService authService;

    @Test
    void register_ShouldReturnOk_WhenRequestIsValid() throws Exception {
        AuthResponse response = AuthResponse.builder()
                .userId(1L)
                .fullName("Nguyen Van A")
                .email("a@gmail.com")
                .accessToken("fake-jwt-token")
                .tokenType("Bearer")
                .message("Register successfully")
                .build();

        when(authService.register(any(RegisterRequest.class))).thenReturn(response);

        String requestBody = """
                {
                  "fullName": "Nguyen Van A",
                  "email": "a@gmail.com",
                  "password": "123456"
                }
                """;

        mockMvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(requestBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.userId").value(1))
                .andExpect(jsonPath("$.fullName").value("Nguyen Van A"))
                .andExpect(jsonPath("$.email").value("a@gmail.com"))
                .andExpect(jsonPath("$.accessToken").value("fake-jwt-token"))
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andExpect(jsonPath("$.message").value("Register successfully"));

        verify(authService).register(any(RegisterRequest.class));
    }

    @Test
    void login_ShouldReturnOk_WhenRequestIsValid() throws Exception {
        AuthResponse response = AuthResponse.builder()
                .userId(1L)
                .fullName("Nguyen Van A")
                .email("a@gmail.com")
                .accessToken("fake-jwt-token")
                .tokenType("Bearer")
                .message("Login successfully")
                .build();

        when(authService.login(any(LoginRequest.class))).thenReturn(response);

        String requestBody = """
                {
                  "email": "a@gmail.com",
                  "password": "123456"
                }
                """;

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(requestBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.userId").value(1))
                .andExpect(jsonPath("$.fullName").value("Nguyen Van A"))
                .andExpect(jsonPath("$.email").value("a@gmail.com"))
                .andExpect(jsonPath("$.accessToken").value("fake-jwt-token"))
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andExpect(jsonPath("$.message").value("Login successfully"));

        verify(authService).login(any(LoginRequest.class));
    }

    @Test
    void register_ShouldReturnBadRequest_WhenRequestIsInvalid() throws Exception {
        String requestBody = """
                {
                  "fullName": "",
                  "email": "invalid-email",
                  "password": "123"
                }
                """;

        mockMvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(requestBody))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400))
                .andExpect(jsonPath("$.error").value("Validation Failed"))
                .andExpect(jsonPath("$.message").value("Request validation failed"))
                .andExpect(jsonPath("$.path").value("/api/auth/register"));

        verify(authService, never()).register(any(RegisterRequest.class));
    }
}