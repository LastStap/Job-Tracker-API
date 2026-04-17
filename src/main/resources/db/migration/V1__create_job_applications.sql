CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE job_applications
(
    id             UUID PRIMARY KEY                  DEFAULT gen_random_uuid(),

    company_name   VARCHAR(255)             NOT NULL,
    position_title VARCHAR(255)             NOT NULL,
    status         VARCHAR(50)              NOT NULL,
    source         VARCHAR(100),
    job_url        VARCHAR(1000),
    location       VARCHAR(255),
    salary_min     NUMERIC(10, 2),
    salary_max     NUMERIC(10, 2),
    applied_at     DATE,

    created_at     TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_job_applications_company_name_not_blank
        CHECK (btrim(company_name) <> ''),

    CONSTRAINT chk_job_applications_position_title_not_blank
        CHECK (btrim(position_title) <> ''),

    CONSTRAINT chk_job_applications_status
        CHECK (status IN (
                          'SAVED',
                          'APPLIED',
                          'HR_SCREEN',
                          'TECH_INTERVIEW',
                          'FINAL_INTERVIEW',
                          'OFFER',
                          'REJECTED',
                          'ACCEPTED'
            )),

    CONSTRAINT chk_job_applications_salary_range
        CHECK (
            salary_min IS NULL
                OR salary_max IS NULL
                OR salary_min <= salary_max
            )
);