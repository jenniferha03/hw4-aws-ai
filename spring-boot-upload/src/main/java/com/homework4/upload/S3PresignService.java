package com.homework4.upload;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.PresignedPutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.model.PutObjectPresignRequest;

import java.time.Duration;

@Service
public class S3PresignService {

    private final S3Presigner presigner;
    private final String bucket;
    private final String keyPrefix;
    private final Duration expiry;

    public S3PresignService(
            S3Presigner presigner,
            @Value("${app.s3.bucket}") String bucket,
            @Value("${app.s3.key-prefix:raw/}") String keyPrefix,
            @Value("${app.s3.presign-expiry-seconds:900}") long expirySeconds
    ) {
        this.presigner = presigner;
        this.bucket = bucket;
        this.keyPrefix = keyPrefix.endsWith("/") ? keyPrefix : keyPrefix + "/";
        this.expiry = Duration.ofSeconds(expirySeconds);
    }

    public PresignResponse createPresignedPutUrl(String filename, String contentType) {
        String safeName = filename == null ? "upload.bin" : filename.replaceAll("[^a-zA-Z0-9._-]", "_");
        String key = keyPrefix + safeName;

        PutObjectRequest objectRequest = PutObjectRequest.builder()
                .bucket(bucket)
                .key(key)
                .contentType(contentType != null ? contentType : "application/octet-stream")
                .build();

        PutObjectPresignRequest presignRequest = PutObjectPresignRequest.builder()
                .signatureDuration(expiry)
                .putObjectRequest(objectRequest)
                .build();

        PresignedPutObjectRequest presigned = presigner.presignPutObject(presignRequest);

        return new PresignResponse(
                presigned.url().toString(),
                bucket,
                key,
                expiry.getSeconds()
        );
    }
}
