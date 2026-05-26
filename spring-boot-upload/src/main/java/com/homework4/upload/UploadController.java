package com.homework4.upload;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api")
public class UploadController {

    private final S3PresignService presignService;

    public UploadController(S3PresignService presignService) {
        this.presignService = presignService;
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "ok");
    }

    /**
     * Request body: { "filename": "sensor_raw.csv", "contentType": "text/csv" }
     */
    @PostMapping("/upload/presign")
    public ResponseEntity<PresignResponse> presign(@RequestBody PresignRequest request) {
        PresignResponse response = presignService.createPresignedPutUrl(
                request.filename(),
                request.contentType()
        );
        return ResponseEntity.ok(response);
    }
}
