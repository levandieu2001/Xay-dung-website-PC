using System;
using System.IO;
using System.Data.SqlClient;

class PhantomBackup
{
    static int Main()
    {
        string log = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "backup.log");
        try
        {
            using (var db = new SqlConnection(@"Server=.\SQLEXPRESS;Database=master;Integrated Security=True;Connect Timeout=30"))
            using (var cmd = db.CreateCommand())
            {
                db.Open();
                cmd.CommandTimeout = 1800;
                cmd.CommandText = "SELECT CONVERT(nvarchar(1024),SERVERPROPERTY('InstanceDefaultBackupPath'))";
                string folder = Convert.ToString(cmd.ExecuteScalar());
                if (!Path.IsPathRooted(folder)) throw new IOException("SQL backup path unavailable");
                string path = Path.Combine(folder, "PHANTOM_PCMComputerDB_" + DateTime.Now.ToString("yyyyMMdd_HHmmss_fff") + ".bak");
                cmd.CommandText = "BACKUP DATABASE [PCMComputerDB] TO DISK=@file WITH COPY_ONLY,CHECKSUM; RESTORE VERIFYONLY FROM DISK=@file WITH CHECKSUM;";
                cmd.Parameters.AddWithValue("@file", path);
                cmd.ExecuteNonQuery();
                File.AppendAllText(log, DateTime.Now.ToString("s")+" OK "+path+Environment.NewLine);
            }
            return 0;
        }
        catch (Exception ex)
        {
            File.AppendAllText(log, DateTime.Now.ToString("s")+" ERROR "+ex.Message+Environment.NewLine);
            return 1;
        }
    }
}
