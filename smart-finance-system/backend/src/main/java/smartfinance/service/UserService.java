package smartfinance.service;

import smartfinance.dto.request.ChangePasswordRequest;
import smartfinance.dto.request.UpdateProfileRequest;
import smartfinance.dto.response.UserProfileResponse;

public interface UserService {

    UserProfileResponse getCurrentUser(String email);

    UserProfileResponse updateProfile(String email, UpdateProfileRequest request);

    void changePassword(String email, ChangePasswordRequest request);
}
