using System;
using System.Data;
using System.Drawing;
using System.Windows.Forms;

namespace AdmissionApp
{
    public class ExpandableForm : Form
    {
        private DataGridView dgvMain;
        private string currentTable = "APPLICANTS";

        public ExpandableForm()
        {
            Text = "Разворачивающийся интерфейс (двойной щелчок по столбцу связи)";
            Width = 1100; Height = 600;
            WindowState = FormWindowState.Maximized;

            var menu = new MenuStrip();
            var mnu = new ToolStripMenuItem("Главная таблица");
            foreach (var t in new[] { "APPLICANTS", "FACULTIES", "EXAMS" })
            {
                var it = new ToolStripMenuItem(t);
                it.Click += (s, e) => { currentTable = t; LoadMain(); };
                mnu.DropDownItems.Add(it);
            }
            menu.Items.Add(mnu);
            MainMenuStrip = menu;
            Controls.Add(menu);

            dgvMain = new DataGridView
            {
                Top = 30, Left = 10, Width = 1060, Height = 520,
                Anchor = AnchorStyles.Top | AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right,
                ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                MultiSelect = false, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };
            dgvMain.CellDoubleClick += DgvMain_CellDoubleClick;
            dgvMain.DataBindingComplete += (s, e) => HighlightLinkColumns();
            Controls.Add(dgvMain);

            LoadMain();
        }

        private void HighlightLinkColumns()
        {
            foreach (DataGridViewColumn col in dgvMain.Columns)
            {
                if (col.Name.EndsWith("_ID") && col.Name != "FACULTY_ID" && col.Name != "EXAM_ID" && col.Name != "APPLICANT_ID")
                    col.DefaultCellStyle.BackColor = Color.LightYellow;
            }
        }

        private void LoadMain()
        {
            dgvMain.DataSource = currentTable switch
            {
                "APPLICANTS" => DbHelper.ExecCursorProc("pkg_admission.show_all_applicants", DbHelper.CursorOut()),
                "FACULTIES" => DbHelper.ExecCursorProc("pkg_admission.show_faculties", DbHelper.CursorOut()),
                "EXAMS" => DbHelper.ExecCursorProc("pkg_admission.show_exams", DbHelper.CursorOut()),
                _ => null
            };
        }

        private void DgvMain_CellDoubleClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0 || e.ColumnIndex < 0) return;
            string colName = dgvMain.Columns[e.ColumnIndex].Name;
            var row = dgvMain.Rows[e.RowIndex];

            DataTable dt = null; string title = null;

            if (currentTable == "APPLICANTS")
            {
                int appId = Convert.ToInt32(row.Cells["APPLICANT_ID"].Value);
                if (colName == "CHOSEN_FACULTY_ID")
                { dt = DbHelper.ExecCursorProc("pkg_admission.show_applicant_faculties", DbHelper.P("p_applicant_id", appId), DbHelper.CursorOut()); title = "Факультеты абитуриента"; }
                else return;
            }
            else if (currentTable == "FACULTIES")
            {
                int facId = Convert.ToInt32(row.Cells["FACULTY_ID"].Value);
                if (colName == "FACULTY_ID")
                { dt = DbHelper.ExecCursorProc("pkg_admission.show_faculty_exams", DbHelper.P("p_faculty_id", facId), DbHelper.CursorOut()); title = "Экзамены факультета"; }
                else return;
            }
            else return;

            var popup = new Form
            {
                Text = title,
                Width = 600, Height = 400,
                StartPosition = FormStartPosition.CenterParent
            };
            var dgv = new DataGridView
            {
                Dock = DockStyle.Fill, ReadOnly = true,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                DataSource = dt
            };
            popup.Controls.Add(dgv);
            popup.Show(this);
        }
    }
}
