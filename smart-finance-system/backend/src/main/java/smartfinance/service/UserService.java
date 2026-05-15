package smartfinance.service;

import smartfinance.dto.response.UserProfileResponse;

public interface UserService {

    UserProfileResponse getCurrentUser(String email);
}