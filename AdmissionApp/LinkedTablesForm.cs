using System;
using System.Data;
using System.Windows.Forms;
using Oracle.ManagedDataAccess.Client;

namespace AdmissionApp
{
    public class LinkedTablesForm : Form
    {
        private DataGridView dgvMain;
        private DataGridView dgvRelated1;
        private DataGridView dgvRelated2;
        private MenuStrip menuStrip;
        private string currentTable = "FACULTIES";
        private bool loading = false;

        public LinkedTablesForm()
        {
            Text = "Интерфейс связанных таблиц";
            Width = 1300; Height = 750;
            WindowState = FormWindowState.Maximized;

            menuStrip = new MenuStrip();
            var mnuTables = new ToolStripMenuItem("Главная таблица");
            foreach (var t in new[] { "FACULTIES", "EXAMS", "APPLICANTS" })
            {
                var item = new ToolStripMenuItem(t);
                item.Click += (s, e) => { currentTable = t; LoadMain(); };
                mnuTables.DropDownItems.Add(item);
            }

            var mnuActions = new ToolStripMenuItem("Действия");
            var mnuAdd = new ToolStripMenuItem("Добавить", null, (s, e) => EditRow(null));
            var mnuEdit = new ToolStripMenuItem("Изменить", null, (s, e) => EditRow(dgvMain.CurrentRow));
            var mnuDel = new ToolStripMenuItem("Удалить", null, (s, e) => DeleteRow());

            var mnuApply = new ToolStripMenuItem("Подать заявление", null, (s, e) => DoApply());
            var mnuExamRes = new ToolStripMenuItem("Выставить оценку", null, (s, e) => DoExamResult());
            var mnuChoose = new ToolStripMenuItem("Выбрать факультет", null, (s, e) => DoChoose());
            var mnuEnroll = new ToolStripMenuItem("Сформировать списки зачисленных", null, (s, e) => DoEnroll());

            mnuActions.DropDownItems.AddRange(new ToolStripItem[] { mnuAdd, mnuEdit, mnuDel,
                new ToolStripSeparator(), mnuApply, mnuExamRes, mnuChoose, mnuEnroll });
            menuStrip.Items.AddRange(new ToolStripItem[] { mnuTables, mnuActions });
            MainMenuStrip = menuStrip;
            Controls.Add(menuStrip);

            var lblMain = new Label { Text = "Главная таблица:", Top = 30, Left = 10, Width = 200 };
            var lblRel = new Label { Text = "Связанные данные:", Top = 350, Left = 10, Width = 200 };

            dgvMain = new DataGridView
            {
                Left = 10, Top = 55, Width = 1260, Height = 280,
                Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right,
                ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                MultiSelect = false, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };
            dgvMain.SelectionChanged += (s, e) => { if (!loading) LoadRelated(); };

            dgvRelated1 = new DataGridView
            {
                Left = 10, Top = 375, Width = 620, Height = 300,
                Anchor = AnchorStyles.Top | AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right,
                ReadOnly = true, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };
            dgvRelated2 = new DataGridView
            {
                Left = 650, Top = 375, Width = 620, Height = 300,
                Anchor = AnchorStyles.Top | AnchorStyles.Bottom | AnchorStyles.Right,
                ReadOnly = true, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };

            Controls.AddRange(new Control[] { lblMain, lblRel, dgvMain, dgvRelated1, dgvRelated2 });
            LoadMain();
        }

