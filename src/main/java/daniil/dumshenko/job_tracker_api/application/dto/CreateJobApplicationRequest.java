package daniil.dumshenko.job_tracker_api.application.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.LocalDate;

public record CreateJobApplicationRequest(
        @NotBlank
        @Size(max = 255)
        String companyName,

        @NotBlank
        @Size(max = 255)
        String positionTitle,

        @NotNull
        @Size(max = 50)
        String status,

        @Size(max = 100)
        String source,

        @Size(max = 1000)
        String jobUrl,

        @Size(max = 255)
        String location,

        BigDecimal salaryMin,

        BigDecimal salaryMax,

        LocalDate appliedAt
) {}
