using Microsoft.AspNetCore.Mvc;
using UserLocationTracker.Api.Data;
using UserLocationTracker.Api.Dtos;

namespace UserLocationTracker.Api.Controllers;

[ApiController]
[Route("user-logs")]
public class UserLogsController : ControllerBase
{
    private readonly SqliteDb _db;

    public UserLogsController(SqliteDb db)
    {
        _db = db;
    }

    [HttpGet("{userId:long}")]
    public ActionResult<List<UserActivityLogDto>> GetUserLogs(
        long userId,
        [FromQuery] long requesterUserId,
        [FromQuery] DateTime? from,
        [FromQuery] DateTime? to)
    {
        using var conn = _db.OpenConnection();

        var requesterSortOrder = GetUserSortOrder(conn, requesterUserId);
        if (requesterSortOrder is null)
            return BadRequest("Invalid requester_user_id");

        var targetSortOrder = GetUserSortOrder(conn, userId);
        if (targetSortOrder is null)
            return BadRequest("Invalid user_id");

        var canView = requesterUserId == userId || targetSortOrder.Value > requesterSortOrder.Value;
        if (!canView)
            return StatusCode(StatusCodes.Status403Forbidden, "Not allowed to view logs for this user");

        using var cmd = conn.CreateCommand();
        cmd.CommandText = @"
            WITH merged AS (
                SELECT id AS source_id,
                       'login_on' AS event_type,
                       logged_in_at AS event_time,
                       NULL AS latitude,
                       NULL AS longitude,
                       NULL AS label
                FROM login_log
                WHERE user_id = $user_id

                UNION ALL

                SELECT id AS source_id,
                       'login_off' AS event_type,
                       logged_out_at AS event_time,
                       NULL AS latitude,
                       NULL AS longitude,
                       NULL AS label
                FROM login_log
                WHERE user_id = $user_id
                  AND logged_out_at IS NOT NULL

                UNION ALL

                SELECT id AS source_id,
                       'location' AS event_type,
                       captured_on AS event_time,
                       latitude,
                       longitude,
                       label
                FROM location
                WHERE user_id = $user_id
            )
            SELECT source_id, event_type, event_time, latitude, longitude, label
            FROM merged
            WHERE ($from IS NULL OR event_time >= $from)
              AND ($to IS NULL OR event_time <= $to)
            ORDER BY event_time DESC;
        ";

        cmd.Parameters.AddWithValue("$user_id", userId);
        cmd.Parameters.AddWithValue(
            "$from",
            from.HasValue
                ? from.Value.ToLocalTime().ToString("yyyy-MM-dd HH:mm:ss")
                : DBNull.Value);
        cmd.Parameters.AddWithValue(
            "$to",
            to.HasValue
                ? to.Value.ToLocalTime().ToString("yyyy-MM-dd HH:mm:ss")
                : DBNull.Value);

        using var reader = cmd.ExecuteReader();
        var logs = new List<UserActivityLogDto>();

        while (reader.Read())
        {
            logs.Add(new UserActivityLogDto(
                SourceId: reader.GetInt64(reader.GetOrdinal("source_id")),
                EventType: reader.GetString(reader.GetOrdinal("event_type")),
                EventTime: DbMapper.ReadDateTime(reader, "event_time"),
                Latitude: reader.IsDBNull(reader.GetOrdinal("latitude"))
                    ? null
                    : reader.GetDouble(reader.GetOrdinal("latitude")),
                Longitude: reader.IsDBNull(reader.GetOrdinal("longitude"))
                    ? null
                    : reader.GetDouble(reader.GetOrdinal("longitude")),
                Label: reader.IsDBNull(reader.GetOrdinal("label"))
                    ? null
                    : reader.GetString(reader.GetOrdinal("label"))
            ));
        }

        return Ok(logs);
    }

    private static int? GetUserSortOrder(Microsoft.Data.Sqlite.SqliteConnection conn, long userId)
    {
        using var cmd = conn.CreateCommand();
        cmd.CommandText = @"
            SELECT r.sort_order
            FROM ""user"" u
            JOIN rank r ON r.id = u.rank_id
            WHERE u.id = $user_id;
        ";
        cmd.Parameters.AddWithValue("$user_id", userId);

        var result = cmd.ExecuteScalar();
        if (result is null)
            return null;

        return Convert.ToInt32(result);
    }
}
