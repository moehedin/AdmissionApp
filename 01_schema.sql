CREATE TABLE faculties (
    faculty_id    NUMBER(10) PRIMARY KEY,
    faculty_name  VARCHAR2(100) NOT NULL UNIQUE,
    passing_score NUMBER(5,2) NOT NULL CHECK (passing_score > 0)
);

CREATE TABLE exams (
    exam_id   NUMBER(10) PRIMARY KEY,
    exam_name VARCHAR2(100) NOT NULL UNIQUE,
    max_score NUMBER(5,2) DEFAULT 100 NOT NULL CHECK (max_score > 0)
);

CREATE TABLE faculty_exams (
    faculty_id NUMBER(10) NOT NULL REFERENCES faculties(faculty_id),
    exam_id    NUMBER(10) NOT NULL REFERENCES exams(exam_id),
    CONSTRAINT pk_faculty_exams PRIMARY KEY (faculty_id, exam_id)
);

CREATE TABLE applicants (
    applicant_id      NUMBER(10) PRIMARY KEY,
    full_name         VARCHAR2(150) NOT NULL,
    state             NUMBER(1) DEFAULT 1 NOT NULL CHECK (state IN (1, 2, 3, 4)),
    chosen_faculty_id NUMBER(10) REFERENCES faculties(faculty_id)
);

CREATE TABLE applicant_faculties (
    applicant_id NUMBER(10) NOT NULL REFERENCES applicants(applicant_id) ON DELETE CASCADE,
    faculty_id   NUMBER(10) NOT NULL REFERENCES faculties(faculty_id),
    apply_date   DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_applicant_faculties PRIMARY KEY (applicant_id, faculty_id)
);

CREATE TABLE applicant_exam_results (
    applicant_id NUMBER(10) NOT NULL REFERENCES applicants(applicant_id) ON DELETE CASCADE,
    exam_id      NUMBER(10) NOT NULL REFERENCES exams(exam_id),
    score        NUMBER(5,2) NOT NULL CHECK (score >= 0),
    exam_date    DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT pk_applicant_exam_results PRIMARY KEY (applicant_id, exam_id)
);

CREATE TABLE enrolled_lists (
    enrollment_id NUMBER(10) PRIMARY KEY,
    applicant_id  NUMBER(10) NOT NULL UNIQUE REFERENCES applicants(applicant_id),
    enroll_date   DATE DEFAULT SYSDATE NOT NULL
);

CREATE SEQUENCE seq_enrollment START WITH 1 INCREMENT BY 1;
