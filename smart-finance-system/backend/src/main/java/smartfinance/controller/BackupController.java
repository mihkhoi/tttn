package smartfinance.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.response.BackupDataResponse;
import smartfinance.service.BackupService;

@RestController
@RequestMapping("/api/backup")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class BackupController {

    private final BackupService backupService;

    @GetMapping("/export")
    public ResponseEntity<BackupDataResponse> exportData(Authentication authentication) {
        BackupDataResponse data = backupService.exportData(authentication.getName());
        return ResponseEntity.ok(data);
    }

    @PostMapping("/import")
    public ResponseEntity<String> importData(
            Authentication authentication,
            @RequestBody BackupDataResponse data
    ) {
        try {
            backupService.importData(authentication.getName(), data);
            return ResponseEntity.ok("Import thành công");
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Lỗi: " + e.getMessage());
        }
    }
}