        private void LoadMain()
        {
            loading = true;
            try
            {
                DataTable dt = currentTable switch
                {
                    "FACULTIES" => DbHelper.ExecCursorProc("pkg_admission.show_faculties", DbHelper.CursorOut()),
                    "EXAMS" => DbHelper.ExecCursorProc("pkg_admission.show_exams", DbHelper.CursorOut()),
                    "APPLICANTS" => DbHelper.ExecCursorProc("pkg_admission.show_all_applicants", DbHelper.CursorOut()),
                    _ => null
                };
                dgvMain.DataSource = dt;
                dgvRelated1.DataSource = null;
                dgvRelated2.DataSource = null;
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка"); }
            finally { loading = false; }
        }

        private void LoadRelated()
        {
            if (dgvMain.CurrentRow == null || dgvMain.CurrentRow.IsNewRow) return;
            if (currentTable == "FACULTIES" && dgvMain.Columns["FACULTY_ID"] == null) return;
            if (currentTable == "APPLICANTS" && dgvMain.Columns["APPLICANT_ID"] == null) return;

            try
            {
                if (currentTable == "FACULTIES")
                {
                    int id = Convert.ToInt32(dgvMain.CurrentRow.Cells["FACULTY_ID"].Value);
                    dgvRelated1.DataSource = DbHelper.ExecCursorProc("pkg_admission.show_faculty_exams",
                        DbHelper.P("p_faculty_id", id), DbHelper.CursorOut());
                    dgvRelated2.DataSource = DbHelper.ExecCursorProc("pkg_admission.show_faculty_applicants",
                        DbHelper.P("p_faculty_id", id), DbHelper.CursorOut());
                }
                else if (currentTable == "APPLICANTS")
                {
                    int id = Convert.ToInt32(dgvMain.CurrentRow.Cells["APPLICANT_ID"].Value);
                    dgvRelated1.DataSource = DbHelper.ExecCursorProc("pkg_admission.show_applicant_faculties",
                        DbHelper.P("p_applicant_id", id), DbHelper.CursorOut());
                    dgvRelated2.DataSource = DbHelper.ExecCursorProc("pkg_admission.show_applicant_exams",
                        DbHelper.P("p_applicant_id", id), DbHelper.CursorOut());
                }
                else
                {
                    dgvRelated1.DataSource = null;
                    dgvRelated2.DataSource = null;
                }
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка"); }
        }

        private int? GetCurrentId(string colName)
        {
            if (dgvMain.CurrentRow == null || dgvMain.Columns[colName] == null) return null;
            var val = dgvMain.CurrentRow.Cells[colName].Value;
            if (val == null || val == DBNull.Value) return null;
            return Convert.ToInt32(val);
        }

        private void DoApply()
        {
            if (currentTable != "APPLICANTS") { MessageBox.Show("Выберите главную таблицу APPLICANTS"); return; }
            int? appId = GetCurrentId("APPLICANT_ID");
            if (appId == null) return;

            int? facId = AskId("Введите ID факультета для подачи заявления:");
            if (facId == null) return;

            try
            {
                DbHelper.ExecProc("pkg_admission.apply_faculty",
                    DbHelper.P("p_applicant_id", appId.Value),
                    DbHelper.P("p_faculty_id", facId.Value));
                MessageBox.Show("Заявление подано, состояние -> 2");
                LoadMain();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка"); }
        }

        private void DoExamResult()
        {
            if (currentTable != "APPLICANTS") { MessageBox.Show("Выберите главную таблицу APPLICANTS"); return; }
            int? appId = GetCurrentId("APPLICANT_ID");
            if (appId == null) return;

            int? examId = AskId("Введите ID экзамена:");
            if (examId == null) return;

            decimal? score = AskDecimal("Введите балл:");
            if (score == null) return;

            try
            {
                DbHelper.ExecProc("pkg_admission.set_exam_result",
                    DbHelper.P("p_applicant_id", appId.Value),
                    DbHelper.P("p_exam_id", examId.Value),
                    DbHelper.P("p_score", score.Value));
                MessageBox.Show("Оценка выставлена");
                LoadMain();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка"); }
        }

        private void DoChoose()
        {
            if (currentTable != "APPLICANTS") { MessageBox.Show("Выберите главную таблицу APPLICANTS"); return; }
            int? appId = GetCurrentId("APPLICANT_ID");
            if (appId == null) return;

            int? facId = AskId("Введите ID факультета для выбора (после сдачи всех экзаменов):");
            if (facId == null) return;

            try
            {
                DbHelper.ExecProc("pkg_admission.choose_faculty",
                    DbHelper.P("p_applicant_id", appId.Value),
                    DbHelper.P("p_faculty_id", facId.Value));
                MessageBox.Show("Факультет выбран, состояние -> 4");
                LoadMain();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка"); }
        }

        private void DoEnroll()
        {
            try
            {
                DbHelper.ExecProc("pkg_admission.form_enrolled_lists");
                MessageBox.Show("Списки зачисленных сформированы");
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка"); }
        }

        private int? AskId(string prompt)
        {
            using var dlg = new PromptDialog(prompt, "Ввод ID");
            if (dlg.ShowDialog() == DialogResult.OK && int.TryParse(dlg.Value, out int v)) return v;
            return null;
        }

        private decimal? AskDecimal(string prompt)
        {
            using var dlg = new PromptDialog(prompt, "Ввод балла");
            if (dlg.ShowDialog() == DialogResult.OK && decimal.TryParse(dlg.Value, out decimal v)) return v;
            return null;
        }

        private void EditRow(DataGridViewRow row)
        {
            using var dlg = new EditDialog(currentTable, row);
            if (dlg.ShowDialog() == DialogResult.OK) LoadMain();
        }

        private void DeleteRow()
        {
            if (dgvMain.CurrentRow == null) return;
            try
            {
                int id = Convert.ToInt32(dgvMain.CurrentRow.Cells[0].Value);
                switch (currentTable)
                {
                    case "FACULTIES": DbHelper.ExecProc("pkg_admission.delete_faculty", DbHelper.P("p_id", id)); break;
                    case "EXAMS": DbHelper.ExecProc("pkg_admission.delete_exam", DbHelper.P("p_id", id)); break;
                    case "APPLICANTS": DbHelper.ExecProc("pkg_admission.delete_applicant", DbHelper.P("p_id", id)); break;
                }
                LoadMain();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка удаления"); }
        }
    }

    public class PromptDialog : Form
    {
        private readonly TextBox txt;
        public string Value => txt.Text;

        public PromptDialog(string prompt, string title)
        {
            Text = title;
            Width = 420; Height = 170;
            StartPosition = FormStartPosition.CenterParent;

            Controls.Add(new Label { Text = prompt, Left = 15, Top = 15, Width = 370 });
            txt = new TextBox { Left = 15, Top = 45, Width = 370 };
            Controls.Add(txt);

            var btnOk = new Button { Text = "OK", DialogResult = DialogResult.OK, Left = 200, Top = 85, Width = 85 };
            var btnCancel = new Button { Text = "Отмена", DialogResult = DialogResult.Cancel, Left = 295, Top = 85, Width = 85 };
            Controls.AddRange(new Control[] { btnOk, btnCancel });
            AcceptButton = btnOk; CancelButton = btnCancel;
        }
    }
}
