CREATE OR REPLACE PACKAGE pkg_admission AS
    PROCEDURE add_faculty(p_id NUMBER, p_name VARCHAR2, p_passing_score NUMBER);
    PROCEDURE update_faculty(p_id NUMBER, p_name VARCHAR2, p_passing_score NUMBER);
    PROCEDURE delete_faculty(p_id NUMBER);

    PROCEDURE add_exam(p_id NUMBER, p_name VARCHAR2, p_max_score NUMBER DEFAULT 100);
    PROCEDURE update_exam(p_id NUMBER, p_name VARCHAR2, p_max_score NUMBER);
    PROCEDURE delete_exam(p_id NUMBER);

    PROCEDURE add_faculty_exam(p_faculty_id NUMBER, p_exam_id NUMBER);
    PROCEDURE delete_faculty_exam(p_faculty_id NUMBER, p_exam_id NUMBER);

    PROCEDURE add_applicant(p_id NUMBER, p_full_name VARCHAR2);
    PROCEDURE update_applicant(p_id NUMBER, p_full_name VARCHAR2);
    PROCEDURE delete_applicant(p_id NUMBER);

    PROCEDURE apply_faculty(p_applicant_id NUMBER, p_faculty_id NUMBER);
    PROCEDURE remove_applicant_faculty(p_applicant_id NUMBER, p_faculty_id NUMBER);
    PROCEDURE set_exam_result(p_applicant_id NUMBER, p_exam_id NUMBER, p_score NUMBER);
    PROCEDURE choose_faculty(p_applicant_id NUMBER, p_faculty_id NUMBER);
    PROCEDURE form_enrolled_lists;

    FUNCTION get_faculty_score(p_applicant_id NUMBER, p_faculty_id NUMBER) RETURN NUMBER;
    FUNCTION is_all_exams_passed(p_applicant_id NUMBER) RETURN BOOLEAN;

    PROCEDURE show_faculties(p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_faculty_exams(p_faculty_id NUMBER, p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_exams(p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_applicant(p_applicant_id NUMBER, p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_all_applicants(p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_applicant_faculties(p_applicant_id NUMBER, p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_applicant_exams(p_applicant_id NUMBER, p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_faculty_applicants(p_faculty_id NUMBER, p_cursor OUT SYS_REFCURSOR);
    PROCEDURE show_enrolled_list(p_cursor OUT SYS_REFCURSOR);
END pkg_admission;
/
