using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.Sqlite;
using UserLocationTracker.Api.Data;
using UserLocationTracker.Api.Dtos;

namespace UserLocationTracker.Api.Controllers;

[ApiController]
[Route("locations")]
public class LocationsController : ControllerBase
{
    private readonly SqliteDb _db;

    public LocationsController(SqliteDb db)
    {
        _db = db;
    }

    [HttpGet("latest-visible/{userId:long}")]
    public ActionResult<List<MapPointDto>> LatestVisibleLocations(long userId)
    {
        using var conn = _db.OpenConnection();

        int? currentSort = null;
        using (var rankCmd = conn.CreateCommand())
        {
            rankCmd.CommandText = @"
                SELECT r.sort_order
                FROM ""user"" u
                JOIN rank r ON r.id = u.rank_id
                WHERE u.id = $user_id;
            ";
            rankCmd.Parameters.AddWithValue("$user_id", userId);            var result = rankCmd.ExecuteScalar();
            if (result is null)
                currentSort = null;
            else
                currentSort = Convert.ToInt32(result);
        }

        if (currentSort is null)
            return BadRequest("Invalid user_id");

        using var cmd = conn.CreateCommand();
        cmd.CommandText = @"
            SELECT l.user_id, u.username, u.rank_id, r.sort_order,
                   l.latitude, l.longitude, l.label, l.accuracy_meters, l.captured_on
            FROM location l
            JOIN (
                SELECT user_id, MAX(captured_on) AS max_c
                FROM location
                GROUP BY user_id
            ) latest ON latest.user_id = l.user_id AND latest.max_c = l.captured_on
            JOIN ""user"" u ON u.id = l.user_id
            JOIN rank r ON r.id = u.rank_id
            WHERE r.sort_order > $sort_order
            ORDER BY r.sort_order ASC, u.username ASC;
        ";
        cmd.Parameters.AddWithValue("$sort_order", currentSort.Value);
        using var reader = cmd.ExecuteReader();

        var results = new List<MapPointDto>();
        while (reader.Read())
        {
            results.Add(new MapPointDto(
                UserId: reader.GetInt64(reader.GetOrdinal("user_id")),
                Username: reader.GetString(reader.GetOrdinal("username")),
                RankId: reader.GetInt32(reader.GetOrdinal("rank_id")),
                RankSortOrder: reader.GetInt32(reader.GetOrdinal("sort_order")),
                Latitude: reader.GetDouble(reader.GetOrdinal("latitude")),
                Longitude: reader.GetDouble(reader.GetOrdinal("longitude")),
                Label: reader.IsDBNull(reader.GetOrdinal("label")) ? null : reader.GetString(reader.GetOrdinal("label")),
                AccuracyMeters: reader.IsDBNull(reader.GetOrdinal("accuracy_meters"))
                    ? null
                    : reader.GetDouble(reader.GetOrdinal("accuracy_meters")),
                CapturedOn: DbMapper.ReadDateTime(reader, "captured_on")
            ));
        }

        return Ok(results);
    }

    [HttpPost]
    public ActionResult<LocationOutDto> CreateLocation([FromBody] LocationCreateDto payload)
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
                INSERT INTO location (
                    user_id, latitude, longitude, label, accuracy_meters,
                    created_by, updated_by
                ) VALUES ($user_id, $latitude, $longitude, $label, $accuracy_meters, $created_by, $updated_by);
            ";
            cmd.Parameters.AddWithValue("$user_id", payload.UserId);
            cmd.Parameters.AddWithValue("$latitude", payload.Latitude);
            cmd.Parameters.AddWithValue("$longitude", payload.Longitude);
            cmd.Parameters.AddWithValue("$label", (object?)payload.Label ?? DBNull.Value);
            cmd.Parameters.AddWithValue("$accuracy_meters", (object?)payload.AccuracyMeters ?? DBNull.Value);
            cmd.Parameters.AddWithValue("$created_by", payload.CreatedBy);
            cmd.Parameters.AddWithValue("$updated_by", payload.CreatedBy);
            cmd.ExecuteNonQuery();

            using var idCmd = conn.CreateCommand();
            idCmd.CommandText = "SELECT last_insert_rowid();";
            var newId = (long)(idCmd.ExecuteScalar() ?? 0L);

            return Ok(GetLocationById(conn, newId));
        }
        catch (SqliteException ex)
        {
            return BadRequest(ex.Message);
        }
    }

    [HttpGet("{userId:long}")]
    public ActionResult<List<LocationOutDto>> ListLocations(long userId)
    {
        using var conn = _db.OpenConnection();
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM location WHERE user_id = $user_id ORDER BY captured_on DESC;";
        cmd.Parameters.AddWithValue("$user_id", userId);
        using var reader = cmd.ExecuteReader();

        var results = new List<LocationOutDto>();
        while (reader.Read())
        {
            results.Add(MapLocation(reader));
        }

        return Ok(results);
    }

    private static LocationOutDto GetLocationById(SqliteConnection conn, long id)
    {
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM location WHERE id = $id;";
        cmd.Parameters.AddWithValue("$id", id);
        using var reader = cmd.ExecuteReader();
        if (!reader.Read())
            throw new InvalidOperationException("Inserted location not found");
        return MapLocation(reader);
    }

    private static LocationOutDto MapLocation(SqliteDataReader reader)
    {
        return new LocationOutDto(
            Id: reader.GetInt64(reader.GetOrdinal("id")),
            UserId: reader.GetInt64(reader.GetOrdinal("user_id")),
            Latitude: reader.GetDouble(reader.GetOrdinal("latitude")),
            Longitude: reader.GetDouble(reader.GetOrdinal("longitude")),
            Label: reader.IsDBNull(reader.GetOrdinal("label")) ? null : reader.GetString(reader.GetOrdinal("label")),
            AccuracyMeters: reader.IsDBNull(reader.GetOrdinal("accuracy_meters")) ? null : reader.GetDouble(reader.GetOrdinal("accuracy_meters")),
            CapturedOn: DbMapper.ReadDateTime(reader, "captured_on"),
            CreatedOn: DbMapper.ReadDateTime(reader, "created_on"),
            CreatedBy: reader.GetString(reader.GetOrdinal("created_by")),
            UpdatedOn: DbMapper.ReadDateTime(reader, "updated_on"),
            UpdatedBy: reader.GetString(reader.GetOrdinal("updated_by"))
        );
    }
}
