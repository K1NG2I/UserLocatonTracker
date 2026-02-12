using Microsoft.Data.Sqlite;
using UserLocationTracker.Api.Services;

namespace UserLocationTracker.Api.Data;

public static class DbSeeder
{
    public static void EnsureAdminUser(SqliteDb db)
    {
        using var conn = db.OpenConnection();

        long? adminId = null;
        using (var cmd = conn.CreateCommand())
        {
            cmd.CommandText = "SELECT id FROM \"user\" WHERE username = $username;";
            cmd.Parameters.AddWithValue("$username", "admin");
            var result = cmd.ExecuteScalar();
            if (result is long id)
                adminId = id;
        }

        if (adminId.HasValue)
            return;

        long rankId;
        using (var rankCmd = conn.CreateCommand())
        {
            rankCmd.CommandText = "SELECT id FROM rank WHERE name = 'rank1';";
            var result = rankCmd.ExecuteScalar();
            if (result is null)
                throw new InvalidOperationException("rank1 not found");
            rankId = (long)result;
        }

        var passwordHash = Security.HashPassword("admin");
        var aadhaarMasked = Security.MaskAadhaar("000000000000");
        var aadhaarHash = Security.HashAadhaar("000000000000");

        using var insert = conn.CreateCommand();
        insert.CommandText = @"
            INSERT INTO ""user"" (
                username, password_hash, aadhaar_masked, aadhaar_hash,
                rank_id, is_active, created_by, updated_by
            ) VALUES ($username, $password_hash, $aadhaar_masked, $aadhaar_hash, $rank_id, 1, $created_by, $updated_by);
        ";
        insert.Parameters.AddWithValue("$username", "admin");
        insert.Parameters.AddWithValue("$password_hash", passwordHash);
        insert.Parameters.AddWithValue("$aadhaar_masked", aadhaarMasked);
        insert.Parameters.AddWithValue("$aadhaar_hash", aadhaarHash);
        insert.Parameters.AddWithValue("$rank_id", rankId);
        insert.Parameters.AddWithValue("$created_by", "system");
        insert.Parameters.AddWithValue("$updated_by", "system");
        insert.ExecuteNonQuery();
    }
}
