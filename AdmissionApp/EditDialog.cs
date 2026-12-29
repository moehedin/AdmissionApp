using System;
using System.Data;
using System.Windows.Forms;

namespace AdmissionApp
{
    public class EditDialog : Form
    {
        private readonly string table;
        private readonly DataGridViewRow row;
        private readonly TextBox[] boxes;
        private readonly string[] cols;

        public EditDialog(string table, DataGridViewRow row)
        {
            this.table = table; this.row = row;
            Text = row == null ? "Добавить" : "Изменить";
            Width = 420; Height = 320;
            StartPosition = FormStartPosition.CenterParent;

            cols = GetColumns(table);
            boxes = new TextBox[cols.Length];

            for (int i = 0; i < cols.Length; i++)
            {
                Controls.Add(new Label { Text = cols[i], Left = 20, Top = 25 + i * 40, Width = 150 });
                boxes[i] = new TextBox { Left = 180, Top = 20 + i * 40, Width = 200 };
                if (row != null && row.Cells[cols[i]].Value != null)
                    boxes[i].Text = row.Cells[cols[i]].Value.ToString();
                if (row == null && cols[i] == "STATE") boxes[i].Text = "1";
                Controls.Add(boxes[i]);
            }

            var btnOk = new Button { Text = "OK", DialogResult = DialogResult.OK, Left = 180, Top = 20 + cols.Length * 40, Width = 90 };
            var btnCancel = new Button { Text = "Отмена", DialogResult = DialogResult.Cancel, Left = 290, Top = 20 + cols.Length * 40, Width = 90 };
            Controls.AddRange(new Control[] { btnOk, btnCancel });
            AcceptButton = btnOk; CancelButton = btnCancel;
        }

        private static string[] GetColumns(string t) => t switch
        {
            "FACULTIES" => new[] { "FACULTY_ID", "FACULTY_NAME", "PASSING_SCORE" },
            "EXAMS" => new[] { "EXAM_ID", "EXAM_NAME", "MAX_SCORE" },
            "APPLICANTS" => new[] { "APPLICANT_ID", "FULL_NAME", "STATE", "CHOSEN_FACULTY_ID" },
            _ => Array.Empty<string>()
        };

        protected override void OnClosing(System.ComponentModel.CancelEventArgs e)
        {
            if (DialogResult == DialogResult.OK)
            {
                try { Save(); }
                catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка"); e.Cancel = true; }
            }
            base.OnClosing(e);
        }

        private void Save()
        {
            if (table == "FACULTIES")
            {
                var p = new[] { DbHelper.P("p_id", decimal.Parse(boxes[0].Text)), DbHelper.P("p_name", boxes[1].Text), DbHelper.P("p_passing_score", decimal.Parse(boxes[2].Text)) };
                if (row == null) DbHelper.ExecProc("pkg_admission.add_faculty", p);
                else DbHelper.ExecProc("pkg_admission.update_faculty", p);
            }
            else if (table == "EXAMS")
            {
                var p = new[] { DbHelper.P("p_id", decimal.Parse(boxes[0].Text)), DbHelper.P("p_name", boxes[1].Text), DbHelper.P("p_max_score", decimal.Parse(boxes[2].Text)) };
                if (row == null) DbHelper.ExecProc("pkg_admission.add_exam", p);
                else DbHelper.ExecProc("pkg_admission.update_exam", p);
            }
            else if (table == "APPLICANTS")
            {
                var p = new[] { DbHelper.P("p_id", decimal.Parse(boxes[0].Text)), DbHelper.P("p_full_name", boxes[1].Text) };
                if (row == null) DbHelper.ExecProc("pkg_admission.add_applicant", p);
                else DbHelper.ExecProc("pkg_admission.update_applicant", p);
            }
        }
    }
}
