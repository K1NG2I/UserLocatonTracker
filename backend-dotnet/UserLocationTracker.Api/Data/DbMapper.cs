using System.Globalization;
using Microsoft.Data.Sqlite;

namespace UserLocationTracker.Api.Data;

public static class DbMapper
{
    public static DateTime ReadDateTime(SqliteDataReader reader, string column)
    {
        var value = reader.GetString(reader.GetOrdinal(column));
        return DateTime.Parse(value, CultureInfo.InvariantCulture, DateTimeStyles.AssumeUniversal);
    }

    public static DateTime? ReadNullableDateTime(SqliteDataReader reader, string column)
    {
        var idx = reader.GetOrdinal(column);
        if (reader.IsDBNull(idx))
            return null;
        var value = reader.GetString(idx);
        return DateTime.Parse(value, CultureInfo.InvariantCulture, DateTimeStyles.AssumeUniversal);
    }
}
