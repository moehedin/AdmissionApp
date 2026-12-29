using Oracle.ManagedDataAccess.Client;
using System.Data;

namespace AdmissionApp
{
    public static class DbHelper
    {
        private const string ConnStr =
            "User Id=admission_user;Password=admission_pass;Data Source=localhost:1521/XEPDB1;";

        public static OracleConnection GetConnection()
        {
            var conn = new OracleConnection(ConnStr);
            conn.Open();
            return conn;
        }

        public static void ExecProc(string procName, params OracleParameter[] parameters)
        {
            using (var conn = GetConnection())
            using (var cmd = new OracleCommand(procName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddRange(parameters);
                cmd.ExecuteNonQuery();
            }
        }

        public static DataTable ExecCursorProc(string procName, params OracleParameter[] parameters)
        {
            using (var conn = GetConnection())
            using (var cmd = new OracleCommand(procName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddRange(parameters);
                var da = new OracleDataAdapter(cmd);
                var dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        public static OracleParameter P(string name, object value)
        {
            return new OracleParameter(name, value ?? DBNull.Value);
        }

        public static OracleParameter CursorOut(string name = "p_cursor")
        {
            var p = new OracleParameter(name, OracleDbType.RefCursor);
            p.Direction = ParameterDirection.Output;
            return p;
        }
    }
}
