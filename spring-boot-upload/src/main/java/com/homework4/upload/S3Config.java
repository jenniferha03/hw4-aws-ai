package com.homework4.upload;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;

@Configuration
public class S3Config {

    @Bean
    public S3Presigner s3Presigner(org.springframework.core.env.Environment env) {
        String region = env.getProperty("app.aws.region", "us-east-1");
        return S3Presigner.builder()
                .region(Region.of(region))
                .build();
    }
}
