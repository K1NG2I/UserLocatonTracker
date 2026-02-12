using Microsoft.Data.Sqlite;
using Microsoft.Extensions.Configuration;

namespace UserLocationTracker.Api.Data;

public class SqliteDb
{
    private readonly string _connectionString;

    public SqliteDb(IConfiguration configuration)
    {
        _connectionString = configuration.GetConnectionString("AppDb")
            ?? throw new InvalidOperationException("Missing connection string: AppDb");
    }

    public SqliteConnection OpenConnection()
    {
        var connection = new SqliteConnection(_connectionString);
        connection.Open();
        using var pragma = connection.CreateCommand();
        pragma.CommandText = "PRAGMA foreign_keys = ON;";
        pragma.ExecuteNonQuery();
        return connection;
    }
}
