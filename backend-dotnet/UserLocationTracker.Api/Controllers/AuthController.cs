using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.Sqlite;
using UserLocationTracker.Api.Data;
using UserLocationTracker.Api.Dtos;
using UserLocationTracker.Api.Services;

namespace UserLocationTracker.Api.Controllers;

[ApiController]
[Route("auth")]
public class AuthController : ControllerBase
{
    private readonly SqliteDb _db;

    public AuthController(SqliteDb db)
    {
        _db = db;
    }

    [HttpPost("login")]
    public ActionResult<UserOutDto> Login([FromBody] LoginRequestDto payload)
    {
        using var conn = _db.OpenConnection();
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM \"user\" WHERE username = $username;";
        cmd.Parameters.AddWithValue("$username", payload.Username);
        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
            return Unauthorized("Invalid credentials");

        var passwordHash = reader.GetString(reader.GetOrdinal("password_hash"));
        if (!Security.VerifyPassword(payload.Password, passwordHash))
            return Unauthorized("Invalid credentials");

        var user = UsersController.MapUser(reader);
        return Ok(user);
    }

    [HttpPost("register")]
    public ActionResult<UserOutDto> Register([FromBody] RegisterRequestDto payload)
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

            using var fetch = conn.CreateCommand();
            fetch.CommandText = "SELECT * FROM \"user\" WHERE id = $id;";
            fetch.Parameters.AddWithValue("$id", newId);
            using var reader = fetch.ExecuteReader();
            if (!reader.Read())
                throw new InvalidOperationException("Inserted user not found");
            return Ok(UsersController.MapUser(reader));
        }
        catch (SqliteException ex)
        {
            return BadRequest(ex.Message);
        }
    }
}
