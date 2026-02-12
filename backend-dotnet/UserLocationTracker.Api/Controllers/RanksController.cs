using Microsoft.AspNetCore.Mvc;
using UserLocationTracker.Api.Data;
using UserLocationTracker.Api.Dtos;

namespace UserLocationTracker.Api.Controllers;

[ApiController]
[Route("ranks")]
public class RanksController : ControllerBase
{
    private readonly SqliteDb _db;

    public RanksController(SqliteDb db)
    {
        _db = db;
    }

    [HttpGet]
    public ActionResult<List<RankOutDto>> ListRanks()
    {
        using var conn = _db.OpenConnection();
        using var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT * FROM rank ORDER BY sort_order ASC;";
        using var reader = cmd.ExecuteReader();

        var results = new List<RankOutDto>();
        while (reader.Read())
        {
            results.Add(new RankOutDto(
                Id: reader.GetInt64(reader.GetOrdinal("id")),
                Name: reader.GetString(reader.GetOrdinal("name")),
                SortOrder: reader.GetInt32(reader.GetOrdinal("sort_order")),
                CreatedOn: DbMapper.ReadDateTime(reader, "created_on"),
                CreatedBy: reader.GetString(reader.GetOrdinal("created_by")),
                UpdatedOn: DbMapper.ReadDateTime(reader, "updated_on"),
                UpdatedBy: reader.GetString(reader.GetOrdinal("updated_by"))
            ));
        }

        return Ok(results);
    }
}
