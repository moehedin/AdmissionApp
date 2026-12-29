using System;
using System.Windows.Forms;

namespace AdmissionApp
{
    public class MainForm : Form
    {
        public MainForm()
        {
            Text = "Приемная комиссия — выбор интерфейса";
            Width = 420; Height = 220;
            StartPosition = FormStartPosition.CenterScreen;

            var btnLinked = new Button { Text = "Связанные таблицы", Left = 40, Top = 40, Width = 320, Height = 45 };
            var btnExpand = new Button { Text = "Разворачивающийся интерфейс", Left = 40, Top = 100, Width = 320, Height = 45 };

            btnLinked.Click += (s, e) => new LinkedTablesForm().Show();
            btnExpand.Click += (s, e) => new ExpandableForm().Show();

            Controls.Add(btnLinked);
            Controls.Add(btnExpand);
        }
    }
}
