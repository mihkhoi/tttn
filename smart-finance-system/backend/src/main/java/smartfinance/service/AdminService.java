package smartfinance.service;

import smartfinance.dto.response.AdminStatsResponse;
import smartfinance.dto.response.UserResponse;

import java.util.List;

public interface AdminService {

    List<UserResponse> getAllUsers();

    UserResponse getUserById(Long id);

    UserResponse updateUserRole(Long id, String role);

    void deleteUser(Long id);

    AdminStatsResponse getStats();
}
