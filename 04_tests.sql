SET SERVEROUTPUT ON;

-- Тесты FACULTIES
BEGIN pkg_admission.add_faculty(1, 'Информатика', 200); DBMS_OUTPUT.PUT_LINE('T1 OK'); END;
/
BEGIN pkg_admission.add_faculty(1, 'Математика', 180); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T2 OK'); END;
/
BEGIN pkg_admission.add_faculty(2, NULL, 150); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T3 OK'); END;
/
BEGIN pkg_admission.add_faculty(3, 'Физика', -10); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4 OK'); END;
/
BEGIN pkg_admission.update_faculty(1, 'Прикладная информатика', 210); DBMS_OUTPUT.PUT_LINE('T5 OK'); END;
/
BEGIN pkg_admission.delete_faculty(999); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T6 OK'); END;
/

-- Тесты EXAMS
BEGIN pkg_admission.add_exam(1, 'Математика', 100); END;
/
BEGIN pkg_admission.add_exam(2, 'Русский язык', 100); END;
/
BEGIN pkg_admission.add_exam(3, 'Информатика', 100); END;
/
BEGIN pkg_admission.add_exam(4, 'Математика', 100); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T7 OK'); END;
/
BEGIN
    pkg_admission.add_applicant(1, 'Иванов Иван');
    pkg_admission.add_faculty_exam(1, 1);
    pkg_admission.apply_faculty(1, 1);
    pkg_admission.set_exam_result(1, 1, 85);
    pkg_admission.update_exam(1, 'Математика', 80);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T8 OK'); END;
/

-- Тесты состояний
BEGIN pkg_admission.apply_faculty(1, 1); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T10 OK'); END;
/
BEGIN pkg_admission.set_exam_result(1, 1, 150); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T11 OK'); END;
/
BEGIN pkg_admission.set_exam_result(1, 3, 50); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T12 OK'); END;
/
BEGIN
    pkg_admission.set_exam_result(1, 1, 90);
    DBMS_OUTPUT.PUT_LINE('T13 OK');
END;
/
BEGIN
    pkg_admission.add_faculty(2, 'Физика', 280);
    pkg_admission.add_faculty_exam(2, 1);
    pkg_admission.add_faculty_exam(2, 2);
    pkg_admission.apply_faculty(1, 2);
    pkg_admission.set_exam_result(1, 2, 60);
    pkg_admission.choose_faculty(1, 2);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T14 OK'); END;
/
BEGIN pkg_admission.choose_faculty(1, 1); DBMS_OUTPUT.PUT_LINE('T15 OK'); END;
/
BEGIN pkg_admission.remove_applicant_faculty(1, 1); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T16 OK'); END;
/
BEGIN pkg_admission.form_enrolled_lists; DBMS_OUTPUT.PUT_LINE('T17 OK'); END;
/
DECLARE v NUMBER; BEGIN v := pkg_admission.get_faculty_score(1, 1); DBMS_OUTPUT.PUT_LINE('T18 OK: ' || v); END;
/
DECLARE b BOOLEAN; BEGIN b := pkg_admission.is_all_exams_passed(1); DBMS_OUTPUT.PUT_LINE('T19 OK'); END;
/
BEGIN pkg_admission.delete_faculty(1); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T20 OK'); END;
/
