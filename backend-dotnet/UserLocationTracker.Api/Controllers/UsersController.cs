using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.Sqlite;
using UserLocationTracker.Api.Data;
using UserLocationTracker.Api.Dtos;
using UserLocationTracker.Api.Services;

namespace UserLocationTracker.Api.Controllers;

[ApiController]
[Route("users")]
public class UsersController : ControllerBase
{
    private readonly SqliteDb _db;

    public UsersController(SqliteDb db)
    {
        _db = db;
    }

    [HttpPost]
    public ActionResult<UserOutDto> CreateUser([FromBody] UserCreateDto payload)
    {
        string aadhaarMasked;
        string aadhaarHash;
        string passwordHash;

        try
        {
            aadhaarMasked = Security.MaskAadhaar(payload.Aadhaar);
            aadhaarHash = Security.HashAadhaar(payload.Aadhaar);
            passwordHash = Security.HashPassword(payload.Password);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(ex.Message);
        }

        using var conn = _db.OpenConnection();

        // Validate rank
        using (var rankCmd = conn.CreateCommand())
        {
            rankCmd.CommandText = "SELECT id FROM rank WHERE id = $id;";
            rankCmd.Parameters.AddWithValue("$id", payload.RankId);
            var exists = rankCmd.ExecuteScalar();
            if (exists is null)
                return BadRequest("Invalid rank_id");
        }

        try
        {
            using var cmd = conn.CreateCommand();
            cmd.CommandText = @"
                INSERT INTO ""user"" (
                    username, password_hash, aadhaar_masked, aadhaar_hash,
                    rank_id, is_active, created_by, updated_by
                ) VALUES ($username, $password_hash, $aadhaar_masked, $aadhaar_hash, $rank_id, 1, $created_by, $updated_by);
            ";
            cmd.Parameters.AddWithValue("$username", payload.Username);
            cmd.Parameters.AddWithValue("$password_hash", passwordHash);
            cmd.Parameters.AddWithValue("$aadhaar_masked", aadhaarMasked);
            cmd.Parameters.AddWithValue("$aadhaar_hash", aadhaarHash);
            cmd.Parameters.AddWithValue("$rank_id", payload.RankId);
            cmd.Parameters.AddWithValue("$created_by", payload.CreatedBy);
            cmd.Parameters.AddWithValue("$updated_by", payload.CreatedBy);
            cmd.ExecuteNonQuery();

            using var idCmd = conn.CreateCommand();
            idCmd.CommandText = "SELECT last_insert_rowid();";
            var newId = (long)(idCmd.ExecuteScalar() ?? 0L);

            return Ok(GetUserById(conn, newId));
        }
        catch (SqliteException ex)
        {
            return BadRequest(ex.Message);
        }
    }

    [HttpGet]
    public ActionResult<List<UserOutDto>> ListUsers()
    {
        using var conn = _db.OpenConnection();
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM \"user\" ORDER BY id;";
        using var reader = cmd.ExecuteReader();

        var results = new List<UserOutDto>();
        while (reader.Read())
        {
            results.Add(MapUser(reader));
        }

        return Ok(results);
    }

    private static UserOutDto GetUserById(SqliteConnection conn, long id)
    {
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM \"user\" WHERE id = $id;";
        cmd.Parameters.AddWithValue("$id", id);
        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
            throw new InvalidOperationException("Inserted user not found");
        return MapUser(reader);
    }

    internal static UserOutDto MapUser(SqliteDataReader reader)
    {
        return new UserOutDto(
            Id: reader.GetInt64(reader.GetOrdinal("id")),
            Username: reader.GetString(reader.GetOrdinal("username")),
            AadhaarMasked: reader.GetString(reader.GetOrdinal("aadhaar_masked")),
            RankId: reader.GetInt32(reader.GetOrdinal("rank_id")),
            IsActive: reader.GetInt32(reader.GetOrdinal("is_active")) == 1,
            CreatedOn: DbMapper.ReadDateTime(reader, "created_on"),
            CreatedBy: reader.GetString(reader.GetOrdinal("created_by")),
            UpdatedOn: DbMapper.ReadDateTime(reader, "updated_on"),
            UpdatedBy: reader.GetString(reader.GetOrdinal("updated_by"))
        );
    }

    [HttpPut("{id:long}")]
    public ActionResult<UserOutDto> UpdateUser(long id, [FromBody] UserUpdateDto payload)
    {
        using var conn = _db.OpenConnection();

        using (var existsCmd = conn.CreateCommand())
        {
            existsCmd.CommandText = @"SELECT id FROM ""user"" WHERE id = $id;";
            existsCmd.Parameters.AddWithValue("$id", id);
            var exists = existsCmd.ExecuteScalar();
            if (exists is null)
                return NotFound("User not found");
        }

        string? passwordHash = null;
        string? aadhaarMasked = null;
        string? aadhaarHash = null;

        try
        {
            if (!string.IsNullOrWhiteSpace(payload.Password))
                passwordHash = Security.HashPassword(payload.Password);
            if (!string.IsNullOrWhiteSpace(payload.Aadhaar))
            {
                aadhaarMasked = Security.MaskAadhaar(payload.Aadhaar);
                aadhaarHash = Security.HashAadhaar(payload.Aadhaar);
            }
        }
        catch (ArgumentException ex)
        {
            return BadRequest(ex.Message);
        }

        if (payload.RankId.HasValue)
        {
            using var rankCmd = conn.CreateCommand();
            rankCmd.CommandText = "SELECT id FROM rank WHERE id = $id;";
            rankCmd.Parameters.AddWithValue("$id", payload.RankId.Value);
            var rankExists = rankCmd.ExecuteScalar();
            if (rankExists is null)
                return BadRequest("Invalid rank_id");
        }

        using var cmd = conn.CreateCommand();
        cmd.CommandText = @"
            UPDATE ""user"" SET
              username = COALESCE($username, username),
              password_hash = COALESCE($password_hash, password_hash),
              aadhaar_masked = COALESCE($aadhaar_masked, aadhaar_masked),
              aadhaar_hash = COALESCE($aadhaar_hash, aadhaar_hash),
              rank_id = COALESCE($rank_id, rank_id),
              is_active = COALESCE($is_active, is_active),
              updated_by = $updated_by
            WHERE id = $id;
        ";
        cmd.Parameters.AddWithValue("$username", (object?)payload.Username ?? DBNull.Value);
        cmd.Parameters.AddWithValue("$password_hash", (object?)passwordHash ?? DBNull.Value);
        cmd.Parameters.AddWithValue("$aadhaar_masked", (object?)aadhaarMasked ?? DBNull.Value);
        cmd.Parameters.AddWithValue("$aadhaar_hash", (object?)aadhaarHash ?? DBNull.Value);
        cmd.Parameters.AddWithValue("$rank_id", (object?)payload.RankId ?? DBNull.Value);
        cmd.Parameters.AddWithValue("$is_active", payload.IsActive.HasValue ? (payload.IsActive.Value ? 1 : 0) : DBNull.Value);
        cmd.Parameters.AddWithValue("$updated_by", payload.UpdatedBy);
        cmd.Parameters.AddWithValue("$id", id);
        cmd.ExecuteNonQuery();

        return Ok(GetUserById(conn, id));
    }
}
