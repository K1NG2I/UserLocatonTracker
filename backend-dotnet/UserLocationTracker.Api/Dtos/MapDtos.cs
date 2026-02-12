namespace UserLocationTracker.Api.Dtos;

public record MapPointDto(
    long UserId,
    string Username,
    int RankId,
    int RankSortOrder,
    double Latitude,
    double Longitude,
    string? Label,
    double? AccuracyMeters,
    DateTime CapturedOn
);
