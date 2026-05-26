package com.homework4.upload;

public record PresignResponse(String uploadUrl, String bucket, String key, long expiresInSeconds) {
}
