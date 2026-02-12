namespace UserLocationTracker.Api.Dtos;

public record LocationCreateDto(
    long UserId,
    double Latitude,
    double Longitude,
    string? Label,
    double? AccuracyMeters,
    string CreatedBy
);

public record LocationOutDto(
    long Id,
    long UserId,
    double Latitude,
    double Longitude,
    string? Label,
    double? AccuracyMeters,
    DateTime CapturedOn,
    DateTime CreatedOn,
    string CreatedBy,
    DateTime UpdatedOn,
    string UpdatedBy
);
