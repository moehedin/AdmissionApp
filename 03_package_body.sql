CREATE OR REPLACE PACKAGE BODY pkg_admission AS

    PROCEDURE check_applicant(p_applicant_id NUMBER) IS
        v_cnt NUMBER;
    BEGIN
        IF p_applicant_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'ID абитуриента не может быть NULL.');
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM applicants WHERE applicant_id = p_applicant_id;
        IF v_cnt = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Абитуриент с ID ' || p_applicant_id || ' не найден.');
        END IF;
    END;

    PROCEDURE check_faculty(p_faculty_id NUMBER) IS
        v_cnt NUMBER;
    BEGIN
        IF p_faculty_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20002, 'ID факультета не может быть NULL.');
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM faculties WHERE faculty_id = p_faculty_id;
        IF v_cnt = 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Факультет с ID ' || p_faculty_id || ' не найден.');
        END IF;
    END;

    PROCEDURE check_exam(p_exam_id NUMBER) IS
        v_cnt NUMBER;
    BEGIN
        IF p_exam_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20007, 'ID экзамена не может быть NULL.');
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM exams WHERE exam_id = p_exam_id;
        IF v_cnt = 0 THEN
            RAISE_APPLICATION_ERROR(-20007, 'Экзамен с ID ' || p_exam_id || ' не найден.');
        END IF;
    END;

    PROCEDURE add_faculty(p_id NUMBER, p_name VARCHAR2, p_passing_score NUMBER) IS
    BEGIN
        IF p_id IS NULL OR TRIM(p_name) IS NULL OR p_passing_score IS NULL OR p_passing_score <= 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Недопустимые данные факультета.');
        END IF;
        INSERT INTO faculties(faculty_id, faculty_name, passing_score)
        VALUES (p_id, TRIM(p_name), p_passing_score);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20004, 'Факультет с таким ID или названием уже существует.');
    END;

    PROCEDURE update_faculty(p_id NUMBER, p_name VARCHAR2, p_passing_score NUMBER) IS
    BEGIN
        check_faculty(p_id);
        IF TRIM(p_name) IS NULL OR p_passing_score IS NULL OR p_passing_score <= 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Недопустимые данные.');
        END IF;
        UPDATE faculties SET faculty_name = TRIM(p_name), passing_score = p_passing_score
        WHERE faculty_id = p_id;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20004, 'Факультет с таким названием уже существует.');
    END;

    PROCEDURE delete_faculty(p_id NUMBER) IS
    BEGIN
        check_faculty(p_id);
        DELETE FROM faculties WHERE faculty_id = p_id;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                RAISE_APPLICATION_ERROR(-20019, 'Нельзя удалить факультет: есть связанные данные.');
            ELSE RAISE; END IF;
    END;

    PROCEDURE add_exam(p_id NUMBER, p_name VARCHAR2, p_max_score NUMBER DEFAULT 100) IS
    BEGIN
        IF p_id IS NULL OR TRIM(p_name) IS NULL OR p_max_score IS NULL OR p_max_score <= 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'Недопустимые данные экзамена.');
        END IF;
        INSERT INTO exams(exam_id, exam_name, max_score) VALUES (p_id, TRIM(p_name), p_max_score);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20006, 'Экзамен с таким ID или названием уже существует.');
    END;

    PROCEDURE update_exam(p_id NUMBER, p_name VARCHAR2, p_max_score NUMBER) IS
        v_max_given NUMBER;
    BEGIN
        check_exam(p_id);
        IF TRIM(p_name) IS NULL OR p_max_score IS NULL OR p_max_score <= 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'Недопустимые данные экзамена.');
        END IF;
        SELECT NVL(MAX(score), 0) INTO v_max_given FROM applicant_exam_results WHERE exam_id = p_id;
        IF p_max_score < v_max_given THEN
            RAISE_APPLICATION_ERROR(-20020, 'Новый макс. балл меньше уже выставленной оценки.');
        END IF;
        UPDATE exams SET exam_name = TRIM(p_name), max_score = p_max_score WHERE exam_id = p_id;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20006, 'Экзамен с таким названием уже существует.');
    END;

    PROCEDURE delete_exam(p_id NUMBER) IS
    BEGIN
        check_exam(p_id);
        DELETE FROM exams WHERE exam_id = p_id;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                RAISE_APPLICATION_ERROR(-20021, 'Нельзя удалить экзамен: он используется.');
            ELSE RAISE; END IF;
    END;

    PROCEDURE add_faculty_exam(p_faculty_id NUMBER, p_exam_id NUMBER) IS
    BEGIN
        check_faculty(p_faculty_id);
        check_exam(p_exam_id);
        INSERT INTO faculty_exams(faculty_id, exam_id) VALUES (p_faculty_id, p_exam_id);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20008, 'Этот экзамен уже добавлен факультету.');
    END;

    PROCEDURE delete_faculty_exam(p_faculty_id NUMBER, p_exam_id NUMBER) IS
        v_app_cnt NUMBER;
    BEGIN
        check_faculty(p_faculty_id);
        check_exam(p_exam_id);
        SELECT COUNT(*) INTO v_app_cnt FROM applicant_faculties WHERE faculty_id = p_faculty_id;
        IF v_app_cnt > 0 THEN
            RAISE_APPLICATION_ERROR(-20022, 'Нельзя менять список: есть заявления.');
        END IF;
        DELETE FROM faculty_exams WHERE faculty_id = p_faculty_id AND exam_id = p_exam_id;
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20023, 'Экзамен не привязан к факультету.');
        END IF;
    END;

    PROCEDURE add_applicant(p_id NUMBER, p_full_name VARCHAR2) IS
    BEGIN
        IF p_id IS NULL OR TRIM(p_full_name) IS NULL THEN
            RAISE_APPLICATION_ERROR(-20009, 'ID и ФИО не могут быть пустыми.');
        END IF;
        INSERT INTO applicants(applicant_id, full_name, state) VALUES (p_id, TRIM(p_full_name), 1);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20010, 'Абитуриент с таким ID уже существует.');
    END;

    PROCEDURE update_applicant(p_id NUMBER, p_full_name VARCHAR2) IS
    BEGIN
        check_applicant(p_id);
        IF TRIM(p_full_name) IS NULL THEN
            RAISE_APPLICATION_ERROR(-20009, 'ФИО не может быть пустым.');
        END IF;
        UPDATE applicants SET full_name = TRIM(p_full_name) WHERE applicant_id = p_id;
    END;

    PROCEDURE delete_applicant(p_id NUMBER) IS
    BEGIN
        check_applicant(p_id);
        DELETE FROM enrolled_lists WHERE applicant_id = p_id;
        DELETE FROM applicants WHERE applicant_id = p_id;
    END;

    PROCEDURE apply_faculty(p_applicant_id NUMBER, p_faculty_id NUMBER) IS
        v_state NUMBER;
        v_exams_cnt NUMBER;
    BEGIN
        check_applicant(p_applicant_id);
        check_faculty(p_faculty_id);
        SELECT state INTO v_state FROM applicants WHERE applicant_id = p_applicant_id;
        IF v_state NOT IN (1, 2) THEN
            RAISE_APPLICATION_ERROR(-20011, 'Нельзя добавить факультет на этом этапе.');
        END IF;
        SELECT COUNT(*) INTO v_exams_cnt FROM faculty_exams WHERE faculty_id = p_faculty_id;
        IF v_exams_cnt = 0 THEN
            RAISE_APPLICATION_ERROR(-20024, 'Для факультета не назначены экзамены.');
        END IF;
        INSERT INTO applicant_faculties(applicant_id, faculty_id) VALUES (p_applicant_id, p_faculty_id);
        UPDATE applicants SET state = 2 WHERE applicant_id = p_applicant_id;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20012, 'Заявление на этот факультет уже подано.');
    END;

    PROCEDURE remove_applicant_faculty(p_applicant_id NUMBER, p_faculty_id NUMBER) IS
        v_state NUMBER;
        v_left_cnt NUMBER;
    BEGIN
        check_applicant(p_applicant_id);
        check_faculty(p_faculty_id);
        SELECT state INTO v_state FROM applicants WHERE applicant_id = p_applicant_id;
        IF v_state = 4 THEN
            RAISE_APPLICATION_ERROR(-20025, 'Абитуриент уже зачислен.');
        END IF;
        DELETE FROM applicant_faculties WHERE applicant_id = p_applicant_id AND faculty_id = p_faculty_id;
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20017, 'Заявление не найдено.');
        END IF;
        SELECT COUNT(*) INTO v_left_cnt FROM applicant_faculties WHERE applicant_id = p_applicant_id;
        IF v_left_cnt = 0 THEN
            UPDATE applicants SET state = 1, chosen_faculty_id = NULL WHERE applicant_id = p_applicant_id;
        ELSIF is_all_exams_passed(p_applicant_id) THEN
            UPDATE applicants SET state = 3 WHERE applicant_id = p_applicant_id;
        ELSE
            UPDATE applicants SET state = 2 WHERE applicant_id = p_applicant_id;
        END IF;
    END;

    PROCEDURE set_exam_result(p_applicant_id NUMBER, p_exam_id NUMBER, p_score NUMBER) IS
        v_state NUMBER;
        v_max_score NUMBER;
        v_is_faculty_exam NUMBER;
    BEGIN
        check_applicant(p_applicant_id);
        check_exam(p_exam_id);
        IF p_score IS NULL OR p_score < 0 THEN
            RAISE_APPLICATION_ERROR(-20013, 'Балл не может быть отрицательным.');
        END IF;
        SELECT state INTO v_state FROM applicants WHERE applicant_id = p_applicant_id;
        IF v_state NOT IN (2, 3) THEN
            RAISE_APPLICATION_ERROR(-20014, 'Нельзя выставить оценку на этом этапе.');
        END IF;
        SELECT max_score INTO v_max_score FROM exams WHERE exam_id = p_exam_id;
        IF p_score > v_max_score THEN
            RAISE_APPLICATION_ERROR(-20015, 'Балл превышает максимальный (' || v_max_score || ').');
        END IF;
        SELECT COUNT(*) INTO v_is_faculty_exam
        FROM faculty_exams fe
        JOIN applicant_faculties af ON fe.faculty_id = af.faculty_id
        WHERE af.applicant_id = p_applicant_id AND fe.exam_id = p_exam_id;
        IF v_is_faculty_exam = 0 THEN
            RAISE_APPLICATION_ERROR(-20016, 'Этот экзамен не входит в список выбранных факультетов.');
        END IF;
        MERGE INTO applicant_exam_results t
        USING (SELECT p_applicant_id a_id, p_exam_id e_id FROM dual) s
        ON (t.applicant_id = s.a_id AND t.exam_id = s.e_id)
        WHEN MATCHED THEN UPDATE SET score = p_score, exam_date = SYSDATE
        WHEN NOT MATCHED THEN INSERT (applicant_id, exam_id, score) VALUES (p_applicant_id, p_exam_id, p_score);
        IF is_all_exams_passed(p_applicant_id) THEN
            UPDATE applicants SET state = 3 WHERE applicant_id = p_applicant_id AND state = 2;
        END IF;
    END;

    PROCEDURE choose_faculty(p_applicant_id NUMBER, p_faculty_id NUMBER) IS
        v_state NUMBER;
        v_cnt NUMBER;
        v_score NUMBER;
        v_passing NUMBER;
    BEGIN
        check_applicant(p_applicant_id);
        check_faculty(p_faculty_id);
        SELECT state INTO v_state FROM applicants WHERE applicant_id = p_applicant_id;
        IF v_state <> 3 THEN
            RAISE_APPLICATION_ERROR(-20018, 'Сначала необходимо сдать все экзамены.');
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM applicant_faculties
        WHERE applicant_id = p_applicant_id AND faculty_id = p_faculty_id;
        IF v_cnt = 0 THEN
            RAISE_APPLICATION_ERROR(-20017, 'Заявление на этот факультет не подавалось.');
        END IF;
        v_score := get_faculty_score(p_applicant_id, p_faculty_id);
        SELECT passing_score INTO v_passing FROM faculties WHERE faculty_id = p_faculty_id;
        IF v_score < v_passing THEN
            RAISE_APPLICATION_ERROR(-20026, 'Набрано ' || v_score || ' баллов, проходной: ' || v_passing || '.');
        END IF;
        UPDATE applicants SET state = 4, chosen_faculty_id = p_faculty_id
        WHERE applicant_id = p_applicant_id;
    END;

    PROCEDURE form_enrolled_lists IS
    BEGIN
        INSERT INTO enrolled_lists(enrollment_id, applicant_id)
        SELECT seq_enrollment.NEXTVAL, applicant_id
        FROM applicants WHERE state = 4
        AND applicant_id NOT IN (SELECT applicant_id FROM enrolled_lists);
    END;

    FUNCTION get_faculty_score(p_applicant_id NUMBER, p_faculty_id NUMBER) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(aer.score), 0) INTO v_total
        FROM applicant_exam_results aer
        JOIN faculty_exams fe ON aer.exam_id = fe.exam_id
        WHERE aer.applicant_id = p_applicant_id AND fe.faculty_id = p_faculty_id;
        RETURN v_total;
    END;

    FUNCTION is_all_exams_passed(p_applicant_id NUMBER) RETURN BOOLEAN IS
        v_needed NUMBER;
        v_passed NUMBER;
    BEGIN
        SELECT COUNT(DISTINCT fe.exam_id) INTO v_needed
        FROM applicant_faculties af
        JOIN faculty_exams fe ON af.faculty_id = fe.faculty_id
        WHERE af.applicant_id = p_applicant_id;
        IF v_needed = 0 THEN RETURN FALSE; END IF;
        SELECT COUNT(DISTINCT aer.exam_id) INTO v_passed
        FROM applicant_exam_results aer
        JOIN faculty_exams fe ON aer.exam_id = fe.exam_id
        JOIN applicant_faculties af ON fe.faculty_id = af.faculty_id
        WHERE aer.applicant_id = p_applicant_id;
        RETURN v_passed >= v_needed;
    END;

    PROCEDURE show_faculties(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT * FROM faculties ORDER BY faculty_id; END;
    PROCEDURE show_faculty_exams(p_faculty_id NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT e.* FROM exams e JOIN faculty_exams fe ON e.exam_id = fe.exam_id WHERE fe.faculty_id = p_faculty_id; END;
    PROCEDURE show_exams(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT * FROM exams ORDER BY exam_id; END;
    PROCEDURE show_applicant(p_applicant_id NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT * FROM applicants WHERE applicant_id = p_applicant_id; END;
    PROCEDURE show_all_applicants(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT * FROM applicants ORDER BY applicant_id; END;
    PROCEDURE show_applicant_faculties(p_applicant_id NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT f.*, af.apply_date FROM faculties f JOIN applicant_faculties af ON f.faculty_id = af.faculty_id WHERE af.applicant_id = p_applicant_id; END;
    PROCEDURE show_applicant_exams(p_applicant_id NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT e.exam_name, aer.score, aer.exam_date FROM applicant_exam_results aer JOIN exams e ON aer.exam_id = e.exam_id WHERE aer.applicant_id = p_applicant_id; END;
    PROCEDURE show_faculty_applicants(p_faculty_id NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT a.* FROM applicants a JOIN applicant_faculties af ON a.applicant_id = af.applicant_id WHERE af.faculty_id = p_faculty_id; END;
    PROCEDURE show_enrolled_list(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN OPEN p_cursor FOR SELECT el.enrollment_id, a.full_name, f.faculty_name, el.enroll_date FROM enrolled_lists el JOIN applicants a ON el.applicant_id = a.applicant_id LEFT JOIN faculties f ON a.chosen_faculty_id = f.faculty_id ORDER BY el.enrollment_id; END;

END pkg_admission;
/
