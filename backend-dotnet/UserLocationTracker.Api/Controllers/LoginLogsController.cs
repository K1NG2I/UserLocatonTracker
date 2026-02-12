using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.Sqlite;
using UserLocationTracker.Api.Data;
using UserLocationTracker.Api.Dtos;

namespace UserLocationTracker.Api.Controllers;

[ApiController]
[Route("login-logs")]
public class LoginLogsController : ControllerBase
{
    private readonly SqliteDb _db;

    public LoginLogsController(SqliteDb db)
    {
        _db = db;
    }

    [HttpPost]
    public ActionResult<LoginLogOutDto> CreateLoginLog([FromBody] LoginLogCreateDto payload)
    {
        using var conn = _db.OpenConnection();

        using (var userCmd = conn.CreateCommand())
        {
            userCmd.CommandText = "SELECT id FROM \"user\" WHERE id = $id;";
            userCmd.Parameters.AddWithValue("$id", payload.UserId);
            var exists = userCmd.ExecuteScalar();
            if (exists is null)
                return BadRequest("Invalid user_id");
        }

        try
        {
            using var cmd = conn.CreateCommand();
            cmd.CommandText = @"
                INSERT INTO login_log (
                    user_id, logged_in_at, logged_out_at, is_logged_in,
                    created_by, updated_by
                ) VALUES ($user_id, $logged_in_at, $logged_out_at, $is_logged_in, $created_by, $updated_by);
            ";
            cmd.Parameters.AddWithValue("$user_id", payload.UserId);
            cmd.Parameters.AddWithValue("$logged_in_at", payload.LoggedInAt.ToString("yyyy-MM-dd HH:mm:ss"));
            cmd.Parameters.AddWithValue("$logged_out_at", (object?)payload.LoggedOutAt?.ToString("yyyy-MM-dd HH:mm:ss") ?? DBNull.Value);
            cmd.Parameters.AddWithValue("$is_logged_in", payload.IsLoggedIn ? 1 : 0);
            cmd.Parameters.AddWithValue("$created_by", payload.CreatedBy);
            cmd.Parameters.AddWithValue("$updated_by", payload.CreatedBy);
            cmd.ExecuteNonQuery();

            using var idCmd = conn.CreateCommand();
            idCmd.CommandText = "SELECT last_insert_rowid();";
            var newId = (long)(idCmd.ExecuteScalar() ?? 0L);

            return Ok(GetLoginLogById(conn, newId));
        }
        catch (SqliteException ex)
        {
            return BadRequest(ex.Message);
        }
    }

    [HttpPut("{id:long}/logout")]
    public ActionResult<LoginLogOutDto> LogoutLoginLog(long id, [FromBody] LogoutLoginLogDto payload)
    {
        using var conn = _db.OpenConnection();

        using (var existsCmd = conn.CreateCommand())
        {
            existsCmd.CommandText = "SELECT id FROM login_log WHERE id = $id;";
            existsCmd.Parameters.AddWithValue("$id", id);
            var exists = existsCmd.ExecuteScalar();
            if (exists is null)
                return NotFound("Login log not found");
        }

        using (var cmd = conn.CreateCommand())
        {
            cmd.CommandText = @"
                UPDATE login_log
                SET logged_out_at = datetime('now'),
                    is_logged_in = 0,
                    updated_by = $updated_by
                WHERE id = $id;
            ";
            cmd.Parameters.AddWithValue("$updated_by", payload.UpdatedBy);
            cmd.Parameters.AddWithValue("$id", id);
            cmd.ExecuteNonQuery();
        }

        return Ok(GetLoginLogById(conn, id));
    }

    [HttpGet("{userId:long}")]
    public ActionResult<List<LoginLogOutDto>> ListLoginLogs(long userId)
    {
        using var conn = _db.OpenConnection();
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM login_log WHERE user_id = $user_id ORDER BY logged_in_at DESC;";
        cmd.Parameters.AddWithValue("$user_id", userId);
        using var reader = cmd.ExecuteReader();

        var results = new List<LoginLogOutDto>();
        while (reader.Read())
        {
            results.Add(MapLoginLog(reader));
        }

        return Ok(results);
    }

    private static LoginLogOutDto GetLoginLogById(SqliteConnection conn, long id)
    {
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM login_log WHERE id = $id;";
        cmd.Parameters.AddWithValue("$id", id);
        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
            throw new InvalidOperationException("Inserted login log not found");
        return MapLoginLog(reader);
    }

    private static LoginLogOutDto MapLoginLog(SqliteDataReader reader)
    {
        return new LoginLogOutDto(
            Id: reader.GetInt64(reader.GetOrdinal("id")),
            UserId: reader.GetInt64(reader.GetOrdinal("user_id")),
            LoggedInAt: DbMapper.ReadDateTime(reader, "logged_in_at"),
            LoggedOutAt: DbMapper.ReadNullableDateTime(reader, "logged_out_at"),
            IsLoggedIn: reader.GetInt32(reader.GetOrdinal("is_logged_in")) == 1,
            CreatedOn: DbMapper.ReadDateTime(reader, "created_on"),
            CreatedBy: reader.GetString(reader.GetOrdinal("created_by")),
            UpdatedOn: DbMapper.ReadDateTime(reader, "updated_on"),
            UpdatedBy: reader.GetString(reader.GetOrdinal("updated_by"))
        );
    }
}
