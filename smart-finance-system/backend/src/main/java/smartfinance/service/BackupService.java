package smartfinance.service;

import smartfinance.dto.response.BackupDataResponse;

public interface BackupService {
    BackupDataResponse exportData(String email);
    void importData(String email, BackupDataResponse data);
}
